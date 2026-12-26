import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/shipment.dart';
import 'panel.dart';
import 'status_badge.dart';

class ShipmentTile extends StatelessWidget {
  const ShipmentTile({
    super.key,
    required this.shipment,
    required this.onTap,
    this.showOwner = false,
  });

  final Shipment shipment;
  final VoidCallback onTap;
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Panel(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleIcon(statusIcon(shipment.status)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shipment.trackCode, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  shipment.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
                if (showOwner)
                  Text('${shipment.ownerName} · ${shipment.ownerPhone}', style: text.bodySmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    StatusBadge(shipment.status),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        shipment.price == null ? 'Жинлээгүй' : formatPrice(shipment.price!),
                        textAlign: TextAlign.end,
                        style: shipment.price == null ? text.bodySmall : text.titleMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
