import 'package:cargo/core/constants.dart';
import 'package:cargo/core/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calcPrice — PDF-ийн жишээ (тариф 2500)', () {
    test('2.5 кг → 6250₮', () {
      expect(calcPrice(2.5, tariff: 2500), 6250);
    });
    test('1.234 кг → 3085₮ (дугуйлалт)', () {
      expect(calcPrice(1.234, tariff: 2500), 3085);
    });
    test('0.5 кг → 3000₮ (доод үнэ)', () {
      expect(calcPrice(0.5, tariff: 2500), 3000);
    });
  });

  group('calcPrice — миний тариф', () {
    test('тариф 2700₮', () {
      expect(tariffPerKg, 2700);
    });
    test('2 кг → 5400₮', () {
      expect(calcPrice(2), 5400);
    });
    test('0 эсвэл сөрөг жин → алдаа', () {
      expect(() => calcPrice(0), throwsArgumentError);
      expect(() => calcPrice(-1), throwsArgumentError);
    });
  });

  test('formatMnt', () {
    expect(formatMnt(12000), '12,000 ₮');
    expect(formatMnt(3000), '3,000 ₮');
    expect(formatMnt(0), '0 ₮');
    expect(formatMnt(1234567), '1,234,567 ₮');
  });
}
