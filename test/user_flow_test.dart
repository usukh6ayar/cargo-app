import 'package:cargo/app.dart';
import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AuthProvider auth;
  late AuthRepository authRepo;

  setUpAll(() async {
    sqfliteFfiInit();
    SharedPreferences.setMockInitialValues({});
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    authRepo = AuthRepository(db);
    auth = AuthProvider(authRepo, await SharedPreferences.getInstance());
    await auth.restore();
    await auth.register('Сараа', '88001234', '123456');
  });

  tearDownAll(() => db.close());

  // ffi DB jinhene async-aar ajilladag tul runAsync dotor huleene.
  // togtmol hugatsaa bish: haragdah yostoi widget garch irtel huleene
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pumpAndSettle();
  }

  testWidgets('нэвтэрсэн хэрэглэгч ачаа нэмээд жагсаалтад харна', (
    tester,
  ) async {
    await tester.pumpWidget(
      CargoApp(
        auth: auth,
        authRepo: authRepo,
        shipmentRepo: ShipmentRepository(db),
      ),
    );
    await waitFor(tester, find.text('Ачаа алга'));
    expect(find.text('Ачаа алга'), findsOneWidget);

    await tester.tap(find.byTooltip('Ачаа нэмэх'));
    await tester.pumpAndSettle();
    expect(find.text('Ачаа нэмэх'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('track_field')),
      'zt7312048865',
    );
    await tester.enterText(find.byKey(const Key('desc_field')), 'Гутал, 2 хос');
    await tester.pump(); // Хадгалах tovch idevhjine
    await tester.tap(find.byKey(const Key('save_shipment')));
    await waitFor(tester, find.text('Олгогдоогүй 1 ачаа · Үнэ тооцоогүй 1'));

    expect(find.text('ZT7312048865'), findsOneWidget);
    expect(find.text('Олгогдоогүй 1 ачаа · Үнэ тооцоогүй 1'), findsOneWidget);

    // delgerengui -> ustgah
    await tester.tap(find.text('ZT7312048865'));
    await waitFor(tester, find.text('Төлөвийн түүх'));
    expect(find.text('Төлөвийн түүх'), findsOneWidget);
    expect(find.text('Засах'), findsOneWidget);

    await tester.tap(find.text('Устгах'));
    await tester.pumpAndSettle();
    expect(find.text('Устгах уу?'), findsOneWidget);
    await tester.tap(find.text('Тийм'));
    await waitFor(tester, find.text('Ачаа алга'));

    expect(find.text('Ачаа алга'), findsOneWidget);
  });
}
