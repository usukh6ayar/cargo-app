import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/auth_repository.dart';
import 'data/shipment_repository.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = await AppDatabase.open();
  final prefs = await SharedPreferences.getInstance();

  final authRepo = AuthRepository(db);
  final auth = AuthProvider(authRepo, prefs);
  // restore duustal splash haragdana
  auth.restore();

  runApp(
    CargoApp(
      auth: auth,
      authRepo: authRepo,
      shipmentRepo: ShipmentRepository(db),
    ),
  );
}
