import 'package:cargo/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('жин бүхэл бол таслалгүй харагдана', () {
    expect(formatKg(11), '11 кг');
    expect(formatKg(2.4), '2.4 кг');
  });

  test('огноо монгол хэлбэрээр, минут 2 оронтой', () {
    expect(
      formatDateMn(DateTime(2026, 12, 14, 10, 20)),
      '12-р сарын 14, 10:20',
    );
    expect(formatDateMn(DateTime(2026, 1, 5, 9, 3)), '1-р сарын 5, 09:03');
  });
}
