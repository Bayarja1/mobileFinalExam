import 'pricing.dart';

String normalizePhone(String value) => value.replaceAll(RegExp(r'\s'), '');

String normalizeTrackCode(String value) => value.trim().toUpperCase();

String? validateName(String? value) =>
    (value ?? '').trim().length < 2 ? 'Нэр хамгийн багадаа 2 тэмдэгт' : null;

String? validatePhone(String? value) =>
    RegExp(r'^[6-9][0-9]{7}$').hasMatch(normalizePhone(value ?? ''))
    ? null
    : 'Утас 8 оронтой, 6–9-өөр эхэлнэ';

String? validatePassword(String? value) =>
    (value ?? '').length < 6 ? 'Нууц үг хамгийн багадаа 6 тэмдэгт' : null;

String? validateTrackCode(String? value) =>
    RegExp(r'^[A-Z0-9]{8,20}$').hasMatch(normalizeTrackCode(value ?? ''))
    ? null
    : 'Трак код 8–20 латин үсэг, тоо байна';

String? validateDescription(String? value) =>
    (value ?? '').trim().isEmpty ? 'Барааны тайлбар оруулна уу' : null;

/// "1.234" кг → 1234 грамм. Буруу бичсэн эсвэл хязгаараас гарсан бол null.
int? parseWeightGrams(String? value) {
  final text = (value ?? '').trim().replaceAll(',', '.');
  if (!RegExp(r'^[0-9]{1,4}(\.[0-9]{1,3})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  final fraction = parts.length == 2 ? parts[1].padRight(3, '0') : '0';
  final grams = int.parse(parts[0]) * 1000 + int.parse(fraction);
  return grams > 0 && grams <= maxWeightGrams ? grams : null;
}

String? validateWeight(String? value) =>
    parseWeightGrams(value) == null ? 'Жин 0-ээс их, 1000 кг хүртэл (3 орны нарийвчлал)' : null;
