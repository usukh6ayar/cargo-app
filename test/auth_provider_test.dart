import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AuthRepository repo;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    repo = AuthRepository(db);
  });

  tearDown(() => db.close());

  test('нэвтэрсний дараа апп дахин нээхэд session сэргэнэ', () async {
    final prefs = await SharedPreferences.getInstance();
    final first = AuthProvider(repo, prefs);
    await first.restore();
    expect(first.user, isNull);

    expect(await first.login(seedAdminPhone, seedAdminPassword), isTrue);

    // shine provider = app-iig haaj neesentei adil
    final second = AuthProvider(repo, prefs);
    await second.restore();
    expect(second.user?.phone, seedAdminPhone);
    expect(second.restoring, isFalse);
  });

  test('буруу нууц үг → error, user null', () async {
    final auth = AuthProvider(repo, await SharedPreferences.getInstance());
    expect(await auth.login(seedAdminPhone, 'buruu12'), isFalse);
    expect(auth.error, 'Утас эсвэл нууц үг буруу');
    expect(auth.user, isNull);
  });

  test('гарахад session устана', () async {
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthProvider(repo, prefs);
    await auth.register('Сараа', '88001234', '123456');
    await auth.logout();
    expect(auth.user, isNull);

    final again = AuthProvider(repo, prefs);
    await again.restore();
    expect(again.user, isNull);
  });
}
