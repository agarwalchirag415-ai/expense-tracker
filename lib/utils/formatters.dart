import 'package:intl/intl.dart';

final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
final monthDayFormat = DateFormat('MMM d');
final monthYearFormat = DateFormat('MMM yyyy');
final fullDateFormat = DateFormat('EEEE, MMM d, yyyy');

String formatSectionDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final diff = today.difference(target).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (date.year == now.year) return DateFormat('EEEE, MMM d').format(date);
  return DateFormat('EEEE, MMM d, yyyy').format(date);
}
