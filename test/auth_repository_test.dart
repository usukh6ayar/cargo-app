import 'package:cargo/core/app_exception.dart';
import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AuthRepository repo;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    repo = AuthRepository(db);
  });

  tearDown(() => db.close());

  test('бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой', () async {
    final u = await repo.register(
      name: 'Сараа',
      phone: '88001234',
      password: '123456',
    );
    expect(u.role, UserRole.user);
    expect(u.isAdmin, isFalse);
  });

  test('нууц үг ил текстээр хадгалагдахгүй', () async {
    await repo.register(name: 'Сараа', phone: '88001234', password: '123456');
    final row = (await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: ['88001234'],
    )).first;
    expect(row['password_hash'], isNot('123456'));
    expect(row.values, isNot(contains('123456')));
  });

  test('давхар утас → алдаа', () async {
    await repo.register(name: 'Сараа', phone: '88001234', password: '123456');
    expect(
      () => repo.register(name: 'Бат', phone: '88001234', password: '654321'),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          'Энэ утас бүртгэлтэй байна',
        ),
      ),
    );
  });

  test('нэвтрэх: зөв ба буруу нууц үг', () async {
    await repo.register(name: 'Сараа', phone: '88001234', password: '123456');

    final u = await repo.login(phone: '88001234', password: '123456');
    expect(u.name, 'Сараа');

    expect(
      () => repo.login(phone: '88001234', password: 'buruu1'),
      throwsA(isA<AppException>()),
    );
    expect(
      () => repo.login(phone: '99999999', password: '123456'),
      throwsA(isA<AppException>()),
    );
  });

  test('туршилтын админаар нэвтэрнэ', () async {
    final admin = await repo.login(
      phone: seedAdminPhone,
      password: seedAdminPassword,
    );
    expect(admin.isAdmin, isTrue);
    expect((await repo.findById(admin.id))?.phone, seedAdminPhone);
    expect(await repo.findById(999), isNull);
  });
}
