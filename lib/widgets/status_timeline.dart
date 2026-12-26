import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/shipment.dart';
import '../models/shipment_status.dart';

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.current, required this.history});

  final ShipmentStatus current;
  final List<StatusEntry> history;

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final status in ShipmentStatus.values) _step(context, status)]);

  Widget _step(BuildContext context, ShipmentStatus status) {
    final reached = status.index <= current.index;
    final isLast = status == ShipmentStatus.values.last;
    final at = history.where((h) => h.status == status).firstOrNull?.changedAt;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached ? AppColors.blue : AppColors.line,
                ),
                child: reached ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: status.index < current.index ? AppColors.blue : AppColors.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: status == current ? FontWeight.w700 : FontWeight.w500,
                      color: reached ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                  if (at != null) ...[
                    const SizedBox(height: 2),
                    Text(formatDate(at), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
