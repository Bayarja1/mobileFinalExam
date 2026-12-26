import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/shipment_status.dart';
import '../providers/shipments_provider.dart';
import 'panel.dart';
import 'status_badge.dart';

class StatusFilter extends StatelessWidget {
  const StatusFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final shipments = context.watch<ShipmentsProvider>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item(shipments, null, Icons.apps, 'Бүгд', shipments.totalCount),
          for (final s in ShipmentStatus.values)
            _item(shipments, s, statusIcon(s), s.label, shipments.counts[s] ?? 0),
        ],
      ),
    );
  }

  Widget _item(
    ShipmentsProvider shipments,
    ShipmentStatus? status,
    IconData icon,
    String label,
    int count,
  ) {
    final selected = shipments.filter == status;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => shipments.setFilter(status),
        child: SizedBox(
          width: 82,
          child: Column(
            children: [
              CircleIcon(icon, size: 52, selected: selected),
              const SizedBox(height: 6),
              Text('$count', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppColors.blue : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
