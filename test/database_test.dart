import 'dart:io';

import 'package:cargo/core/password.dart';
import 'package:cargo/data/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
  });

  tearDown(() => db.close());

  test('админ анхнаасаа бэлэн, нууц үг hash-тай', () async {
    final rows = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [seedAdminPhone],
    );
    expect(rows, hasLength(1));
    final admin = rows.first;
    expect(admin['role'], 'admin');
    expect(admin['password_hash'], isNot(seedAdminPassword));
    expect(
      verifyPassword(
        seedAdminPassword,
        admin['salt'] as String,
        admin['password_hash'] as String,
      ),
      isTrue,
    );
  });

  test('байхгүй хэрэглэгчид ачаа нэмэхгүй (foreign key)', () async {
    expect(
      () => db.insert('shipments', {
        'owner_id': 999,
        'track_code': 'ZT7312048865',
        'description': 'Чийдэн',
        'created_at': DateTime.now().toIso8601String(),
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('давхар утас бүртгэхгүй (UNIQUE)', () async {
    expect(
      () => db.insert('users', {
        'name': 'Хуурамч',
        'phone': seedAdminPhone,
        'password_hash': 'x',
        'salt': 'y',
        'role': 'user',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('ижил нууц үг, өөр salt → өөр hash', () {
    final a = hashPassword('123456', generateSalt());
    final b = hashPassword('123456', generateSalt());
    expect(a, isNot(b));
    expect(
      verifyPassword('123456', 'salt', hashPassword('123456', 'salt')),
      isTrue,
    );
    expect(
      verifyPassword('654321', 'salt', hashPassword('123456', 'salt')),
      isFalse,
    );
  });

  test('v2 сангаас шинэчлэхэд ачаа хэвээр, synced = 0', () async {
    final dir = await Directory.systemTemp.createTemp('cargo_db');
    final path = '${dir.path}/cargo.db';
    final old = await AppDatabase.open(path: path, factory: databaseFactoryFfi);
    await old.insert('shipments', {
      'owner_id': 1,
      'track_code': 'ZT7312048865',
      'description': 'Чийдэн',
      'created_at': DateTime.now().toIso8601String(),
    });
    await old.execute('ALTER TABLE shipments DROP COLUMN synced');
    await old.setVersion(2);
    await old.close();

    final now = await AppDatabase.open(path: path, factory: databaseFactoryFfi);
    final row = (await now.query('shipments')).single;
    expect(row['track_code'], 'ZT7312048865');
    expect(row['synced'], 0);
    await now.close();
    await dir.delete(recursive: true);
  });
}
