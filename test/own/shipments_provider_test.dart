import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/firebase/shipment_cloud_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/shipment_dao.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/shipment_repository.dart';
import 'package:cargo_app/models/shipment_status.dart';
import 'package:cargo_app/providers/shipments_provider.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('шүүлт төлбөрийн нийлбэрийг өөрчлөхгүй, гарахад өгөгдөл цэвэрлэгдэнэ', () async {
    sqfliteFfiInit();
    final db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    final auth = AuthRepository(UserDao(db));
    final repo = ShipmentRepository(ShipmentDao(db));
    final provider = ShipmentsProvider(repo);
    addTearDown(() async {
      provider.dispose();
      repo.dispose();
      await db.close();
    });

    final bat = await auth.register('Бат', '99112233', 'secret1');
    final admin = await auth.login(seedAdminPhone, seedAdminPassword);
    await repo.create(bat, 'BATCODE1', 'Гутал');
    final id = (await repo.list(bat)).single.id;
    await repo.advance(admin, id, from: ShipmentStatus.registered);
    await repo.setWeight(admin, id, 2000);

    provider.bind(bat);
    provider.setFilter(ShipmentStatus.delivered);
    await pumpEventQueue(times: 200);
    expect(provider.items, isEmpty);
    expect(provider.outstanding, 5200);
    expect(provider.totalCount, 1);

    provider.bind(null);
    expect(provider.outstanding, 0);
    expect(provider.totalCount, 0);
  });

  test('үүлэнд нэвтэрч чадаагүй бол дахин нэвтрэхийг хэлнэ', () async {
    sqfliteFfiInit();
    final db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    final bat = await AuthRepository(UserDao(db)).register('Бат', '99112233', 'secret1');
    final cloudAuth = MockFirebaseAuth();
    final repo = ShipmentRepository(
      ShipmentDao(db),
      cloud: ShipmentCloudRepository(cloudAuth, FakeFirebaseFirestore()),
    );
    final provider = ShipmentsProvider(repo);
    addTearDown(() async {
      provider.dispose();
      repo.dispose();
      await db.close();
    });

    provider.bind(bat);
    await provider.refresh();
    expect(provider.syncNotice, contains('дахин нэвтэрнэ үү'));

    await cloudAuth.signInWithEmailAndPassword(email: 'a@b.mn', password: 'secret1');
    await provider.refresh();
    expect(provider.syncNotice, isNull);
    await pumpEventQueue(times: 200);
  });
}
