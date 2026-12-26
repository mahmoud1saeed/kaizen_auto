import 'package:intl/intl.dart';

/// Formatting helpers for the Home dashboard using Western Arabic numerals.
abstract final class DashboardFormatters {
  static final NumberFormat _currency = NumberFormat('#,##0.##', 'en_US');
  static final DateFormat _date = DateFormat('yyyy/MM/dd', 'en_US');

  static String formatCurrency(double value) =>
      '${_currency.format(value)} ج.م';

  static String formatDate(DateTime date) => _date.format(date);

  static String formatQuantity(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String formatItemsCount(int count) {
    if (count == 0) return '0 أصناف';
    if (count == 1) return 'صنف واحد';
    if (count == 2) return 'صنفان';
    if (count <= 10) return '$count أصناف';
    return '$count صنف';
  }
}
