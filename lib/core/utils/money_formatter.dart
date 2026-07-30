import 'package:intl/intl.dart';

class MoneyFormatter {
  MoneyFormatter._();

  static final NumberFormat _vndFormatter = NumberFormat.decimalPattern(
    'vi_VN',
  );

  static String formatNumber(int amount) {
    return _vndFormatter.format(amount);
  }

  static String formatVnd(int amount) {
    return '${formatNumber(amount)}đ';
  }

  static String formatSignedVnd({
    required int amount,
    required String transactionType,
  }) {
    final sign = transactionType == 'expense' ? '-' : '+';

    return '$sign${formatVnd(amount)}';
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
