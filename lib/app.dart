// show: firebase_auth-д ч `AuthProvider` гэсэн класс бий (нэрийн давхцал).
import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/auth_repository.dart';
import 'data/firebase/cloud_auth_repository.dart';
import 'data/firebase/shipment_cloud_repository.dart';
import 'data/local/shipment_dao.dart';
import 'data/local/user_dao.dart';
import 'data/shipment_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/shipments_provider.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.database, this.firebaseAuth, this.firestore});

  final Database database;
  final FirebaseAuth? firebaseAuth;
  final FirebaseFirestore? firestore;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final bool _hasCloud = widget.firebaseAuth != null && widget.firestore != null;
  late final CloudAuthRepository? _cloudAuth = _hasCloud
      ? CloudAuthRepository(widget.firebaseAuth!, widget.firestore!)
      : null;
  late final ShipmentCloudRepository? _cloudShipments = _hasCloud
      ? ShipmentCloudRepository(widget.firebaseAuth!, widget.firestore!)
      : null;

  late final AuthRepository _authRepository = AuthRepository(
    UserDao(widget.database),
    cloud: _cloudAuth,
  );
  late final ShipmentRepository _shipmentRepository = ShipmentRepository(
    ShipmentDao(widget.database),
    cloud: _cloudShipments,
  );

  late final AuthProvider _auth = AuthProvider(_authRepository);
  late final ShipmentsProvider _shipments = ShipmentsProvider(_shipmentRepository);
  late final GoRouter _router = createRouter(_auth);

  @override
  void initState() {
    super.initState();
    _auth.addListener(_onUserChanged);
    _auth.restore();
  }

  void _onUserChanged() => _shipments.bind(_auth.user);

  @override
  void dispose() {
    _auth.removeListener(_onUserChanged);
    _router.dispose();
    _shipments.dispose();
    _auth.dispose();
    _shipmentRepository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: _shipmentRepository),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _shipments),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routerConfig: _router,
      ),
    );
  }
}
