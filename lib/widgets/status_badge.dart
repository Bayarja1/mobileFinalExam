import 'package:flutter/material.dart';

import '../models/shipment_status.dart';

IconData statusIcon(ShipmentStatus status) => switch (status) {
  ShipmentStatus.registered => Icons.edit_note,
  ShipmentStatus.arrivedWarehouse => Icons.warehouse_outlined,
  ShipmentStatus.inTransit => Icons.local_shipping_outlined,
  ShipmentStatus.arrivedUb => Icons.location_on_outlined,
  ShipmentStatus.delivered => Icons.check,
};

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final ShipmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      ShipmentStatus.registered => (const Color(0xFFECEFF4), const Color(0xFF4A5264)),
      ShipmentStatus.arrivedWarehouse => (const Color(0xFFFDF0D8), const Color(0xFF7D4E00)),
      ShipmentStatus.inTransit => (const Color(0xFFE6EFFB), const Color(0xFF1B4FAE)),
      ShipmentStatus.arrivedUb => (const Color(0xFFDDF3F1), const Color(0xFF0B625C)),
      ShipmentStatus.delivered => (const Color(0xFFDFF4E5), const Color(0xFF1B6635)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: foreground),
      ),
    );
  }
}
