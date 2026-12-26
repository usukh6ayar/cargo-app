import 'package:cloud_firestore/cloud_firestore.dart';
// firebase_auth-d bas AuthProvider gedeg class bii tul zovhon FirebaseAuth-g avna
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/auth_repository.dart';
import 'data/cloud_mirror.dart';
import 'data/shipment_repository.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await AppDatabase.open();
  final prefs = await SharedPreferences.getInstance();
  final mirror = await _initMirror();

  final authRepo = AuthRepository(db);
  final auth = AuthProvider(authRepo, prefs, mirror: mirror);
  // restore duustal splash haragdana
  auth.restore();

  runApp(
    CargoApp(
      auth: auth,
      authRepo: authRepo,
      shipmentRepo: ShipmentRepository(db, mirror: mirror),
    ),
  );
}

// Firebase asahgui bol app SQLite-aar l ajillasaar baina
Future<CloudMirror> _initMirror() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseMirror(FirebaseAuth.instance, FirebaseFirestore.instance);
  } catch (e) {
    debugPrint('Firebase asaagui: $e');
    return const NoopMirror();
  }
}
