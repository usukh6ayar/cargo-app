import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/auth_repository.dart';
import 'data/shipment_repository.dart';
import 'providers/auth_provider.dart';
import 'router.dart';
import 'theme.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.auth,
    required this.authRepo,
    required this.shipmentRepo,
  });
  final AuthProvider auth;
  final AuthRepository authRepo;
  final ShipmentRepository shipmentRepo;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  // router-iig neg l udaa uusgene, build bolgond bish
  late final GoRouter _router = buildRouter(widget.auth);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: widget.authRepo),
        Provider.value(value: widget.shipmentRepo),
        ChangeNotifierProvider.value(value: widget.auth),
      ],
      child: MaterialApp.router(
        title: 'Ачаа',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routerConfig: _router,
      ),
    );
  }
}
