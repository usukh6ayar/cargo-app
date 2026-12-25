import 'package:sqflite/sqflite.dart';

import '../core/app_exception.dart';
import '../core/shipment_status.dart';
import '../core/validators.dart';
import '../models/shipment.dart';
import '../models/status_event.dart';

class ShipmentRepository {
  ShipmentRepository(this._db);
  final Database _db;

  static const duplicateTrack = 'Трак код бүртгэлтэй';
  static const notEditable = 'Зөвхөн «Бүртгүүлсэн» ачааг өөрчилнө';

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
      return Shipment(
        id: id,
        ownerId: ownerId,
        trackCode: code,
        description: shipment.description,
        createdAt: shipment.createdAt,
      );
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
    try {
      final n = await _db.update(
        'shipments',
        {'track_code': code, 'description': description.trim()},
        where: 'id = ? AND owner_id = ? AND status = ?',
        whereArgs: [id, ownerId, ShipmentStatus.registered.index],
      );
      if (n == 0) throw const AppException(notEditable);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException(duplicateTrack);
      }
      rethrow;
    }
  }

  // status_history ON DELETE CASCADE-aar hamt ustana
  Future<void> delete({required int id, required int ownerId}) async {
    final n = await _db.delete(
      'shipments',
      where: 'id = ? AND owner_id = ? AND status = ?',
      whereArgs: [id, ownerId, ShipmentStatus.registered.index],
    );
    if (n == 0) throw const AppException(notEditable);
  }

  // UI-g toiruulj duudsan ch buruu ogogdol DB-d orohgui
  String _checkInput(String trackCode, String description) {
    final err =
        validateTrackCode(trackCode) ?? validateDescription(description);
    if (err != null) throw AppException(err);
    return normalizeTrackCode(trackCode);
  }
}
