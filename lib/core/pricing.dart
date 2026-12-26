/// Оюутны код 23b1num0621 - сүүлийн цифр 1.
const studentCodeLastDigit = 1;

const tariffPerKg = 2500 + 100 * studentCodeLastDigit;

const minPrice = 3000;
const maxWeightGrams = 1000 * 1000; // 1000 кг

int calculatePrice(int weightGrams, {int tariff = tariffPerKg}) {
  if (weightGrams <= 0 || weightGrams > maxWeightGrams) {
    throw ArgumentError.value(weightGrams, 'weightGrams', '0-ээс их, 1000 кг хүртэл');
  }
  final price = (weightGrams * tariff + 500) ~/ 1000;
  return price < minPrice ? minPrice : price;
}
