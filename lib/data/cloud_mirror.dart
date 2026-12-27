import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/shipment.dart';

// SQLite = undsen ogogdol. Firebase = huulbar.
// Mirror-iin aldaa app-iig zogsoohgui: buh method dotroo aldaagaa barina.
abstract class CloudMirror {
  Future<void> signIn(AppUser user, String password);
  Future<void> signOut();
  Future<void> upsertShipment(Shipment s, {bool isNew = false});
  Future<void> deleteShipment(String trackCode);
}

// test bolon Firebase ajillahgui uyd
class NoopMirror implements CloudMirror {
  const NoopMirror();
  @override
  Future<void> signIn(AppUser user, String password) async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<void> upsertShipment(Shipment s, {bool isNew = false}) async {}
  @override
  Future<void> deleteShipment(String trackCode) async {}
}

class FirebaseMirror implements CloudMirror {
  FirebaseMirror(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  Future<void> _authReady = Future.value();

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

  // trak kod davhardahgui tul doc id bolgoj ashiglana
  @override
  Future<void> upsertShipment(Shipment s, {bool isNew = false}) =>
      _safe(() async {
        await _authReady;
        final uid = _auth.currentUser?.uid;
        if (uid == null) return;
        await _db.doc('shipments/${s.trackCode}').set({
          // ownerUid-g zovhon uusgehed bichne, admin oorchilj chadahgui
          if (isNew) 'ownerUid': uid,
          'trackCode': s.trackCode,
          'description': s.description,
          'weightKg': s.weightKg,
          'price': s.price,
          'isPaid': s.isPaid,
          'status': s.status.index,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });

  @override
  Future<void> deleteShipment(String trackCode) => _safe(() async {
    await _authReady;
    await _db.doc('shipments/$trackCode').delete();
  });

  Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      // hen nevtersen baisniig haruulbal rules-iin aldaag olohod amar
      debugPrint('Firebase mirror aldaa (${_auth.currentUser?.email}): $e');
    }
  }
}
