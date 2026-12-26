import 'package:cargo_app/core/app_exception.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/local/app_database.dart';
import 'package:cargo_app/data/local/shipment_dao.dart';
import 'package:cargo_app/data/local/user_dao.dart';
import 'package:cargo_app/data/shipment_repository.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/shipment.dart';
import 'package:cargo_app/models/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Matcher fails(String text) =>
    throwsA(isA<AppException>().having((e) => e.message, 'message', contains(text)));

void main() {
  late Database db;
  late AuthRepository auth;
  late ShipmentRepository repo;
  late AppUser bat;
  late AppUser bold;
  late AppUser admin;

  setUp(() async {
    sqfliteFfiInit();
    db = await openAppDatabase(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);
    auth = AuthRepository(UserDao(db));
    repo = ShipmentRepository(ShipmentDao(db));
    bat = await auth.register('Бат', '99112233', 'secret1');
    bold = await auth.register('Болд', '88112233', 'secret1');
    admin = await auth.login(seedAdminPhone, seedAdminPassword);
  });
  tearDown(() async {
    repo.dispose();
    await db.close();
  });

  Future<Shipment> add(AppUser user, String code) async {
    await repo.create(user, code, 'Гутал');
    return (await repo.list(user, query: code)).single;
  }

  group('нэвтрэлт', () {
    test('бүртгүүлсэн хүн хэрэглэгч ролетой', () => expect(bat.role, UserRole.customer));

    test('давхар утас, буруу нууц үг', () async {
      await expectLater(auth.register('Өөр', '99112233', 'secret1'), fails('бүртгэл үүссэн'));
      await expectLater(auth.login('99112233', 'wrong-1'), fails('буруу'));
      await expectLater(auth.login('77777777', 'secret1'), fails('буруу'));
    });

    test('дахин нээхэд сэргээнэ, гарсны дараа сэргээхгүй', () async {
      await auth.login('99112233', 'secret1');
      expect((await auth.restore())?.id, bat.id);
      await auth.logout();
      expect(await auth.restore(), isNull);
    });
  });

  group('эрх', () {
    test('хэрэглэгч зөвхөн өөрийн ачааг харна, админ бүгдийг', () async {
      final s = await add(bat, 'BATCODE1');
      await add(bold, 'BOLDCODE1');
      expect((await repo.list(bat)).map((s) => s.trackCode), ['BATCODE1']);
      expect(await repo.list(admin), hasLength(2));
      await expectLater(repo.get(bold, s.id), fails('эрхгүй'));
      await expectLater(repo.update(bold, s.id, 'BATCODE1', 'x'), fails('эрхгүй'));
      await expectLater(repo.delete(bold, s.id), fails('эрхгүй'));
    });

    test('хэрэглэгч жин, төлөв өөрчлөхгүй; админ ачаа нэмэхгүй', () async {
      final s = await add(bat, 'BATCODE1');
      await expectLater(repo.setWeight(bat, s.id, 1000), fails('эрхгүй'));
      await expectLater(repo.advance(bat, s.id, from: ShipmentStatus.registered), fails('эрхгүй'));
      await expectLater(repo.create(admin, 'ADMIN123', 'x'), fails('эрхгүй'));
    });
  });

  group('ачаа', () {
    test('трак код томорч хадгалагдана, давхардахгүй', () async {
      await repo.create(bat, 'abcd1234', 'Гутал');
      expect((await repo.list(bat)).single.trackCode, 'ABCD1234');
      await expectLater(repo.create(bold, 'ABCD1234', 'x'), fails('бүртгэлтэй'));
    });

    test('зөвхөн «Бүртгүүлсэн» төлөвт засаж, устгана', () async {
      final s = await add(bat, 'BATCODE1');
      await repo.update(bat, s.id, 'BATCODE2', 'Цүнх');
      expect((await repo.get(bat, s.id)).description, 'Цүнх');
      await repo.advance(admin, s.id, from: ShipmentStatus.registered);
      await expectLater(repo.update(bat, s.id, 'BATCODE3', 'x'), fails('эрхгүй'));
      await expectLater(repo.delete(bat, s.id), fails('эрхгүй'));
    });

    test('бүтэн урсгал: жингүй тээвэрлэхгүй, түүх 5 мөр', () async {
      final id = (await add(bat, 'BATCODE1')).id;
      await expectLater(repo.setWeight(admin, id, 2000), fails('Агуулахад ирсэн'));
      await repo.advance(admin, id, from: ShipmentStatus.registered);
      await expectLater(
        repo.advance(admin, id, from: ShipmentStatus.arrivedWarehouse),
        throwsA(isA<AppException>()),
      );
      await repo.setWeight(admin, id, 2000);
      expect(outstandingTotal(await repo.list(bat)), 5200);
      for (final from in ShipmentStatus.values.skip(1).take(3)) {
        await repo.advance(admin, id, from: from);
      }
      expect((await repo.get(bat, id)).status, ShipmentStatus.delivered);
      expect((await repo.history(bat, id)).map((h) => h.status), ShipmentStatus.values);
      expect(outstandingTotal(await repo.list(bat)), 0);
    });

    test('товчийг хоёр удаа дарахад нэг л алхам урагшилна', () async {
      final id = (await add(bat, 'BATCODE1')).id;
      await repo.advance(admin, id, from: ShipmentStatus.registered);
      await expectLater(
        repo.advance(admin, id, from: ShipmentStatus.registered),
        fails('аль хэдийн'),
      );
      expect((await repo.get(admin, id)).status, ShipmentStatus.arrivedWarehouse);
    });

    test('түүх бичигдэхгүй бол төлөв ч өөрчлөгдөхгүй (transaction)', () async {
      final id = (await add(bat, 'BATCODE1')).id;
      await db.execute(
        "CREATE TRIGGER fail_history BEFORE INSERT ON status_history "
        "BEGIN SELECT RAISE(ABORT, 'test'); END",
      );
      await expectLater(
        repo.advance(admin, id, from: ShipmentStatus.registered),
        throwsA(isA<DatabaseException>()),
      );
      expect((await repo.get(admin, id)).status, ShipmentStatus.registered);
    });

    test('админ код, утсаар хайж, төлвөөр шүүж, тоолно', () async {
      final s = await add(bat, 'BATCODE1');
      await add(bold, 'BOLDCODE1');
      await repo.advance(admin, s.id, from: ShipmentStatus.registered);
      expect((await repo.list(admin, query: 'batc')).single.id, s.id);
      expect((await repo.list(admin, query: '8811')).single.ownerName, 'Болд');
      expect(await repo.list(admin, query: "' OR 1=1 --"), isEmpty);
      expect((await repo.list(admin, status: ShipmentStatus.arrivedWarehouse)).single.id, s.id);
      final counts = await repo.countByStatus(admin);
      expect(counts[ShipmentStatus.registered], 1);
      expect(counts[ShipmentStatus.delivered], 0);
      expect((await repo.countByStatus(bat))[ShipmentStatus.registered], 0);
    });
  });
}
