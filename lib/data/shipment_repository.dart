import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../core/constants.dart';
import '../core/pricing.dart';
import '../core/shipment_status.dart';
import '../core/validators.dart';
import '../models/shipment.dart';
import '../models/status_event.dart';
import 'cloud_mirror.dart';
import 'shipment_sync.dart';

class ShipmentRepository {
  // gadnaas `mirror:` gej damjuulna, test-d ogohgui bol NoopMirror
  ShipmentRepository(this._db, {this._mirror = const NoopMirror()});
  final Database _db;
  final CloudMirror _mirror;
  late final _sync = ShipmentSync(_db, _mirror);

  // ownerId null = admin (buh achaa). true = SQLite-d shine zuil orson
  Future<bool> sync({int? ownerId}) => _sync.run(ownerId: ownerId);

  static const duplicateTrack = 'Трак код бүртгэлтэй';
  static const notEditable = 'Зөвхөн «Бүртгүүлсэн» ачааг өөрчилнө';
  static const notWeighable = 'Жинг зөвхөн «Агуулахад ирсэн» үед оруулна';
  static const notFound = 'Ачаа олдсонгүй';

  // achaa + anhnii tuuhiin mor neg transaction-d bichigdene
  Future<Shipment> add({
    required int ownerId,
    required String trackCode,
    required String description,
  }) async {
    final code = _checkInput(trackCode, description);
    final shipment = Shipment(
      ownerId: ownerId,
      trackCode: code,
      description: description.trim(),
      createdAt: DateTime.now(),
    );
    try {
      final id = await _db.transaction((txn) async {
        final id = await txn.insert('shipments', shipment.toMap());
        await txn.insert(
          'status_history',
          StatusEvent(
            shipmentId: id,
            status: ShipmentStatus.registered,
            changedAt: shipment.createdAt,
          ).toMap(),
        );
        return id;
      });
      final saved = Shipment(
        id: id,
        ownerId: ownerId,
        trackCode: code,
        description: shipment.description,
        createdAt: shipment.createdAt,
      );
      // await hiihgui: internet bhgui bol UI huleelgehgui
      unawaited(_mirrorById(id, isNew: true));
      return saved;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException(duplicateTrack);
      }
      rethrow;
    }
  }

  Future<List<Shipment>> listMine(int ownerId) async {
    final rows = await _db.query(
      'shipments',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
      orderBy: 'id DESC',
    );
    return rows.map(Shipment.fromMap).toList();
  }

  // ownerId ogvol zovhon tuhain hunii achaag butsaana (oor hunii id-g oroh gevel null)
  Future<Shipment?> findById(int id, {int? ownerId}) async {
    final rows = await _db.rawQuery(
      '''
      SELECT s.*, u.name AS owner_name, u.phone AS owner_phone
      FROM shipments s JOIN users u ON u.id = s.owner_id
      WHERE s.id = ? ${ownerId != null ? 'AND s.owner_id = ?' : ''}
      ''',
      // ?ownerId = null bol jagsaaltad nemehgui
      [id, ?ownerId],
    );
    return rows.isEmpty ? null : Shipment.fromMap(rows.first);
  }

  Future<List<StatusEvent>> history(int shipmentId) async {
    final rows = await _db.query(
      'status_history',
      where: 'shipment_id = ?',
      whereArgs: [shipmentId],
      orderBy: 'id',
    );
    return rows.map(StatusEvent.fromMap).toList();
  }

  // WHERE-d status = 0 orson tul admin hodolgochson achaag zasaj chadahgui
  Future<void> update({
    required int id,
    required int ownerId,
    required String trackCode,
    required String description,
  }) async {
    final code = _checkInput(trackCode, description);
    final oldCode = await _trackCodeOf(id);
    try {
      final n = await _db.update(
        'shipments',
        {'track_code': code, 'description': description.trim(), 'synced': 0},
        where: 'id = ? AND owner_id = ? AND status = ?',
        whereArgs: [id, ownerId, ShipmentStatus.registered.index],
      );
      if (n == 0) throw const AppException(notEditable);
      // trak kod = doc id, oorchlogdvol huuchin doc-iig ustgaad shineer uusgene
      final renamed = oldCode != null && oldCode != code;
      if (renamed) unawaited(_mirror.deleteShipment(oldCode));
      unawaited(_mirrorById(id, isNew: renamed));
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException(duplicateTrack);
      }
      rethrow;
    }
  }

  // status_history ON DELETE CASCADE-aar hamt ustana
  Future<void> delete({required int id, required int ownerId}) async {
    final code = await _trackCodeOf(id);
    final n = await _db.delete(
      'shipments',
      where: 'id = ? AND owner_id = ? AND status = ?',
      whereArgs: [id, ownerId, ShipmentStatus.registered.index],
    );
    if (n == 0) throw const AppException(notEditable);
    if (code != null) unawaited(_mirror.deleteShipment(code));
  }

  // ---- admin ----

  Future<void> markPaid(int id) async {
    final n = await _db.update(
      'shipments',
      {'is_paid': 1, 'synced': 0},
      where: 'id = ? AND price IS NOT NULL AND is_paid = 0',
      whereArgs: [id],
    );
    if (n == 0) throw const AppException('Төлбөр бүртгэх боломжгүй');
    unawaited(_mirrorById(id));
  }

  // trak kod esvel utsaar haina, LIKE-iin utga ch parameter-eer damjina
  (String, List<Object?>) _searchWhere(String query) {
    final q = query.trim();
    if (q.isEmpty) return ('1 = 1', const []);
    final like = '%${q.toUpperCase()}%';
    return ('(s.track_code LIKE ? OR u.phone LIKE ?)', [like, like]);
  }

  Future<List<Shipment>> listAll({
    String query = '',
    ShipmentStatus? status,
  }) async {
    final (where, args) = _searchWhere(query);
    final rows = await _db.rawQuery(
      '''
      SELECT s.*, u.name AS owner_name, u.phone AS owner_phone
      FROM shipments s JOIN users u ON u.id = s.owner_id
      WHERE $where ${status != null ? 'AND s.status = ?' : ''}
      ORDER BY s.id DESC
      ''',
      [...args, ?status?.index],
    );
    return rows.map(Shipment.fromMap).toList();
  }

  // shuultiin chip deerh too (hailttai neg nohtsoltei)
  Future<Map<ShipmentStatus, int>> countByStatus({String query = ''}) async {
    final (where, args) = _searchWhere(query);
    final rows = await _db.rawQuery('''
      SELECT s.status, COUNT(*) AS n
      FROM shipments s JOIN users u ON u.id = s.owner_id
      WHERE $where
      GROUP BY s.status
      ''', args);
    return {
      for (final r in rows)
        ShipmentStatus.fromIndex(r['status'] as int): r['n'] as int,
    };
  }

  // une-g serveriin (DB) tald bodno, UI-aas une avahgui
  Future<void> weigh(int id, double weightKg) async {
    if (weightKg <= 0 || weightKg > maxWeightKg) {
      throw const AppException('0 < жин ≤ 1000');
    }
    final n = await _db.update(
      'shipments',
      {'weight_kg': weightKg, 'price': calcPrice(weightKg), 'synced': 0},
      where: 'id = ? AND status = ?',
      whereArgs: [id, ShipmentStatus.inWarehouse.index],
    );
    if (n == 0) throw const AppException(notWeighable);
    unawaited(_mirrorById(id));
  }

  // tolov + tuuhiin mor neg transaction: aldaa garval hoyulaa bichigdehgui
  Future<ShipmentStatus> advance(int id) async {
    final next = await _db.transaction((txn) async {
      final rows = await txn.query(
        'shipments',
        columns: ['status', 'weight_kg'],
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isEmpty) throw const AppException(notFound);
      final current = ShipmentStatus.fromIndex(rows.first['status'] as int);
      final weight = (rows.first['weight_kg'] as num?)?.toDouble();

      final err = advanceError(current, weight);
      if (err != null) throw AppException(err);
      final next = current.next!;

      await txn.update(
        'shipments',
        {'status': next.index, 'synced': 0},
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.insert(
        'status_history',
        StatusEvent(
          shipmentId: id,
          status: next,
          changedAt: DateTime.now(),
        ).toMap(),
      );
      return next;
    });
    unawaited(_mirrorById(id));
    return next;
  }

  Future<String?> _trackCodeOf(int id) async {
    final rows = await _db.query(
      'shipments',
      columns: ['track_code'],
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : rows.first['track_code'] as String;
  }

  Future<void> _mirrorById(int id, {bool isNew = false}) async {
    try {
      final s = await findById(id);
      if (s == null) return;
      final dates = [for (final e in await history(id)) e.changedAt];
      final ok = await _mirror.upsertShipment(s, history: dates, isNew: isNew);
      if (ok) await _sync.markSynced(s);
    } catch (_) {
      // mirror-iin aldaa SQLite-iin ajillagaand nolooloh yosgui
    }
  }

  // UI-g toiruulj duudsan ch buruu ogogdol DB-d orohgui
  String _checkInput(String trackCode, String description) {
    final err =
        validateTrackCode(trackCode) ?? validateDescription(description);
    if (err != null) throw AppException(err);
    return normalizeTrackCode(trackCode);
  }
}
