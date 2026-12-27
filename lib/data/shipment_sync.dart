import 'package:sqflite/sqflite.dart';

import '../core/shipment_status.dart';
import '../models/shipment.dart';
import '../models/status_event.dart';
import 'cloud_mirror.dart';

// SQLite <-> Firestore hoyor taliin sync.
// synced = 0: ene tohooromj deer oorchlogdood Firestore-d hurch amjaagui.
class ShipmentSync {
  ShipmentSync(this._db, this._mirror);
  final Database _db;
  final CloudMirror _mirror;

  // ownerId null = admin. true = SQLite oorchlogdson
  Future<bool> run({int? ownerId}) async {
    final isAdmin = ownerId == null;
    final before = {for (final s in await _local(_db, ownerId)) s.trackCode: s};
    final cloud = await _mirror.fetchShipments(
      ownerPhone: isAdmin ? null : await _phoneOf(ownerId),
    );
    // internet, erh bhgui -> SQLite heveeree
    if (cloud == null) return false;

    var changed = false;
    final toPush = <(Shipment, CloudShipment)>[];
    await _db.transaction((txn) async {
      for (final c in cloud) {
        final local = await _byCode(txn, c.trackCode);
        final owner = ownerId ?? await _ownerIdOf(txn, c);
        // ijil trak kodtoi ch oor ezentei bol Firestore-iinh huchintei
        if (local != null &&
            local.ownerId == owner &&
            _keepLocal(local, c, isAdmin)) {
          final allowed = isAdmin || canEdit(local.status);
          if (!local.synced && allowed) toPush.add((local, c));
        } else if (await _applyCloud(txn, local, c, owner)) {
          changed = true;
        }
      }
    });

    final cloudCodes = {for (final c in cloud) c.trackCode};
    for (final s in before.values) {
      if (cloudCodes.contains(s.trackCode)) continue;
      if (s.synced) {
        // omno n Firestore-d baisan, odoo alga -> oor tohooromj deer ustgasan
        final n = await _db.delete(
          'shipments',
          where: 'id = ? AND synced = 1 AND status = ?',
          whereArgs: [s.id, ShipmentStatus.registered.index],
        );
        if (n > 0) changed = true;
      } else if (!isAdmin) {
        // shine doc-iig zovhon ezen n, "Burtguulsen" tolovtei uusgene
        final first = s.atStep(ShipmentStatus.registered, weighed: false);
        if (await _upload(first, isNew: true) && canEdit(s.status)) {
          await markSynced(s);
        }
      }
    }

    for (final (s, c) in toPush) {
      var ok = true;
      for (final step in uploadSteps(s, c.status)) {
        ok = ok && await _upload(step);
      }
      if (ok) await markSynced(s);
    }
    return changed;
  }

  // ilgeej baih hoorond dahin oorchlogdson bol synced bolgohgui
  Future<void> markSynced(Shipment s) => _db.update(
    'shipments',
    {'synced': 1},
    where:
        'id = ? AND track_code = ? AND description = ? AND status = ? '
        'AND COALESCE(weight_kg, 0) = ? AND is_paid = ?',
    whereArgs: [
      s.id,
      s.trackCode,
      s.description,
      s.status.index,
      s.weightKg ?? 0,
      s.isPaid ? 1 : 0,
    ],
  );

  // Firestore rules: neg udaad neg shat, jing zovhon 1-r shatand
  static List<Shipment> uploadSteps(Shipment s, ShipmentStatus cloud) => [
    if (canEdit(cloud) && !canEdit(s.status))
      s.atStep(ShipmentStatus.inWarehouse, weighed: false),
    for (final step in ShipmentStatus.values)
      if (step == s.status ||
          (step.index >= cloud.index &&
              step.index < s.status.index &&
              !canEdit(step)))
        s.atStep(step),
  ];

  // tolov zovhon uragshaa yavdag tul iluu yavsan tal n zov
  bool _keepLocal(Shipment s, CloudShipment c, bool isAdmin) {
    if (s.status != c.status) return s.status.index > c.status.index;
    if (s.synced) return false;
    if (c.isPaid && !s.isPaid) return false;
    if (c.weightKg != null && s.weightKg == null) return false;
    // "Burtguulsen"-ees hoish ezen oorchloh erhgui
    return isAdmin || canEdit(s.status);
  }

  Future<bool> _applyCloud(
    Transaction txn,
    Shipment? local,
    CloudShipment c,
    int owner,
  ) async {
    final dates = [
      for (final s in ShipmentStatus.values.take(c.status.index + 1))
        s.index < c.history.length ? c.history[s.index] : c.updatedAt,
    ];
    final values = {
      'owner_id': owner,
      'track_code': c.trackCode,
      'description': c.description,
      'weight_kg': c.weightKg,
      'price': c.price,
      'is_paid': c.isPaid ? 1 : 0,
      'status': c.status.index,
      'synced': 1,
    };

    final int id;
    if (local == null) {
      id = await txn.insert('shipments', {
        ...values,
        'created_at': dates.first.toIso8601String(),
      });
    } else {
      id = local.id!;
      await txn.update('shipments', values, where: 'id = ?', whereArgs: [id]);
    }

    // zovhon dutuu tuuhiig nemne
    final known = {for (final e in await _history(txn, id)) e.status};
    for (final (i, date) in dates.indexed) {
      final status = ShipmentStatus.fromIndex(i);
      if (known.contains(status)) continue;
      await txn.insert(
        'status_history',
        StatusEvent(shipmentId: id, status: status, changedAt: date).toMap(),
      );
    }

    return local == null ||
        local.ownerId != owner ||
        local.description != c.description ||
        local.weightKg != c.weightKg ||
        local.price != c.price ||
        local.isPaid != c.isPaid ||
        local.status != c.status;
  }

  // ezen n ene tohooromj deer bhgui bol nuuts uggui mor uusgene:
  // hooson hash-aar nevterch chadahgui, Firebase-eer batalgaajsanii daraa bogloh
  Future<int> _ownerIdOf(Transaction txn, CloudShipment c) async {
    final rows = await txn.query(
      'users',
      columns: ['id'],
      where: 'phone = ?',
      whereArgs: [c.ownerPhone],
    );
    if (rows.isNotEmpty) return rows.first['id'] as int;
    return txn.insert('users', {
      'name': c.ownerName,
      'phone': c.ownerPhone,
      'password_hash': '',
      'salt': '',
      'role': 'user',
    });
  }

  Future<bool> _upload(Shipment s, {bool isNew = false}) async {
    final events = await _history(_db, s.id!);
    return _mirror.upsertShipment(
      s,
      history: [
        for (final e in events)
          if (e.status.index <= s.status.index) e.changedAt,
      ],
      isNew: isNew,
    );
  }

  Future<List<Shipment>> _local(DatabaseExecutor db, int? ownerId) async {
    final rows = await db.query(
      'shipments',
      where: ownerId == null ? null : 'owner_id = ?',
      whereArgs: ownerId == null ? null : [ownerId],
    );
    return rows.map(Shipment.fromMap).toList();
  }

  Future<Shipment?> _byCode(DatabaseExecutor db, String code) async {
    final rows = await db.query(
      'shipments',
      where: 'track_code = ?',
      whereArgs: [code],
    );
    return rows.isEmpty ? null : Shipment.fromMap(rows.first);
  }

  Future<List<StatusEvent>> _history(DatabaseExecutor db, int id) async {
    final rows = await db.query(
      'status_history',
      where: 'shipment_id = ?',
      whereArgs: [id],
      orderBy: 'id',
    );
    return rows.map(StatusEvent.fromMap).toList();
  }

  Future<String> _phoneOf(int userId) async {
    final rows = await _db.query(
      'users',
      columns: ['phone'],
      where: 'id = ?',
      whereArgs: [userId],
    );
    return rows.first['phone'] as String;
  }
}
