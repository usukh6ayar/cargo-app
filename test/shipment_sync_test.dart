import 'dart:io';

import 'package:cargo/core/shipment_status.dart';
import 'package:cargo/data/app_database.dart';
import 'package:cargo/data/auth_repository.dart';
import 'package:cargo/data/cloud_mirror.dart';
import 'package:cargo/data/shipment_repository.dart';
import 'package:cargo/data/shipment_sync.dart';
import 'package:cargo/models/app_user.dart';
import 'package:cargo/models/shipment.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Firestore-iin orond: hoyor "tohooromj" neg FakeCloud-iig huvaaltsana
class FakeCloud {
  final docs = <String, CloudShipment>{};
  final accounts = <String, (String name, String password)>{};
}

class FakeMirror implements CloudMirror {
  FakeMirror(this.cloud);
  final FakeCloud cloud;
  bool online = true;
  AppUser? _me;

  @override
  Future<void> signIn(AppUser user, String password) async {
    _me = user;
    if (!user.isAdmin && online) {
      cloud.accounts[user.phone] = (user.name, password);
    }
  }

  @override
  Future<void> signOut() async => _me = null;

  @override
  Future<String?> fetchUserName(String phone, String password) async {
    final a = cloud.accounts[phone];
    return online && a?.$2 == password ? a?.$1 : null;
  }

  // firestore.rules-iin gol durmuudiig davtana
  @override
  Future<bool> upsertShipment(
    Shipment s, {
    required List<DateTime> history,
    bool isNew = false,
  }) async {
    final me = _me;
    if (!online || me == null) return false;
    final old = cloud.docs[s.trackCode];
    if (old == null) {
      if (me.isAdmin || !isNew || s.status.index != 0) return false;
      if (s.weightKg != null || s.price != null) return false;
    } else if (me.isAdmin) {
      final step = s.status.index - old.status.index;
      if (step != 0 && step != 1) return false;
      if (s.weightKg != old.weightKg && old.status.index != 1) return false;
    } else {
      if (old.ownerPhone != me.phone) return false;
      if (old.status.index != 0 || s.status.index != 0) return false;
    }
    cloud.docs[s.trackCode] = CloudShipment(
      trackCode: s.trackCode,
      description: s.description,
      weightKg: s.weightKg,
      price: s.price,
      isPaid: s.isPaid,
      status: s.status,
      history: history,
      updatedAt: DateTime.now(),
      ownerName: old?.ownerName ?? me.name,
      ownerPhone: old?.ownerPhone ?? me.phone,
    );
    return true;
  }

  @override
  Future<void> deleteShipment(String trackCode) async {
    if (online) cloud.docs.remove(trackCode);
  }

  @override
  Future<List<CloudShipment>?> fetchShipments({String? ownerPhone}) async {
    if (!online || _me == null) return null;
    return [
      for (final d in cloud.docs.values)
        if (ownerPhone == null || d.ownerPhone == ownerPhone) d,
    ];
  }
}

// neg utas: ooriin SQLite, nevtrelt, repository-toi
class Device {
  Device(this.db, this.mirror, this.auth)
    : repo = ShipmentRepository(db, mirror: mirror);
  final Database db;
  final FakeMirror mirror;
  final AuthProvider auth;
  final ShipmentRepository repo;

  int get userId => auth.user!.id;

  static Future<Device> open(FakeCloud cloud) async {
    final mirror = FakeMirror(cloud);
    // inMemoryDatabasePath neg process-d huvaaltsagddag tul tus tusdaa file
    final dir = await Directory.systemTemp.createTemp('cargo_sync');
    addTearDown(() => dir.delete(recursive: true));
    final db = await AppDatabase.open(
      path: '${dir.path}/cargo.db',
      factory: databaseFactoryFfi,
    );
    SharedPreferences.setMockInitialValues({});
    final auth = AuthProvider(
      AuthRepository(db),
      await SharedPreferences.getInstance(),
      mirror: mirror,
    );
    return Device(db, mirror, auth);
  }
}

// mirror-iin ajillagaag repository huleedeggui tul duusahiig n huleene
Future<void> settle() => Future.delayed(const Duration(milliseconds: 60));

void main() {
  late FakeCloud cloud;
  late Device phone; // hereglegchiin utas
  late Device admin; // adminii utas

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    cloud = FakeCloud();
    phone = await Device.open(cloud);
    admin = await Device.open(cloud);
    await phone.auth.register('Сараа', '88001234', '123456');
    await admin.auth.login(seedAdminPhone, seedAdminPassword);
  });

  tearDown(() async {
    await settle();
    await phone.db.close();
    await admin.db.close();
  });

  Future<Shipment> add(String code) async {
    final s = await phone.repo.add(
      ownerId: phone.userId,
      trackCode: code,
      description: 'Гутал',
    );
    await settle();
    return s;
  }

  test('хэрэглэгчийн ачаа админд, админы төлөв хэрэглэгчид очно', () async {
    final mine = await add('AAAA11111');

    expect(await admin.repo.sync(), isTrue);
    final seen = (await admin.repo.listAll()).single;
    expect(seen.ownerName, 'Сараа');
    expect(seen.ownerPhone, '88001234');

    await admin.repo.advance(seen.id!);
    await admin.repo.weigh(seen.id!, 2);
    await admin.repo.advance(seen.id!);
    await admin.repo.markPaid(seen.id!);
    await settle();

    expect(await phone.repo.sync(ownerId: phone.userId), isTrue);
    final updated = (await phone.repo.findById(mine.id!))!;
    expect(updated.status, ShipmentStatus.inTransit);
    expect(updated.weightKg, 2);
    expect(updated.price, 5400);
    expect(updated.isPaid, isTrue);

    // tuuhiin ognoo admin-iihtai ijil
    final a = await admin.repo.history(seen.id!);
    final b = await phone.repo.history(mine.id!);
    expect(b.map((e) => e.status), a.map((e) => e.status));
    expect(b.map((e) => e.changedAt), a.map((e) => e.changedAt));

    // oorchlolt bhgui bol dahin achaalahgui
    expect(await phone.repo.sync(ownerId: phone.userId), isFalse);
  });

  test('шинэ төхөөрөмж дээр нэвтрэхэд бүртгэл, ачаа татагдана', () async {
    await add('AAAA11111');
    final second = await Device.open(cloud);

    expect(await second.auth.login('88001234', 'buruu12'), isFalse);
    expect(await second.auth.login('88001234', '123456'), isTrue);
    expect(second.auth.user?.name, 'Сараа');

    await second.repo.sync(ownerId: second.userId);
    final items = await second.repo.listMine(second.userId);
    expect(items.map((s) => s.trackCode), ['AAAA11111']);
    await second.db.close();
  });

  test('синкээр ирсэн эзэн нууц үггүйгээр нэвтэрч чадахгүй', () async {
    await add('AAAA11111');
    await admin.repo.sync();
    await admin.auth.logout();

    expect(await admin.auth.login('88001234', ''), isFalse);
    expect(await admin.auth.login('88001234', '123456'), isTrue);
    expect(await admin.repo.listMine(admin.userId), hasLength(1));
  });

  test('офлайн өөрчлөлтүүд холбогдоход илгээгдэнэ', () async {
    phone.mirror.online = false;
    await add('AAAA11111');
    expect(cloud.docs, isEmpty);
    expect(await phone.repo.sync(ownerId: phone.userId), isFalse);

    phone.mirror.online = true;
    await phone.repo.sync(ownerId: phone.userId);
    expect(cloud.docs.keys, ['AAAA11111']);

    // admin hed heden shat offline yavuulsan ch neg negeer n ilgeene
    await admin.repo.sync();
    final id = (await admin.repo.listAll()).single.id!;
    admin.mirror.online = false;
    await admin.repo.advance(id);
    await admin.repo.weigh(id, 1.5);
    await admin.repo.advance(id);
    await admin.repo.advance(id);
    await settle();
    expect(cloud.docs['AAAA11111']!.status, ShipmentStatus.registered);

    admin.mirror.online = true;
    await admin.repo.sync();
    final doc = cloud.docs['AAAA11111']!;
    expect(doc.status, ShipmentStatus.arrivedUb);
    expect(doc.weightKg, 1.5);
    expect(doc.history, hasLength(4));
  });

  test('устгасан, код өөрчилсөн ачаа нөгөө талд мөн адил болно', () async {
    final a = await add('AAAA11111');
    final b = await add('BBBB22222');
    await admin.repo.sync();

    await phone.repo.delete(id: a.id!, ownerId: phone.userId);
    await phone.repo.update(
      id: b.id!,
      ownerId: phone.userId,
      trackCode: 'CCCC33333',
      description: 'Малгай',
    );
    await settle();

    expect(await admin.repo.sync(), isTrue);
    final left = (await admin.repo.listAll()).single;
    expect(left.trackCode, 'CCCC33333');
    expect(left.description, 'Малгай');
  });

  test('холболтгүй үед SQLite дэх ачаа устахгүй', () async {
    await add('AAAA11111');
    phone.mirror.online = false;
    expect(await phone.repo.sync(ownerId: phone.userId), isFalse);
    expect(await phone.repo.listMine(phone.userId), hasLength(1));
  });

  test('uploadSteps: төлөв алгасахгүй, жинг 1-р шатанд бичнэ', () {
    final s = Shipment(
      ownerId: 1,
      trackCode: 'AAAA11111',
      description: 'а',
      weightKg: 2,
      price: 5400,
      status: ShipmentStatus.inTransit,
      createdAt: DateTime(2026),
    );
    final steps = ShipmentSync.uploadSteps(s, ShipmentStatus.registered);
    expect(steps.map((e) => (e.status.index, e.weightKg)), [
      (1, null),
      (1, 2.0),
      (2, 2.0),
    ]);
  });
}
