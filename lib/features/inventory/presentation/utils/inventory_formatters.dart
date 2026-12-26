import 'package:intl/intl.dart';

/// Western-numeral formatting helpers matching Kaizen Auto's industrial RTL
/// design system (`1,450 ج.م`, `14 قطعة`).
abstract final class InventoryFormatters {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0.##', 'en_US');

  /// Formats a quantity cleanly (drops `.0` for integers).
  static String formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// Formats a quantity badge label, e.g. `14 قطعة`.
  static String formatQuantityBadge(double value) =>
      '${formatQuantity(value)} قطعة';

  /// Formats a signed delta, e.g. `+5` or `-2`.
  static String formatSignedDelta(double value) {
    final abs = formatQuantity(value.abs());
    if (value > 0) return '+$abs';
    if (value < 0) return '-$abs';
    return '0';
  }

  /// Formats a price in Egyptian pounds, e.g. `1,450 ج.م`.
  static String formatPrice(double? value) {
    if (value == null) return 'غير محدد';
    return '${_currencyFormat.format(value)} ج.م';
  }

  /// Parses an optional numeric text input safely (`null` when blank/invalid).
  static double? parseOptionalNumber(String raw) {
    final normalized = _normalizeDigits(raw.trim());
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  /// Normalizes Arabic-Indic digits (`٠-٩`) to Western digits (`0-9`).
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
