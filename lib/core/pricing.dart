import 'dart:math';

import 'constants.dart';

// une = jin * tarif, buhel tugrugt duguilna, hamgiin bagadaa 3000
int calcPrice(double weightKg, {int tariff = tariffPerKg}) {
  if (weightKg <= 0) {
    throw ArgumentError('Жин 0-ээс их байх ёстой');
  }
  // toInt() bish round(): 1.234 * 2500 = 3085.0000000000005 -> 3085
  return max(minPrice, (weightKg * tariff).round());
}

// 12000 -> "12,000 ₮"
String formatMnt(int amount) {
  final digits = amount.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
    buf.write(digits[i]);
  }
  return '${amount < 0 ? '-' : ''}$buf ₮';
}
