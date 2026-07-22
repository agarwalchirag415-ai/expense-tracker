import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class TransactionCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const TransactionCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });
}

/// Built-in categories. Kept as a static in-memory list rather than a DB
/// table since the set is fixed and icons/colors can't be stored in SQLite.
class Categories {
  static const List<TransactionCategory> all = [
    TransactionCategory(
      id: 'food',
      name: 'Food & Dining',
      icon: Icons.restaurant,
      color: Color(0xFFEF6C6C),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_car,
      color: Color(0xFF5B8DEF),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Color(0xFFB77EF0),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'bills',
      name: 'Bills & Utilities',
      icon: Icons.receipt_long,
      color: Color(0xFFF0A75B),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'entertainment',
      name: 'Entertainment',
      icon: Icons.movie,
      color: Color(0xFF5BC0BE),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'health',
      name: 'Health',
      icon: Icons.local_hospital,
      color: Color(0xFFEF5B8D),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'education',
      name: 'Education',
      icon: Icons.school,
      color: Color(0xFF6C63FF),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'other_expense',
      name: 'Other',
      icon: Icons.category,
      color: Color(0xFF9E9E9E),
      type: TransactionType.expense,
    ),
    TransactionCategory(
      id: 'salary',
      name: 'Salary',
      icon: Icons.work,
      color: Color(0xFF4CAF50),
      type: TransactionType.income,
    ),
    TransactionCategory(
      id: 'freelance',
      name: 'Freelance',
      icon: Icons.laptop_mac,
      color: Color(0xFF00BFA6),
      type: TransactionType.income,
    ),
    TransactionCategory(
      id: 'investment',
      name: 'Investment',
      icon: Icons.trending_up,
      color: Color(0xFF2E9E5B),
      type: TransactionType.income,
    ),
    TransactionCategory(
      id: 'gift',
      name: 'Gift',
      icon: Icons.card_giftcard,
      color: Color(0xFF66BB6A),
      type: TransactionType.income,
    ),
    TransactionCategory(
      id: 'other_income',
      name: 'Other',
      icon: Icons.category,
      color: Color(0xFF81C784),
      type: TransactionType.income,
    ),
  ];

  static TransactionCategory byId(String id) =>
      all.firstWhere((c) => c.id == id, orElse: () => all.last);

  static List<TransactionCategory> byType(TransactionType type) =>
      all.where((c) => c.type == type).toList();
}
