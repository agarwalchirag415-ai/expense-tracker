import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/providers/transaction_provider.dart';
import 'package:expense_tracker/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseService.testDatabasePath = inMemoryDatabasePath;
  });

  late TransactionProvider provider;

  setUp(() {
    provider = TransactionProvider(databaseService: DatabaseService.instance);
  });

  test('adding a transaction updates totals and balance', () async {
    await provider.loadTransactions();
    for (final t in List.of(provider.allTransactions)) {
      await provider.deleteTransaction(t.id);
    }

    await provider.addTransaction(
      title: 'Salary',
      amount: 1000,
      categoryId: 'salary',
      type: TransactionType.income,
      date: DateTime.now(),
    );
    await provider.addTransaction(
      title: 'Groceries',
      amount: 150,
      categoryId: 'food',
      type: TransactionType.expense,
      date: DateTime.now(),
    );

    expect(provider.totalIncome, 1000);
    expect(provider.totalExpense, 150);
    expect(provider.balance, 850);
  });

  test('search query filters by title', () async {
    await provider.loadTransactions();
    for (final t in List.of(provider.allTransactions)) {
      await provider.deleteTransaction(t.id);
    }

    await provider.addTransaction(
      title: 'Coffee',
      amount: 5,
      categoryId: 'food',
      type: TransactionType.expense,
      date: DateTime.now(),
    );
    await provider.addTransaction(
      title: 'Bus ticket',
      amount: 2,
      categoryId: 'transport',
      type: TransactionType.expense,
      date: DateTime.now(),
    );

    provider.setSearchQuery('coffee');
    expect(provider.filteredTransactions.length, 1);
    expect(provider.filteredTransactions.first.title, 'Coffee');
  });

  test('deleting a transaction removes it from the list', () async {
    await provider.loadTransactions();
    for (final t in List.of(provider.allTransactions)) {
      await provider.deleteTransaction(t.id);
    }

    final added = await provider.addTransaction(
      title: 'One-off',
      amount: 20,
      categoryId: 'other_expense',
      type: TransactionType.expense,
      date: DateTime.now(),
    );

    expect(provider.allTransactions.length, 1);
    await provider.deleteTransaction(added.id);
    expect(provider.allTransactions, isEmpty);
  });
}
