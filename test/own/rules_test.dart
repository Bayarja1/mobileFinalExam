import 'package:cargo_app/core/permissions.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:cargo_app/models/shipment.dart';
import 'package:cargo_app/models/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';

const owner = AppUser(id: 1, name: 'Бат', phone: '99112233', role: UserRole.customer);
const other = AppUser(id: 2, name: 'Болд', phone: '88112233', role: UserRole.customer);
const admin = AppUser(id: 3, name: 'Админ', phone: '99000001', role: UserRole.admin);

Shipment shipment(ShipmentStatus status, {int? weight}) => Shipment(
  id: 1,
  ownerId: owner.id,
  ownerName: owner.name,
  ownerPhone: owner.phone,
  trackCode: 'ABCD1234',
  description: 'Гутал',
  status: status,
  createdAt: DateTime(2026, 12, 24),
  weightGrams: weight,
);

void main() {
  test('төлөв зөвхөн нэг алхмаар, зөв дарааллаар урагшилна', () {
    final path = [ShipmentStatus.registered];
    while (path.last.next != null) {
      path.add(path.last.next!);
    }
    expect(path.map((s) => s.label), [
      'Бүртгүүлсэн', 'Агуулахад ирсэн', 'Тээвэрлэж байна', 'УБ-д ирсэн', 'Олгосон', //
    ]);
  });

  test('жингүй ачааг «Тээвэрлэж байна» болгохгүй, олгосныг урагшлуулахгүй', () {
    expect(shipment(ShipmentStatus.arrivedWarehouse).advanceError, isNotNull);
    expect(shipment(ShipmentStatus.arrivedWarehouse, weight: 500).advanceError, isNull);
    expect(shipment(ShipmentStatus.delivered, weight: 500).advanceError, isNotNull);
  });

  test('эзэн нь зөвхөн «Бүртгүүлсэн» төлөвт засаж, устгана', () {
    for (final status in ShipmentStatus.values) {
      expect(canModify(owner, shipment(status)), status == ShipmentStatus.registered);
      expect(canModify(other, shipment(status)), isFalse);
      expect(canModify(admin, shipment(status)), isFalse);
    }
  });

  test('жинг зөвхөн админ «Агуулахад ирсэн» төлөвт бүртгэнэ', () {
    for (final status in ShipmentStatus.values) {
      expect(canWeigh(admin, shipment(status)), status == ShipmentStatus.arrivedWarehouse);
      expect(canWeigh(owner, shipment(status)), isFalse);
    }
  });

  test('харах, нэмэх, төлөв солих эрх', () {
    final s = shipment(ShipmentStatus.registered);
    expect([owner, other, admin].map((u) => canView(u, s)), [true, false, true]);
    expect([owner, admin].map(canCreate), [true, false]);
    expect([owner, admin].map((u) => canAdvance(u, s)), [false, true]);
  });
}
