import 'package:cargo_app/core/router.dart';
import 'package:cargo_app/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

const customer = AppUser(id: 1, name: 'Бат', phone: '99112233', role: UserRole.customer);
const admin = AppUser(id: 2, name: 'Админ', phone: '99000001', role: UserRole.admin);

void main() {
  String? go(AppUser? user, String path) => redirectFor(isRestoring: false, user: user, path: path);

  test('нэвтрээгүй хүн зөвхөн нэвтрэх, бүртгүүлэх дэлгэцэд орно', () {
    expect(go(null, '/login'), isNull);
    expect(go(null, '/register'), isNull);
    for (final path in ['/home', '/admin', '/admin/shipment/1', '/splash']) {
      expect(go(null, path), '/login');
    }
  });

  test('хэрэглэгч админы замд орж чадахгүй', () {
    expect(go(customer, '/admin'), '/home');
    expect(go(customer, '/admin/shipment/1'), '/home');
    expect(go(customer, '/home/new'), isNull);
    expect(go(customer, '/login'), '/home');
  });

  test('админ хэрэглэгчийн замд орохгүй', () {
    expect(go(admin, '/home/new'), '/admin');
    expect(go(admin, '/login'), '/admin');
    expect(go(admin, '/admin/shipment/1'), isNull);
  });

  test('сэргээж дуустал splash дээр хүлээнэ', () {
    expect(redirectFor(isRestoring: true, user: null, path: '/home'), '/splash');
    expect(redirectFor(isRestoring: true, user: null, path: '/splash'), isNull);
  });
}
