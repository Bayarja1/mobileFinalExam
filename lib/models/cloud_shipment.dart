import 'shipment.dart';
import 'shipment_status.dart';

class CloudShipment {
  const CloudShipment({
    required this.trackCode,
    required this.ownerName,
    required this.ownerPhone,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.history,
    this.weightGrams,
    this.price,
  });

  final String trackCode;
  final String ownerName;
  final String ownerPhone;
  final String description;
  final ShipmentStatus status;
  final int? weightGrams;
  final int? price;
  final DateTime createdAt;
  final List<StatusEntry> history;
}
