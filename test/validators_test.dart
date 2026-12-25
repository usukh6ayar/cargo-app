import 'package:cargo/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('утас', () {
    test('зөв утас', () {
      expect(validatePhone('88001234'), isNull);
      expect(validatePhone('60000000'), isNull);
      expect(validatePhone('99112233'), isNull);
    });
    test('буруу утас', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('58001234'), isNotNull); // 5-aar ehelsen
      expect(validatePhone('8800123'), isNotNull); // 7 oron
      expect(validatePhone('880012345'), isNotNull); // 9 oron
      expect(validatePhone('8800123a'), isNotNull);
    });
  });

  test('нууц үг ≥ 6', () {
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('123456'), isNull);
    expect(validatePassword(null), isNotNull);
  });

  test('нэр, тайлбар хоосон байж болохгүй', () {
    expect(validateName('  '), isNotNull);
    expect(validateName('Сараа'), isNull);
    expect(validateDescription(''), isNotNull);
    expect(validateDescription('Гутал'), isNull);
  });

  group('трак код', () {
    test('зөв код', () {
      expect(validateTrackCode('ZT731204'), isNull); // 8
      expect(validateTrackCode('zt7312048865'), isNull);
      expect(validateTrackCode('A' * 20), isNull); // 20
    });
    test('буруу код', () {
      expect(validateTrackCode('ZT73120'), isNotNull); // 7
      expect(validateTrackCode('A' * 21), isNotNull); // 21
      expect(validateTrackCode('ZT-731204'), isNotNull);
      expect(validateTrackCode('ЗТ731204'), isNotNull); // kirill
    });
    test('том үсэг болгоно', () {
      expect(normalizeTrackCode(' zt7312048865 '), 'ZT7312048865');
    });
  });

  test('жин 0 < w ≤ 1000', () {
    expect(validateWeight('2.4'), isNull);
    expect(validateWeight('2,4'), isNull);
    expect(validateWeight('1000'), isNull);
    expect(validateWeight('0'), isNotNull);
    expect(validateWeight('-1'), isNotNull);
    expect(validateWeight('1000.1'), isNotNull);
    expect(validateWeight('abc'), isNotNull);
  });
}
