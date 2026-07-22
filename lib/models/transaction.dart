import 'category.dart';

class MoneyTransaction {
  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final TransactionType type;
  final DateTime date;
  final String? note;

  const MoneyTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.type,
    required this.date,
    this.note,
  });

  TransactionCategory get category => Categories.byId(categoryId);

  MoneyTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    String? categoryId,
    TransactionType? type,
    DateTime? date,
    String? note,
  }) {
    return MoneyTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'categoryId': categoryId,
      'type': type.name,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory MoneyTransaction.fromMap(Map<String, dynamic> map) {
    return MoneyTransaction(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      categoryId: map['categoryId'] as String,
      type: TransactionType.values.byName(map['type'] as String),
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
    );
  }
}
