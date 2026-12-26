import 'package:cargo_app/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('утас: 8 оронтой, 6–9-өөр эхэлнэ', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('6011 2233'), isNull);
    for (final bad in [null, '', '9911223', '991122334', '59112233', '9911223a']) {
      expect(validatePhone(bad), isNotNull, reason: '$bad');
    }
  });

  test('трак код: 8–20 латин үсэг, тоо; том үсгээр хадгална', () {
    expect(normalizeTrackCode(' yt12345678 '), 'YT12345678');
    expect(validateTrackCode('abcd1234'), isNull);
    expect(validateTrackCode('A' * 20), isNull);
    for (final bad in ['ABC1234', 'A' * 21, 'ABCD-1234', 'АБВГ1234', 'ABCD 1234']) {
      expect(validateTrackCode(bad), isNotNull, reason: bad);
    }
  });

  test('нууц үг: хамгийн багадаа 6 тэмдэгт', () {
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });

  test('жин: кг текстийг грамм болгоно, хязгаарыг шалгана', () {
    expect(parseWeightGrams('1.234'), 1234);
    expect(parseWeightGrams('2,5'), 2500);
    expect(parseWeightGrams('1000'), 1000000);
    for (final bad in ['', '0', '0.000', '-1', '1000.001', '1.2345', 'abc']) {
      expect(parseWeightGrams(bad), isNull, reason: bad);
    }
  });
}
