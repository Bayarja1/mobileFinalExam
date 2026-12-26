enum ShipmentStatus {
  registered('Бүртгүүлсэн'),
  arrivedWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ShipmentStatus(this.label);

  final String label;

  ShipmentStatus? get next => index + 1 < values.length ? values[index + 1] : null;
}
