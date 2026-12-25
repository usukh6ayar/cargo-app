import 'package:cargo/core/route_guard.dart';
import 'package:cargo/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? g(UserRole? role, String location, {bool restoring = false}) =>
      guard(restoring: restoring, role: role, location: location);

  test('session сэргээж байхад splash дээр хүлээнэ', () {
    expect(g(null, '/user', restoring: true), '/splash');
    expect(g(null, '/splash', restoring: true), isNull);
  });

  test('нэвтрээгүй хүн зөвхөн login, register-д орно', () {
    expect(g(null, '/user'), '/login');
    expect(g(null, '/admin'), '/login');
    expect(g(null, '/login'), isNull);
    expect(g(null, '/register'), isNull);
  });

  test('хэрэглэгч /admin руу орж чадахгүй', () {
    expect(g(UserRole.user, '/admin'), '/user');
    expect(g(UserRole.user, '/user'), isNull);
  });

  test('админ /user руу орвол /admin руу буцна', () {
    expect(g(UserRole.admin, '/user'), '/admin');
    expect(g(UserRole.admin, '/admin'), isNull);
  });

  test('нэвтэрсэн хүн login дээр очвол нүүр рүүгээ шилжинэ', () {
    expect(g(UserRole.user, '/login'), '/user');
    expect(g(UserRole.admin, '/splash'), '/admin');
  });
}
