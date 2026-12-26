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

  Matcher appError(String msg) =>
      throwsA(isA<AppException>().having((e) => e.message, 'message', msg));

  test('трак код эсвэл утсаар хайх, төлвөөр шүүх', () async {
    final a = await repo.add(
      ownerId: sara,
      trackCode: 'SF1432987650',
      description: 'а',
    );
    await repo.add(ownerId: bat, trackCode: 'YT8890123456', description: 'б');
    await repo.advance(a.id!);

    expect((await repo.listAll()).length, 2);
    expect((await repo.listAll(query: 'sf14')).map((s) => s.trackCode), [
      'SF1432987650',
    ]);
    expect((await repo.listAll(query: '9911')).single.ownerName, 'Бат');
    expect(
      (await repo.listAll(status: ShipmentStatus.inWarehouse)).single.trackCode,
      'SF1432987650',
    );

    final counts = await repo.countByStatus();
    expect(counts[ShipmentStatus.registered], 1);
    expect(counts[ShipmentStatus.inWarehouse], 1);
  });

  test('жин зөвхөн Агуулахад ирсэн үед, үнэ автоматаар бодогдоно', () async {
    final s = await repo.add(
      ownerId: sara,
      trackCode: 'SF1432987650',
      description: 'а',
    );
    await expectLater(
      () => repo.weigh(s.id!, 2),
      appError(ShipmentRepository.notWeighable),
    );

    await repo.advance(s.id!);
    await expectLater(() => repo.weigh(s.id!, 0), appError('0 < жин ≤ 1000'));
    await expectLater(
      () => repo.weigh(s.id!, 1001),
      appError('0 < жин ≤ 1000'),
    );

    await repo.weigh(s.id!, 2.4);
    final w = await repo.findById(s.id!);
    expect(w?.weightKg, 2.4);
    expect(w?.price, 6480); // 2.4 * 2700
  });

  test('жингүй ачааг тээвэрлэх рүү шилжүүлэхгүй, түүх нэмэгдэхгүй', () async {
    final s = await repo.add(
      ownerId: sara,
      trackCode: 'SF1432987650',
      description: 'а',
    );
    await repo.advance(s.id!);
    await expectLater(
      () => repo.advance(s.id!),
      appError('Жингүй ачааг тээвэрлэх боломжгүй'),
    );
    // transaction rollback: tuuhend 2 mor l baina
    expect((await repo.history(s.id!)).length, 2);
    expect((await repo.findById(s.id!))?.status, ShipmentStatus.inWarehouse);
  });

  test('Олгосон хүртэл нэг нэгээр явж, түүх 5 мөртэй болно', () async {
    final s = await repo.add(
      ownerId: sara,
      trackCode: 'SF1432987650',
      description: 'а',
    );
    await repo.advance(s.id!);
    await repo.weigh(s.id!, 1);
    expect(await repo.advance(s.id!), ShipmentStatus.inTransit);
    expect(await repo.advance(s.id!), ShipmentStatus.arrivedUb);
    expect(await repo.advance(s.id!), ShipmentStatus.delivered);

    await expectLater(
      () => repo.advance(s.id!),
      appError('Ачаа аль хэдийн олгогдсон'),
    );
    final h = await repo.history(s.id!);
    expect(h.map((e) => e.status), ShipmentStatus.values);
  });
}
