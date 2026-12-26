import 'package:cargo_app/core/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('даалгаврын жишээ үнэ (тариф 2500₮)', () {
    expect(calculatePrice(2500, tariff: 2500), 6250);
    expect(calculatePrice(1234, tariff: 2500), 3085);
    expect(calculatePrice(500, tariff: 2500), 3000); // доод үнэ
  });

  test('миний тариф 2600₮, бүхэл төгрөгт дугуйлна', () {
    expect(tariffPerKg, 2600);
    expect(calculatePrice(2500), 6500);
    expect(calculatePrice(1234), 3208); // 3208.4
    expect(calculatePrice(1236), 3214); // 3213.6
  });

  test('жингийн хязгаар: 0 болохгүй, 1000 кг болно', () {
    expect(() => calculatePrice(0), throwsArgumentError);
    expect(() => calculatePrice(1000001), throwsArgumentError);
    expect(calculatePrice(1000000), 2600000);
  });
}
