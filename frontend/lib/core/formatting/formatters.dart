abstract final class FinMateFormatters {
  static String money(String value) {
    final match = RegExp(r'^([+-]?)(\d+)(?:\.(\d+))?$')
        .firstMatch(value.trim());
    if (match == null) return value;

    final isNegative = match.group(1) == '-';
    var whole = BigInt.parse(match.group(2)!);
    final fraction = match.group(3) ?? '';
    if (fraction.isNotEmpty && fraction.codeUnitAt(0) >= 53) {
      whole += BigInt.one;
    }

    final digits = whole.toString();
    final grouped = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) grouped.write(',');
      grouped.write(digits[index]);
    }
    final sign = isNegative && whole != BigInt.zero ? '-' : '';
    return '₫ $sign$grouped';
  }

  static String date(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day/$month/${value.year}';
  }
}
