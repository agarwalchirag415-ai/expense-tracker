import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

enum DateFilter { all, thisWeek, thisMonth, thisYear }

class TransactionProvider extends ChangeNotifier {
  TransactionProvider({DatabaseService? databaseService})
    : _db = databaseService ?? DatabaseService.instance;

  final DatabaseService _db;
  final _uuid = const Uuid();

  List<MoneyTransaction> _transactions = [];
  bool _isLoading = true;

  String _searchQuery = '';
  String? _categoryFilter;
  DateFilter _dateFilter = DateFilter.all;

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get categoryFilter => _categoryFilter;
  DateFilter get dateFilter => _dateFilter;

  List<MoneyTransaction> get allTransactions =>
      List.unmodifiable(_transactions);

  List<MoneyTransaction> get filteredTransactions {
    final now = DateTime.now();
    return _transactions.where((t) {
      final matchesQuery =
          _searchQuery.isEmpty ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.category.name.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory =
          _categoryFilter == null || t.categoryId == _categoryFilter;

      final matchesDate = switch (_dateFilter) {
        DateFilter.all => true,
        DateFilter.thisWeek =>
          now.difference(t.date).inDays < 7 && t.date.isBefore(now),
        DateFilter.thisMonth =>
          t.date.year == now.year && t.date.month == now.month,
        DateFilter.thisYear => t.date.year == now.year,
      };

      return matchesQuery && matchesCategory && matchesDate;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  double get totalIncome => _sumOf(TransactionType.income, _transactions);
  double get totalExpense => _sumOf(TransactionType.expense, _transactions);
  double get balance => totalIncome - totalExpense;

  double _sumOf(TransactionType type, List<MoneyTransaction> list) {
    return list
        .where((t) => t.type == type)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Category -> total spent, for expense transactions only. Used to feed
  /// the pie chart on the Insights screen.
  Map<TransactionCategory, double> get expenseByCategory {
    final map = <TransactionCategory, double>{};
    for (final t in _transactions.where(
      (t) => t.type == TransactionType.expense,
    )) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  /// Last 6 months of net totals (income - expense), oldest first. Used to
  /// feed the bar chart on the Insights screen.
  List<MapEntry<DateTime, double>> get monthlyTotals {
    final now = DateTime.now();
    final months = List.generate(
      6,
      (i) => DateTime(now.year, now.month - (5 - i)),
    );
    return months.map((month) {
      final total = _transactions
          .where((t) => t.date.year == month.year && t.date.month == month.month)
          .fold(0.0, (sum, t) {
            return sum + (t.type == TransactionType.income ? t.amount : -t.amount);
          });
      return MapEntry(month, total);
    }).toList();
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    _transactions = await _db.fetchAllTransactions();
    _isLoading = false;
    notifyListeners();
  }

  Future<MoneyTransaction> addTransaction({
    required String title,
    required double amount,
    required String categoryId,
    required TransactionType type,
    required DateTime date,
    String? note,
  }) async {
    final transaction = MoneyTransaction(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      categoryId: categoryId,
      type: type,
      date: date,
      note: note,
    );
    await _db.insertTransaction(transaction);
    _transactions.add(transaction);
    notifyListeners();
    return transaction;
  }

  Future<void> updateTransaction(MoneyTransaction transaction) async {
    await _db.updateTransaction(transaction);
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  /// Re-inserts a previously deleted transaction, used to power the "Undo"
  /// action on the delete snackbar.
  Future<void> restoreTransaction(MoneyTransaction transaction) async {
    await _db.insertTransaction(transaction);
    _transactions.add(transaction);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _categoryFilter = categoryId;
    notifyListeners();
  }

  void setDateFilter(DateFilter filter) {
    _dateFilter = filter;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _categoryFilter = null;
    _dateFilter = DateFilter.all;
    notifyListeners();
  }
}
