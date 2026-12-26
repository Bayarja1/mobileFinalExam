import 'package:cargo_app/core/password_hasher.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUp(() async {
    sqfliteFfiInit();
    db = await openAppDatabase(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
  });
  tearDown(() => db.close());

  Future<int> addShipment(String code, {int ownerId = 1}) => db.insert('shipments', {
    'owner_id': ownerId,
    'track_code': code,
    'description': 'Гутал',
    'status': 'registered',
    'created_at': 0,
  });

  test('админ бэлэн байна, нууц үг нь ил текстээр хадгалагдаагүй', () async {
    final admin = (await db.query('users')).single;
    final hash = admin['password_hash'] as String;
    expect(admin['role'], 'admin');
    expect(admin['phone'], seedAdminPhone);
    expect(hash, isNot(contains(seedAdminPassword)));
    expect(verifyPassword(seedAdminPassword, hash), isTrue);
    expect(verifyPassword('wrong-password', hash), isFalse);
  });

  test('ижил нууц үг salt-аас болж өөр hash өгнө', () {
    expect(hashPassword('secret1'), isNot(hashPassword('secret1')));
  });

  test('давхар трак код, байхгүй эзэнтэй ачааг сан өөрөө хориглоно', () async {
    await addShipment('ABCD1234');
    await expectLater(addShipment('ABCD1234'), throwsA(isA<DatabaseException>()));
    await expectLater(addShipment('ZZZZ9999', ownerId: 99), throwsA(isA<DatabaseException>()));
  });

  test('ачаа устгахад түүх нь хамт устана', () async {
    final id = await addShipment('ABCD1234');
    await db.insert('status_history', {'shipment_id': id, 'status': 'registered', 'changed_at': 0});
    await db.delete('shipments', where: 'id = ?', whereArgs: [id]);
    expect(await db.query('status_history'), isEmpty);
  });
}
