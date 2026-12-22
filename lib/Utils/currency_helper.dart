String formatIndianCurrency(String rawAmount) {
  final value = double.tryParse(rawAmount.trim());
  if (value == null) return '₹$rawAmount';

  final isNegative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];
  final sign = isNegative ? '-' : '';

  if (intPart.length <= 3) {
    return '$sign₹$intPart.$decPart';
  }

  final lastThree = intPart.substring(intPart.length - 3);
  var rest = intPart.substring(0, intPart.length - 3);
  final buffer = StringBuffer();
  while (rest.length > 2) {
    buffer.write(',${rest.substring(rest.length - 2)}');
    rest = rest.substring(0, rest.length - 2);
  }
  final formattedPrefix = StringBuffer(rest);
  final chunks =
      buffer.toString().split(',').where((e) => e.isNotEmpty).toList().reversed;
  for (final chunk in chunks) {
    formattedPrefix.write(',$chunk');
  }
  return '$sign₹$formattedPrefix,$lastThree.$decPart';
}
