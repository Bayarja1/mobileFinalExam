import 'shipment_status.dart';

class Shipment {
  const Shipment({
    required this.id,
    required this.ownerId,
    required this.trackCode,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.ownerName,
    required this.ownerPhone,
    this.weightGrams,
    this.price,
  });

  final int id;
  final int ownerId;
  final String ownerName;
  final String ownerPhone;
  final String trackCode;
  final String description;
  final ShipmentStatus status;
  final DateTime createdAt;
  final int? weightGrams;
  final int? price;

  String? get advanceError {
    final next = status.next;
    if (next == null) return 'Ачаа аль хэдийн олгогдсон';
    if (next == ShipmentStatus.inTransit && weightGrams == null) {
      return 'Эхлээд жинг бүртгэнэ үү';
    }
    return null;
  }

  factory Shipment.fromMap(Map<String, Object?> map) => Shipment(
    id: map['id'] as int,
    ownerId: map['owner_id'] as int,
    ownerName: map['owner_name'] as String,
    ownerPhone: map['owner_phone'] as String,
    trackCode: map['track_code'] as String,
    description: map['description'] as String,
    status: ShipmentStatus.values.byName(map['status'] as String),
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    weightGrams: map['weight_grams'] as int?,
    price: map['price'] as int?,
  );
}

int outstandingTotal(Iterable<Shipment> shipments) => shipments
    .where((s) => s.status != ShipmentStatus.delivered)
    .fold(0, (sum, s) => sum + (s.price ?? 0));

class StatusEntry {
  const StatusEntry({required this.status, required this.changedAt});

  final ShipmentStatus status;
  final DateTime changedAt;

  factory StatusEntry.fromMap(Map<String, Object?> map) => StatusEntry(
    status: ShipmentStatus.values.byName(map['status'] as String),
    changedAt: DateTime.fromMillisecondsSinceEpoch(map['changed_at'] as int),
  );
}
