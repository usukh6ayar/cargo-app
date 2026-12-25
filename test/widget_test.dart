import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:cargo/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AuthProvider auth;

  // DB-g testWidgets-iin gadna neene (fake async dotor ffi ajilladaggui)
  setUpAll(() async {
    sqfliteFfiInit();
    SharedPreferences.setMockInitialValues({});
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    auth = AuthProvider(
      AuthRepository(db),
      await SharedPreferences.getInstance(),
    );
  });

  tearDownAll(() => db.close());

  testWidgets('хоосон форм илгээхэд алдааны мессеж гарна', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text('Утсаа оруулна уу'), findsOneWidget);
    expect(find.text('Нууц үг 6-аас доошгүй тэмдэгт байна'), findsOneWidget);
  });

  testWidgets('буруу утасны формат', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(find.byKey(const Key('login_phone')), '12345678');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.text('8 оронтой, 6–9-өөр эхэлнэ'), findsWidgets);
  });
}
