String formatPrice(int price) =>
    '${price.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}₮';

String formatWeight(int grams) => '${weightInput(grams)} кг';

String weightInput(int grams) =>
    (grams / 1000).toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
}
