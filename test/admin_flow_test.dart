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
  late ShipmentRepository shipments;

  setUpAll(() async {
    sqfliteFfiInit();
    SharedPreferences.setMockInitialValues({});
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    authRepo = AuthRepository(db);
    shipments = ShipmentRepository(db);

    // hereglegch achaa nemsen, admin aguulahad huleen avsan baidal
    final sara = await authRepo.register(
      name: 'Сараа',
      phone: '88001234',
      password: '123456',
    );
    final s = await shipments.add(
      ownerId: sara.id,
      trackCode: 'JD0045127789',
      description: 'Хүүхдийн куртка',
    );
    await shipments.advance(s.id!);

    auth = AuthProvider(authRepo, await SharedPreferences.getInstance());
    await auth.restore();
    await auth.login(seedAdminPhone, seedAdminPassword);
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

  testWidgets('админ жин оруулаад дараагийн төлөв рүү шилжүүлнэ', (
    tester,
  ) async {
    await tester.pumpWidget(
      CargoApp(auth: auth, authRepo: authRepo, shipmentRepo: shipments),
    );
    await waitFor(tester, find.text('Сараа · 88001234'));
    expect(find.text('Сараа · 88001234'), findsOneWidget);

    await tester.tap(find.text('JD0045127789'));
    await waitFor(tester, find.text('Жингүй ачааг тээвэрлэх боломжгүй'));
    expect(find.text('Жингүй ачааг тээвэрлэх боломжгүй'), findsOneWidget);

    await tester.tap(find.byKey(const Key('weigh_button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('weight_field')), '2.4');
    await tester.pump();
    expect(find.text('6,480 ₮'), findsOneWidget); // shuud haragdah une

    await tester.tap(find.byKey(const Key('weight_save')));
    await waitFor(tester, find.text('Дараагийн төлөв: Тээвэрлэж байна'));
    expect(find.text('Дараагийн төлөв: Тээвэрлэж байна'), findsOneWidget);

    await tester.tap(find.byKey(const Key('advance_button')));
    await waitFor(tester, find.text('Дараагийн төлөв: УБ-д ирсэн'));
    expect(find.text('Дараагийн төлөв: УБ-д ирсэн'), findsOneWidget);
    expect(find.byKey(const Key('weigh_button')), findsNothing);
  });
}
