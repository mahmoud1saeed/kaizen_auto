import 'package:intl/intl.dart';

/// Western-numeral formatting helpers matching Kaizen Auto's industrial RTL
/// design system (`3,200 ج.م`, `2026/12/26`).
abstract final class InvoiceFormatters {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0.##', 'en_US');
  static final DateFormat _dateFormat = DateFormat('yyyy/MM/dd', 'en_US');
  static final DateFormat _dateTimeFormat = DateFormat(
    'yyyy/MM/dd - hh:mm a',
    'en_US',
  );

  /// Formats a monetary amount in Egyptian pounds, e.g. `3,200 ج.م`.
  static String formatCurrency(double value) =>
      '${_currencyFormat.format(value)} ج.م';

  /// Formats a quantity cleanly, dropping trailing `.0` for integers.
  static String formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// Formats a raw number for editable input fields.
  static String formatInputNumber(double value) {
    if (value == 0) return '';
    return formatQuantity(value);
  }

  /// Formats an invoice date for list rows.
  static String formatDate(DateTime date) => _dateFormat.format(date);

  /// Formats a timestamp with time for details and payment rows.
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

  /// Parses an optional numeric input safely, supporting Arabic-Indic digits.
  static double? parseOptionalNumber(String raw) {
    final normalized = _normalizeDigits(raw.trim());
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  static String _normalizeDigits(String input) {
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final idx = arabicDigits.indexOf(char);
      if (idx != -1) {
        buffer.write(idx);
      } else if (char == '٫' || char == ',') {
        buffer.write(char == '٫' ? '.' : '');
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
