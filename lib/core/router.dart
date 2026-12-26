import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/shipment_detail_provider.dart';
import '../screens/admin_home_screen.dart';
import '../screens/customer_home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/shipment_detail_screen.dart';
import '../screens/shipment_form_screen.dart';

const _publicPaths = {'/login', '/register'};

String? redirectFor({required bool isRestoring, required AppUser? user, required String path}) {
  if (isRestoring) return path == '/splash' ? null : '/splash';
  if (user == null) return _publicPaths.contains(path) ? null : '/login';

  final home = user.isAdmin ? '/admin' : '/home';
  final isAdminPath = path == '/admin' || path.startsWith('/admin/');
  if (path == '/splash' || _publicPaths.contains(path) || isAdminPath != user.isAdmin) return home;
  return null;
}

GoRouter createRouter(AuthProvider auth, {String initialLocation = '/splash'}) => GoRouter(
  initialLocation: initialLocation,
  refreshListenable: auth,
  redirect: (context, state) =>
      redirectFor(isRestoring: auth.isRestoring, user: auth.user, path: state.uri.path),
  routes: [
    GoRoute(
      path: '/splash',
      builder: (_, _) => const Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
    GoRoute(
      path: '/home',
      builder: (_, _) => const CustomerHomeScreen(),
      routes: [
        _profileRoute,
        GoRoute(path: 'new', builder: (_, _) => const ShipmentFormScreen()),
        GoRoute(path: 'shipment/:id', builder: (_, state) => _detail(auth, state)),
      ],
    ),
    GoRoute(
      path: '/admin',
      builder: (_, _) => const AdminHomeScreen(),
      routes: [
        _profileRoute,
        GoRoute(path: 'shipment/:id', builder: (_, state) => _detail(auth, state)),
      ],
    ),
  ],
  errorBuilder: (_, _) => const Scaffold(body: Center(child: Text('Хуудас олдсонгүй'))),
);

final _profileRoute = GoRoute(
  path: 'profile',
  pageBuilder: (_, _) => const NoTransitionPage(child: ProfileScreen()),
);

Widget _detail(AuthProvider auth, GoRouterState state) {
  final user = auth.user;
  if (user == null) return const SizedBox.shrink();
  final id = int.tryParse(state.pathParameters['id']!) ?? 0;
  return ChangeNotifierProvider(
    key: ValueKey(id),
    create: (context) => ShipmentDetailProvider(context.read<ShipmentRepository>(), user, id),
    child: const ShipmentDetailScreen(),
  );
}
