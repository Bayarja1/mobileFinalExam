import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/password_hasher.dart';

const seedAdminPhone = '99000001';
const seedAdminPassword = 'admin123';

Future<Database> openAppDatabase({DatabaseFactory? factory, String? path}) async {
  final f = factory ?? databaseFactory;
  return f.openDatabase(
    path ?? p.join(await f.getDatabasesPath(), 'cargo.db'),
    options: OpenDatabaseOptions(
      version: 1,
      // SQLite-д гадаад түлхүүрийн шалгалт анхдагчаар унтраалттай.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
    ),
  );
}

Future<void> _create(Database db, int version) async {
  await db.execute('''
    CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      role TEXT NOT NULL CHECK (role IN ('customer', 'admin'))
    )''');
  await db.execute('''
    CREATE TABLE shipments(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      owner_id INTEGER NOT NULL REFERENCES users(id),
      track_code TEXT NOT NULL UNIQUE,
      description TEXT NOT NULL,
      status TEXT NOT NULL,
      weight_grams INTEGER CHECK (weight_grams > 0 AND weight_grams <= 1000000),
      price INTEGER,
      created_at INTEGER NOT NULL,
      synced INTEGER NOT NULL DEFAULT 0
    )''');
  await db.execute('''
    CREATE TABLE status_history(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      shipment_id INTEGER NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
      status TEXT NOT NULL,
      changed_at INTEGER NOT NULL,
      UNIQUE (shipment_id, status)
    )''');
  await db.execute('''
    CREATE TABLE session(
      id INTEGER PRIMARY KEY CHECK (id = 1),
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE
    )''');
  await db.execute('CREATE INDEX idx_shipments_owner ON shipments(owner_id)');

  await db.insert('users', {
    'name': 'Админ',
    'phone': seedAdminPhone,
    'password_hash': hashPassword(seedAdminPassword),
    'role': 'admin',
  });
}
