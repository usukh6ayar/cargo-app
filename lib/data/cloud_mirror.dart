import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/shipment_status.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';

// Firestore-oos irsen neg achaa (owner_id n tohooromj bur deer oor tul utsaar tanina)
class CloudShipment {
  final String trackCode;
  final String description;
  final double? weightKg;
  final int? price;
  final bool isPaid;
  final ShipmentStatus status;
  final List<DateTime> history; // index = tolov, value = orson ognoo
  final DateTime updatedAt;
  final String ownerName;
  final String ownerPhone;

  const CloudShipment({
    required this.trackCode,
    required this.description,
    this.weightKg,
    this.price,
    this.isPaid = false,
    this.status = ShipmentStatus.registered,
    this.history = const [],
    required this.updatedAt,
    required this.ownerName,
    required this.ownerPhone,
  });
}

// SQLite = undsen ogogdol. Firebase = tohooromj hoorondiin huulbar.
// Mirror-iin aldaa app-iig zogsoohgui: buh method dotroo aldaagaa barina.
abstract class CloudMirror {
  Future<void> signIn(AppUser user, String password);
  Future<void> signOut();

  // nuuts ug zov bol hereglegchiin ner, ugui bol null
  Future<String?> fetchUserName(String phone, String password);

  // true = Firestore huleej avsan
  Future<bool> upsertShipment(
    Shipment s, {
    required List<DateTime> history,
    bool isNew = false,
  });
  Future<void> deleteShipment(String trackCode);

  // ownerPhone null = admin, buh achaa. Holbolt/erh bhgui bol null butsaana
  Future<List<CloudShipment>?> fetchShipments({String? ownerPhone});
}

// test bolon Firebase ajillahgui uyd
class NoopMirror implements CloudMirror {
  const NoopMirror();
  @override
  Future<void> signIn(AppUser user, String password) async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<String?> fetchUserName(String phone, String password) async => null;
  @override
  Future<bool> upsertShipment(
    Shipment s, {
    required List<DateTime> history,
    bool isNew = false,
  }) async => false;
  @override
  Future<void> deleteShipment(String trackCode) async {}
  @override
  Future<List<CloudShipment>?> fetchShipments({String? ownerPhone}) async =>
      null;
}

class FirebaseMirror implements CloudMirror {
  FirebaseMirror(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  Future<void> _authReady = Future.value();

  static const _timeout = Duration(seconds: 10);

  // Firebase Auth email shaarddag tul utasnaas email hiine
  static String emailOf(String phone) => '$phone@cargo.app';

  @override
  Future<void> signIn(AppUser user, String password) {
    _authReady = _safe(() async {
      final email = emailOf(user.phone);
      try {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } on FirebaseAuthException catch (e) {
        // Firebase-d haraahan bhgui (jish: shine hereglegch, seed admin)
        if (e.code != 'user-not-found' && e.code != 'invalid-credential') {
          rethrow;
        }
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      // admin role-iig zovhon console-oos ogno, rules ch zovshoorohgui
      if (user.role == UserRole.user) {
        await _db.doc('users/${_auth.currentUser!.uid}').set({
          'name': user.name,
          'phone': user.phone,
          'role': 'user',
        }, SetOptions(merge: true));
      }
    });
    return _authReady;
  }

  @override
  Future<void> signOut() {
    _authReady = _safe(_auth.signOut);
    return _authReady;
  }

  @override
  Future<String?> fetchUserName(String phone, String password) async {
    String? name;
    await _safe(() async {
      final cred = await _auth
          .signInWithEmailAndPassword(email: emailOf(phone), password: password)
          .timeout(_timeout);
      final doc = await _db
          .doc('users/${cred.user!.uid}')
          .get()
          .timeout(_timeout);
      // admin-iig aplaas uusgehgui, tohooromj bur deer beleh baidag
      if (doc.data()?['role'] == 'user') name = doc.data()?['name'] as String?;
    });
    return name;
  }

  // trak kod davhardahgui tul doc id bolgoj ashiglana
  @override
  Future<bool> upsertShipment(
    Shipment s, {
    required List<DateTime> history,
    bool isNew = false,
  }) => _safe(() async {
    await _authReady;
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Firebase-d nevtreegui');
    await _db
        .doc('shipments/${s.trackCode}')
        .set({
          // ownerUid-g zovhon uusgehed bichne, admin oorchilj chadahgui
          if (isNew) 'ownerUid': uid,
          'trackCode': s.trackCode,
          'description': s.description,
          'weightKg': s.weightKg,
          'price': s.price,
          'isPaid': s.isPaid,
          'status': s.status.index,
          'history': [for (final d in history) d.toUtc().toIso8601String()],
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true))
        .timeout(_timeout);
  });

  @override
  Future<void> deleteShipment(String trackCode) => _safe(() async {
    await _authReady;
    await _db.doc('shipments/$trackCode').delete();
  });

  @override
  Future<List<CloudShipment>?> fetchShipments({String? ownerPhone}) async {
    List<CloudShipment>? result;
    await _safe(() async {
      await _authReady;
      final me = _auth.currentUser;
      if (me == null) return;
      final all = _db.collection('shipments');
      // cache bish serverees: hooson cache-iig "ustsan" gej andahgui
      const server = GetOptions(source: Source.server);

      if (ownerPhone != null) {
        // omnoh hereglegchiin session uldsen bol oor hunii achaag avahgui
        if (me.email != emailOf(ownerPhone)) return;
        final docs = await all
            .where('ownerUid', isEqualTo: me.uid)
            .get(server)
            .timeout(_timeout);
        result = [for (final d in docs.docs) _parse(d.data(), '', ownerPhone)];
        return;
      }

      final docs = await all.get(server).timeout(_timeout);
      final users = await _db.collection('users').get(server).timeout(_timeout);
      final byUid = {for (final u in users.docs) u.id: u.data()};
      result = [
        for (final d in docs.docs)
          if (byUid[d.data()['ownerUid']] case final owner?)
            _parse(d.data(), owner['name'] as String, owner['phone'] as String),
      ];
    });
    return result;
  }

  static CloudShipment _parse(
    Map<String, dynamic> d,
    String ownerName,
    String ownerPhone,
  ) {
    // huuchin doc-d history bhgui baij bolno
    final history = d['history'];
    return CloudShipment(
      trackCode: d['trackCode'] as String,
      description: d['description'] as String,
      weightKg: (d['weightKg'] as num?)?.toDouble(),
      price: (d['price'] as num?)?.toInt(),
      isPaid: d['isPaid'] == true,
      status: ShipmentStatus.fromIndex(d['status'] as int),
      history: [
        if (history is List)
          for (final h in history)
            if (DateTime.tryParse('$h') case final date?) date.toLocal(),
      ],
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ownerName: ownerName,
      ownerPhone: ownerPhone,
    );
  }

  // aldaa garval false
  Future<bool> _safe(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (e) {
      // hen nevtersen baisniig haruulbal rules-iin aldaag olohod amar
      debugPrint('Firebase mirror aldaa (${_auth.currentUser?.email}): $e');
      return false;
    }
  }
}
