import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final DateFormat _dateTime = DateFormat(
    'EEE d MMM yyyy · HH:mm',
    'fr_FR',
  );
  static final DateFormat _dateOnly = DateFormat('d MMM yyyy', 'fr_FR');

  static String dateTime(DateTime date) {
    final formatted = _dateTime.format(date);
    if (formatted.isEmpty) {
      return formatted;
    }
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  static String dateOnly(DateTime date) => _dateOnly.format(date);

  static String tnd(double amount) {
    final isWhole = amount.truncateToDouble() == amount;
    final value = isWhole
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '$value TND';
  }
}
