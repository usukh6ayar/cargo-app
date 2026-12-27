import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/route_guard.dart';
import 'data/shipment_repository.dart';
import 'providers/admin_shipments_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/user_shipments_provider.dart';
import 'screens/admin_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/shipment_detail_screen.dart';
import 'screens/shipment_form_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/user_home_screen.dart';

GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    // auth oorchlogdoh bolgond redirect dahin ajillana
    refreshListenable: auth,
    redirect: (context, state) => guard(
      restoring: auth.restoring,
      role: auth.user?.role,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      // /user doorh buh delgets neg UserShipmentsProvider-iig huvaaltsana,
      // logout hiihed shell ustaj provider dispose bolno
      ShellRoute(
        builder: (context, state, child) => ChangeNotifierProvider(
          create: (c) =>
              UserShipmentsProvider(c.read<ShipmentRepository>(), auth.user!.id)
                ..refresh(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/user',
            builder: (_, _) => const UserHomeScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, _) => const ShipmentFormScreen(),
              ),
              GoRoute(
                path: 'shipment/:id',
                builder: (_, state) =>
                    ShipmentDetailScreen(shipmentId: _id(state)),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, state) =>
                        ShipmentFormScreen(shipmentId: _id(state)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => ChangeNotifierProvider(
          create: (c) =>
              AdminShipmentsProvider(c.read<ShipmentRepository>())..refresh(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/admin',
            builder: (_, _) => const AdminHomeScreen(),
            routes: [
              GoRoute(
                path: 'shipment/:id',
                builder: (_, state) =>
                    ShipmentDetailScreen(shipmentId: _id(state)),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// buruu id bol -1 -> "Ачаа олдсонгүй" haragdana
int _id(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
