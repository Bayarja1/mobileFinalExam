import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/shipment.dart';
import 'brand_background.dart';
import 'status_badge.dart';

class ShipmentCard extends StatelessWidget {
  const ShipmentCard(this.shipment, {super.key});

  final Shipment shipment;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: BrandBackground(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(shipment.status),
            const SizedBox(height: 16),
            Text(
              shipment.trackCode,
              style: const TextStyle(
                fontSize: 22,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(shipment.description, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            Row(
              children: [
                _fact(
                  'Жин',
                  shipment.weightGrams == null ? '—' : formatWeight(shipment.weightGrams!),
                ),
                _fact('Үнэ', shipment.price == null ? '—' : formatPrice(shipment.price!)),
                _fact('Бүртгүүлсэн', formatDate(shipment.createdAt).split(' ').first),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _fact(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ],
    ),
  );
}
