import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/app_user.dart';

enum CloudResult { ok, rejected, unavailable }

class CloudAuthRepository {
  CloudAuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 25);

  /// Firebase Auth и-мэйл шаарддаг тул утсыг и-мэйл хэлбэрт оруулна.
  static String emailFor(String phone) => '$phone@cargo-app.example';

  DocumentReference<Map<String, dynamic>> _user(String uid) => _db.collection('users').doc(uid);

  Future<CloudResult> register(String name, String phone, String password) async {
    try {
      final cred = await _auth
          .createUserWithEmailAndPassword(email: emailFor(phone), password: password)
          .timeout(_timeout);
      await _saveProfile(cred.user!.uid, name, phone);
      return CloudResult.ok;
    } on FirebaseAuthException catch (e) {
      return e.code == 'email-already-in-use' ? CloudResult.rejected : CloudResult.unavailable;
    } on Exception {
      return CloudResult.unavailable;
    }
  }

  Future<void> connect(AppUser user, String password) async {
    try {
      final cred = await _signIn(user.phone, password);
      final profile = await _user(cred.user!.uid).get().timeout(_timeout);
      if (!profile.exists && !user.isAdmin) {
        await _saveProfile(cred.user!.uid, user.name, user.phone);
      }
    } on FirebaseAuthException catch (e) {
      const missing = {'user-not-found', 'invalid-credential'};
      if (missing.contains(e.code) && !user.isAdmin) {
        await register(user.name, user.phone, password);
      }
    } on Exception {
      return;
    }
  }

  Future<({String name, UserRole role})?> fetchProfile(String phone, String password) async {
    try {
      final cred = await _signIn(phone, password);
      final data = (await _user(cred.user!.uid).get().timeout(_timeout)).data();
      if (data == null) return null;
      return (name: data['name'] as String, role: UserRole.values.byName(data['role'] as String));
    } on Exception {
      return null;
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<UserCredential> _signIn(String phone, String password) => _auth
      .signInWithEmailAndPassword(email: emailFor(phone), password: password)
      .timeout(_timeout);

  Future<void> _saveProfile(String uid, String name, String phone) =>
      _user(uid).set({'name': name, 'phone': phone, 'role': 'customer'}).timeout(_timeout);
}
