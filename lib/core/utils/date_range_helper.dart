import 'money_formatter.dart';

class DateRangeHelper {
  DateRangeHelper._();

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime startOfNextMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 1);
  }

  /// Tuần bắt đầu từ thứ Hai.
  static DateTime startOfWeek(DateTime date) {
    final normalizedDate = startOfDay(date);

    return normalizedDate.subtract(Duration(days: normalizedDate.weekday - 1));
  }

  static DateTime startOfNextWeek(DateTime date) {
    return startOfWeek(date).add(const Duration(days: 7));
  }

  static int daysInMonth(DateTime date) {
    final start = startOfMonth(date);
    final next = startOfNextMonth(date);

    return next.difference(start).inDays;
  }

  static String formatMonth(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    return '$month/${date.year}';
  }

  static String formatWeekRange(DateTime date) {
    final start = startOfWeek(date);
    final end = startOfNextWeek(date).subtract(const Duration(days: 1));

    return '${MoneyFormatter.formatDate(start)} - ${MoneyFormatter.formatDate(end)}';
  }
}
