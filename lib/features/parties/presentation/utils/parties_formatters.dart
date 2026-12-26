/// Formatting helpers for Arabic RTL ledger amounts and dates using Western numerals.
abstract final class PartiesFormatters {
  /// Formats a numeric amount with thousands separators (e.g., `12,450` or `1,250.5`).
  static String formatNumber(double value) {
    final normalized = (value * 100).round() / 100.0;
    final isNegative = normalized < 0;
    final absVal = normalized.abs();
    final isWhole = absVal == absVal.roundToDouble();

    final raw = isWhole
        ? absVal.toInt().toString()
        : absVal
              .toStringAsFixed(2)
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '');

    final parts = raw.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final remaining = intPart.length - i;
      buffer.write(intPart[i]);
      if (remaining > 1 && (remaining - 1) % 3 == 0) {
        buffer.write(',');
      }
    }
    if (parts.length > 1) {
      buffer.write('.${parts[1]}');
    }
    return isNegative ? '-${buffer.toString()}' : buffer.toString();
  }

  /// Formats currency in Egyptian pounds (`12,450 ج.م`).
  static String formatCurrency(double value) => '${formatNumber(value)} ج.م';

  /// Formats an exact decimal string suitable for prefilling text inputs.
  static String formatInputAmount(double value) {
    final normalized = (value * 100).round() / 100.0;
    if (normalized == normalized.roundToDouble()) {
      return normalized.toInt().toString();
    }
    return normalized
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  /// Formats a date as `dd/MM/yyyy`.
  static String formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  /// Formats a date and time as `dd/MM/yyyy • HH:mm`.
  static String formatDateTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '${formatDate(date)} • $h:$min';
  }
}
