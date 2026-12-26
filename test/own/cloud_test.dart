import 'dart:io';

import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/firebase/shipment_cloud_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/shipment_dao.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/shipment_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/shipment_status.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Нэг «утас»: өөрийн SQLite, өөрийн нэвтрэлт. Firestore нь дундаа.
class Phone {
  Phone(this.db, FakeFirebaseFirestore store, String uid) {
    final cloudAuth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: uid));
    auth = AuthRepository(UserDao(db));
    shipments = ShipmentRepository(
      ShipmentDao(db),
      cloud: ShipmentCloudRepository(cloudAuth, store),
    );
  }

  final Database db;
  late final AuthRepository auth;
  late final ShipmentRepository shipments;
}

void main() {
  test('хэрэглэгчийн ачаа админы утсанд, админы өөрчлөлт буцаад хэрэглэгчид очно', () async {
    sqfliteFfiInit();
    final dir = Directory.systemTemp.createTempSync('cargo_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = FakeFirebaseFirestore();
    Future<Phone> phone(String uid) async => Phone(
      await openAppDatabase(factory: databaseFactoryFfiNoIsolate, path: '${dir.path}/$uid.db'),
      store,
      uid,
    );
    final a = await phone('bat-uid');
    final b = await phone('admin-uid');
    addTearDown(a.db.close);
    addTearDown(b.db.close);

    final bat = await a.auth.register('Бат', '99112233', 'secret1');
    final admin = await b.auth.login(seedAdminPhone, seedAdminPassword);
    await a.shipments.create(bat, 'BATCODE1', 'Гутал');
    expect(await a.shipments.sync(bat), isTrue);

    expect(await b.shipments.sync(admin), isTrue);
    final onAdmin = (await b.shipments.list(admin)).single;
    expect(onAdmin.ownerPhone, '99112233');
    await b.shipments.advance(admin, onAdmin.id, from: ShipmentStatus.registered);
    await b.shipments.setWeight(admin, onAdmin.id, 2000);
    await b.shipments.advance(admin, onAdmin.id, from: ShipmentStatus.arrivedWarehouse);
    expect(await b.shipments.sync(admin), isTrue);

    expect(await a.shipments.sync(bat), isTrue);
    final onBat = (await a.shipments.list(bat)).single;
    expect(onBat.status, ShipmentStatus.inTransit);
    expect(onBat.price, 5200);
    expect(await a.shipments.history(bat, onBat.id), hasLength(3));

    final row = (await b.db.query('users', where: "phone = '99112233'")).single;
    expect(row['password_hash'], '');
    expect(row['role'], UserRole.customer.name);
    await expectLater(b.auth.login('99112233', ''), throwsException);
  });

  test('үүлгүй үед админы хийсэн явц хэрэглэгчийн синкээр алдагдахгүй', () async {
    sqfliteFfiInit();
    final db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final offline = ShipmentRepository(ShipmentDao(db));
    final store = FakeFirebaseFirestore();
    final asBat = Phone(db, store, 'bat-uid');
    final asAdmin = Phone(db, store, 'admin-uid');

    final bat = await asBat.auth.register('Бат', '99112233', 'secret1');
    final admin = await asBat.auth.login(seedAdminPhone, seedAdminPassword);
    await offline.create(bat, 'BATCODE1', 'Гутал');
    final id = (await offline.list(bat)).single.id;
    await offline.advance(admin, id, from: ShipmentStatus.registered);
    await offline.setWeight(admin, id, 2000);

    await asBat.shipments.sync(bat);
    final kept = await offline.get(bat, id);
    expect(kept.status, ShipmentStatus.arrivedWarehouse);
    expect(kept.weightGrams, 2000);

    expect(await asAdmin.shipments.sync(admin), isTrue);
    expect(await asBat.shipments.sync(bat), isTrue);
    final cloud = (await store.collection('shipments').doc('BATCODE1').get()).data()!;
    expect(cloud['status'], 'arrivedWarehouse');
    expect(cloud['price'], 5200);
    expect(await offline.history(bat, id), hasLength(2));
  });

  test('үүлэнд урагшилсан ачааны хуучин засвар үүлний төлвөөр солигдоно', () async {
    sqfliteFfiInit();
    final db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final offline = ShipmentRepository(ShipmentDao(db));
    final store = FakeFirebaseFirestore();
    final phone = Phone(db, store, 'bat-uid');
    final bat = await phone.auth.register('Бат', '99112233', 'secret1');
    await offline.create(bat, 'BATCODE1', 'Гутал');
    expect(await phone.shipments.sync(bat), isTrue);
    final id = (await offline.list(bat)).single.id;
    await store.collection('shipments').doc('BATCODE1').update({
      'status': 'arrivedWarehouse',
      'history.arrivedWarehouse': Timestamp.now(),
    });
    await offline.update(bat, id, 'BATCODE1', 'Өөр тайлбар');

    expect(await phone.shipments.sync(bat), isTrue);
    final merged = await offline.get(bat, id);
    expect(merged.status, ShipmentStatus.arrivedWarehouse);
    expect(merged.description, 'Гутал');
  });
}
