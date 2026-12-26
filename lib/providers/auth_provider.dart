import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../data/auth_repository.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  bool _isRestoring = true;
  bool _isLoading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isRestoring => _isRestoring;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> restore() async {
    try {
      _user = await _repository.restore();
    } on Exception {
      _user = null;
    }
    _isRestoring = false;
    notifyListeners();
  }

  Future<void> login(String phone, String password) =>
      _run(() async => _user = await _repository.login(phone, password));

  Future<void> register(String name, String phone, String password) =>
      _run(() async => _user = await _repository.register(name, phone, password));

  Future<void> logout() => _run(() async {
    await _repository.logout();
    _user = null;
  });

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on AppException catch (e) {
      _error = e.message;
    } on Exception {
      _error = 'Алдаа гарлаа. Дахин оролдоно уу';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
