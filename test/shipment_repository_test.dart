import 'package:cargo/core/app_exception.dart';
import 'package:cargo/core/shipment_status.dart';
import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late ShipmentRepository repo;
  late int sara;
  late int bat;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    repo = ShipmentRepository(db);
    final auth = AuthRepository(db);
    sara = (await auth.register(
      name: 'Сараа',
      phone: '88001234',
      password: '123456',
    )).id;
    bat = (await auth.register(
      name: 'Бат',
      phone: '99112233',
      password: '123456',
    )).id;
  });

  tearDown(() => db.close());

  // admin-ii hiideg zuiliig shuud DB-d hiij turshina
  Future<void> setStatus(int id, ShipmentStatus s) => db.update(
    'shipments',
    {'status': s.index},
    where: 'id = ?',
    whereArgs: [id],
  );

  test('нэмэхэд том үсэг болж, түүхэнд 1 мөр бичигдэнэ', () async {
    final s = await repo.add(
      ownerId: sara,
      trackCode: ' zt7312048865 ',
      description: 'Ширээний чийдэн',
    );
    expect(s.trackCode, 'ZT7312048865');
    expect(s.status, ShipmentStatus.registered);

    final h = await repo.history(s.id!);
    expect(h.length, 1);
    expect(h.first.status, ShipmentStatus.registered);
  });

  test('ижил трак код (жижиг үсгээр ч) давхардахгүй', () async {
    await repo.add(ownerId: sara, trackCode: 'SF1432987650', description: 'а');
    await expectLater(
      () => repo.add(ownerId: bat, trackCode: 'sf1432987650', description: 'б'),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          ShipmentRepository.duplicateTrack,
        ),
      ),
    );
  });

  test('listMine зөвхөн өөрийн ачааг буцаана', () async {
    await repo.add(ownerId: sara, trackCode: 'AAAA11111', description: 'а');
    await repo.add(ownerId: bat, trackCode: 'BBBB22222', description: 'б');
    final mine = await repo.listMine(sara);
    expect(mine.map((s) => s.trackCode), ['AAAA11111']);
  });

  test('бусдын ачааг findById-аар харж чадахгүй', () async {
    final s = await repo.add(
      ownerId: sara,
      trackCode: 'AAAA11111',
      description: 'а',
    );
    expect(await repo.findById(s.id!, ownerId: bat), isNull);
    final own = await repo.findById(s.id!, ownerId: sara);
    expect(own?.ownerName, 'Сараа');
  });

  test('Бүртгүүлсэн биш бол засах, устгах боломжгүй', () async {
    final s = await repo.add(
      ownerId: sara,
      trackCode: 'AAAA11111',
      description: 'а',
    );
    await setStatus(s.id!, ShipmentStatus.inWarehouse);

    await expectLater(
      () => repo.update(
        id: s.id!,
        ownerId: sara,
        trackCode: 'AAAA11111',
        description: 'шинэ',
      ),
      throwsA(isA<AppException>()),
    );
    await expectLater(
      () => repo.delete(id: s.id!, ownerId: sara),
      throwsA(isA<AppException>()),
    );
  });

  test(
    'бусдын ачааг устгаж чадахгүй, өөрийнхөө ачааг устгахад түүх хамт устна',
    () async {
      final s = await repo.add(
        ownerId: sara,
        trackCode: 'AAAA11111',
        description: 'а',
      );
      await expectLater(
        () => repo.delete(id: s.id!, ownerId: bat),
        throwsA(isA<AppException>()),
      );

      await repo.delete(id: s.id!, ownerId: sara);
      expect(await repo.listMine(sara), isEmpty);
      expect(await repo.history(s.id!), isEmpty);
    },
  );
}
