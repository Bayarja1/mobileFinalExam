import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/shipment_repository.dart';
import '../models/app_user.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';

class ShipmentsProvider extends ChangeNotifier {
  ShipmentsProvider(this._repository) {
    _subscription = _repository.changes.listen((_) => load());
  }

  final ShipmentRepository _repository;
  late final StreamSubscription<void> _subscription;

  AppUser? _user;
  List<Shipment> _items = [];
  Map<ShipmentStatus, int> _counts = {};
  int _outstanding = 0;
  String _query = '';
  ShipmentStatus? _filter;
  bool _isLoading = false;
  String? _syncNotice;
  String? _error;
  int _requestId = 0;

  List<Shipment> get items => List.unmodifiable(_items);
  Map<ShipmentStatus, int> get counts => Map.unmodifiable(_counts);
  int get totalCount => _counts.values.fold(0, (a, b) => a + b);
  int get outstanding => _outstanding;
  ShipmentStatus? get filter => _filter;
  bool get isSearching => _query.trim().isNotEmpty || _filter != null;
  bool get isLoading => _isLoading;
  String? get syncNotice => _syncNotice;
  String? get error => _error;

  void bind(AppUser? user) {
    if (user?.id == _user?.id) return;
    _user = user;
    _requestId++;
    _items = [];
    _counts = {};
    _outstanding = 0;
    _query = '';
    _filter = null;
    _error = null;
    _syncNotice = null;
    _isLoading = false;
    if (user == null) {
      notifyListeners();
    } else {
      refresh();
    }
  }

  Future<void> refresh() async {
    final user = _user;
    if (user == null) return;
    await load();
    final ok = await _repository.sync(user);
    if (_user?.id != user.id) return;
    if (ok) {
      _syncNotice = null;
    } else if (_repository.isCloudConnected) {
      _syncNotice = 'Зарим өөрчлөлт үүлэнд хадгалагдаагүй байна';
    } else {
      _syncNotice = 'Үүлтэй холбогдоогүй. Гараад дахин нэвтэрнэ үү';
    }
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    load();
  }

  void setFilter(ShipmentStatus? status) {
    _filter = status;
    load();
  }

  Future<void> load() async {
    final user = _user;
    if (user == null) return;
    final id = ++_requestId; // хоцорч ирсэн хуучин хайлтын хариуг үл тооно
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _repository.list(user, query: _query, status: _filter);
      final counts = await _repository.countByStatus(user);
      final outstanding = user.isAdmin ? 0 : outstandingTotal(await _repository.list(user));
      if (id != _requestId) return;
      _items = items;
      _counts = counts;
      _outstanding = outstanding;
    } on Exception {
      if (id == _requestId) _error = 'Ачааг уншиж чадсангүй';
    }
    if (id != _requestId) return;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> create(String trackCode, String description) =>
      _repository.create(_user!, trackCode, description);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
