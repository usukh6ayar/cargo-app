import 'package:cargo/core/shipment_status.dart';
import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:cargo/providers/user_shipments_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late UserShipmentsProvider p;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    db = await AppDatabase.open(
      path: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    final user = await AuthRepository(db)
        .register(name: 'Сараа', phone: '88001234', password: '123456');
    p = UserShipmentsProvider(ShipmentRepository(db), user.id);
  });

  tearDown(() => db.close());

  test('load-оос өмнө items null, дараа нь хоосон жагсаалт', () async {
    expect(p.items, isNull);
    await p.load();
    expect(p.items, isEmpty);
    expect(p.error, isNull);
    expect(p.unpaidCount, 0);
  });

  test('төлсөн болон төлөөгүй дүнг тусад нь тооцно', () async {
    await p.add('AAAA11111', 'а');
    await p.add('BBBB22222', 'б');
    await p.add('CCCC33333', 'в');

    final ids = p.items!.map((s) => s.id!).toList();
    await db.update(
      'shipments',
      {'price': 12000},
      where: 'id = ?',
      whereArgs: [ids[0]],
    );
    await db.update(
      'shipments',
      {'price': 6000, 'status': ShipmentStatus.delivered.index},
      where: 'id = ?',
      whereArgs: [ids[1]],
    );
    await ShipmentRepository(db).markPaid(ids[1]);
    // ids[2] jingui -> une null
    await p.load();

    expect(p.unpaidTotal, 12000);
    expect(p.unpaidCount, 1);
    expect(p.unpricedCount, 1);
    expect(p.paidTotal, 6000);
    expect(p.undeliveredTotal, 12000);
    expect(p.undeliveredCount, 2);
    expect(p.unpricedUndeliveredCount, 1);
  });

  test('олгогдоогүй төлсөн ачааны үнэ нийт дүнд орно', () async {
    await p.add('DDDD44444', 'г');
    final id = p.items!.single.id!;
    await db.update(
      'shipments',
      {'price': 9000},
      where: 'id = ?',
      whereArgs: [id],
    );
    await ShipmentRepository(db).markPaid(id);
    await p.load();

    expect(p.undeliveredTotal, 9000);
    expect(p.unpaidTotal, 0);
  });
}
