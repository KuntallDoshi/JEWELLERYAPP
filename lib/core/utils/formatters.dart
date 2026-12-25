/// Pure Indian-locale formatting utilities with zero external runtime risk.
abstract final class Fmt {
  /// Formats a number in Indian numbering system, e.g. 125360 -> "₹1,25,360".
  static String inr(num value, {int decimals = 0, bool showSign = false}) {
    final isNeg = value < 0;
    final abs = value.abs();
    final fixed = abs.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = _groupIndian(parts[0]);
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';
    final sign = isNeg
        ? '-'
        : (showSign && value > 0)
            ? '+'
            : '';
    return '$sign₹$intPart$decPart';
  }

  /// Compact Indian currency format, e.g. 150000 -> "₹1.5L".
  static String inrCompact(num value) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 10000000) {
      return '$sign₹${(abs / 10000000).toStringAsFixed(2)}Cr';
    }
    if (abs >= 100000) {
      return '$sign₹${(abs / 100000).toStringAsFixed(abs % 100000 == 0 ? 0 : 1)}L';
    }
    if (abs >= 1000) {
      return '$sign₹${(abs / 1000).toStringAsFixed(abs % 1000 == 0 ? 0 : 1)}k';
    }
    return inr(value);
  }

  static String grams(double value, {int decimals = 3}) {
    final s = value.toStringAsFixed(decimals);
    return '$s g';
  }

  static String percent(double value, {bool showSign = true}) {
    final sign = showSign && value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  static String clock(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  static String timer(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final m = (clamped ~/ 60).toString().padLeft(2, '0');
    final s = (clamped % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static String dateShort(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String maskedPhone(String digits) {
    final clean = digits.replaceAll(RegExp(r'\D'), '');
    if (clean.length < 4) return '+91 $clean';
    return '+91 •••••• ${clean.substring(clean.length - 4)}';
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$lastThree';
  }
}
