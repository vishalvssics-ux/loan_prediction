class AppFormatters {
  AppFormatters._();

  static String currency(double value, {int decimals = 0}) {
    final bool isNegative = value < 0;
    final String fixed = value.abs().toStringAsFixed(decimals);
    final List<String> parts = fixed.split('.');
    final String intPart = parts[0];
    final String decPart = parts.length > 1 ? '.${parts[1]}' : '';

    final String formattedInt = _formatIndianNumber(intPart);
    return '${isNegative ? '-' : ''}₹$formattedInt$decPart';
  }

  static String _formatIndianNumber(String digits) {
    if (digits.length <= 3) return digits;
    final String lastThree = digits.substring(digits.length - 3);
    final String remaining = digits.substring(0, digits.length - 3);
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      buffer.write(remaining[i]);
      final int posFromRight = remaining.length - i - 1;
      if (posFromRight > 0 && posFromRight % 2 == 0) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()},$lastThree';
  }

  static String percent(double value, {int decimals = 1}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  static String shortDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }
}
