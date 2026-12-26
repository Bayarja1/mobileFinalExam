import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../core/permissions.dart' as permissions;
import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';

class ShipmentDetailProvider extends ChangeNotifier {
  ShipmentDetailProvider(this._repository, this._user, this._id) {
    _subscription = _repository.changes.listen((_) => load());
    load();
  }

  final ShipmentRepository _repository;
  final AppUser _user;
  final int _id;
  late final StreamSubscription<void> _subscription;

  Shipment? _shipment;
  List<StatusEntry> _history = [];
  String? _error;
  bool _isBusy = false;
  bool _disposed = false;

  Shipment? get shipment => _shipment;
  List<StatusEntry> get history => List.unmodifiable(_history);
  String? get error => _error;
  bool get isBusy => _isBusy;

  bool get canModify => _allowed(permissions.canModify);
  bool get canWeigh => _allowed(permissions.canWeigh);
  bool get canAdvance => _allowed(permissions.canAdvance);
  bool get isAdmin => _user.isAdmin;

  bool _allowed(bool Function(AppUser, Shipment) rule) =>
      _shipment != null && rule(_user, _shipment!);

  Future<void> load() async {
    try {
      final shipment = await _repository.get(_user, _id);
      final history = await _repository.history(_user, _id);
      _shipment = shipment;
      _history = history;
      _error = null;
    } on AppException catch (e) {
      _shipment = null;
      _error = e.message;
    } on Exception {
      _error = 'Ачааг уншиж чадсангүй';
    }
    _notify();
  }

  Future<void> update(String trackCode, String description) =>
      _run(() => _repository.update(_user, _id, trackCode, description));

  Future<void> delete() => _run(() => _repository.delete(_user, _id));

  Future<void> setWeight(int grams) => _run(() => _repository.setWeight(_user, _id, grams));

  Future<void> advance() => _run(() => _repository.advance(_user, _id, from: _shipment!.status));

  Future<void> _run(Future<void> Function() action) async {
    _isBusy = true;
    _notify();
    try {
      await action();
    } finally {
      _isBusy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    super.dispose();
  }
}
