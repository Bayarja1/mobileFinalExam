import 'package:sqflite/sqflite.dart';

import '../../models/app_user.dart';

class UserDao {
  UserDao(this._db);

  final Database _db;

  Future<({AppUser user, String passwordHash})?> findByPhone(String phone) async {
    final rows = await _db.query(
      'users',
      where: "phone = ? AND password_hash != ''",
      whereArgs: [phone],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (user: AppUser.fromMap(row), passwordHash: row['password_hash'] as String);
  }

  Future<AppUser> save(String name, String phone, String passwordHash, UserRole role) async {
    await _db.rawInsert(
      'INSERT INTO users(name, phone, password_hash, role) VALUES (?, ?, ?, ?) '
      'ON CONFLICT(phone) DO UPDATE SET name = excluded.name, '
      'password_hash = excluded.password_hash, role = excluded.role',
      [name, phone, passwordHash, role.name],
    );
    return (await findByPhone(phone))!.user;
  }

  Future<AppUser?> getSession() async {
    final rows = await _db.rawQuery(
      'SELECT u.* FROM session s JOIN users u ON u.id = s.user_id WHERE s.id = 1',
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.single);
  }

  Future<void> saveSession(int userId) => _db.insert('session', {
    'id': 1,
    'user_id': userId,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> clearSession() => _db.delete('session');
}
