import 'dart:isolate';

import '../core/app_exception.dart';
import '../core/password_hasher.dart';
import '../core/validators.dart';
import '../models/app_user.dart';
import 'firebase/cloud_auth_repository.dart';
import 'local/user_dao.dart';

class AuthRepository {
  AuthRepository(this._dao, {CloudAuthRepository? cloud}) : _cloud = cloud;

  final UserDao _dao;
  final CloudAuthRepository? _cloud;

  static const _duplicatePhone = AppException('Энэ утсаар бүртгэл үүссэн байна');
  static const _badCredentials = AppException('Утас эсвэл нууц үг буруу');

  Future<AppUser> register(String name, String phone, String password) async {
    final error = validateName(name) ?? validatePhone(phone) ?? validatePassword(password);
    if (error != null) throw AppException(error);
    final p = normalizePhone(phone);
    if (await _dao.findByPhone(p) != null) throw _duplicatePhone;
    if (await _cloud?.register(name.trim(), p, password) == CloudResult.rejected) {
      throw _duplicatePhone;
    }
    return _saveAndStart(name.trim(), p, password, UserRole.customer);
  }

  Future<AppUser> login(String phone, String password) async {
    final p = normalizePhone(phone);
    final found = await _dao.findByPhone(p);
    if (found == null) {
      final profile = await _cloud?.fetchProfile(p, password);
      if (profile == null) throw _badCredentials;
      return _saveAndStart(profile.name, p, password, profile.role);
    }
    final hash = found.passwordHash;
    if (!await Isolate.run(() => verifyPassword(password, hash))) throw _badCredentials;
    await _cloud?.connect(found.user, password);
    await _dao.saveSession(found.user.id);
    return found.user;
  }

  Future<AppUser?> restore() => _dao.getSession();

  Future<void> logout() async {
    await _dao.clearSession();
    await _cloud?.signOut();
  }

  Future<AppUser> _saveAndStart(String name, String phone, String password, UserRole role) async {
    final hash = await Isolate.run(() => hashPassword(password));
    final user = await _dao.save(name, phone, hash, role);
    await _dao.saveSession(user.id);
    return user;
  }
}
