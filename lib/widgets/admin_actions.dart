import 'package:flutter/material.dart';

import '../models/shipment.dart';
import '../providers/shipment_detail_provider.dart';
import 'action_message.dart';
import 'weight_dialog.dart';

class AdminActions extends StatelessWidget {
  const AdminActions({super.key, required this.detail, required this.shipment});

  final ShipmentDetailProvider detail;
  final Shipment shipment;

  @override
  Widget build(BuildContext context) {
    final next = shipment.status.next;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (detail.canWeigh) ...[
            OutlinedButton.icon(
              icon: const Icon(Icons.scale_outlined),
              label: Text(shipment.weightGrams == null ? 'Жин бүртгэх' : 'Жин засах'),
              onPressed: detail.isBusy ? null : () => _weigh(context),
            ),
            const SizedBox(height: 8),
          ],
          if (next != null)
            FilledButton(
              onPressed: detail.canAdvance && !detail.isBusy
                  ? () => runWithMessage(context, detail.advance, success: '${next.label} боллоо')
                  : null,
              child: Text('«${next.label}» болгох'),
            ),
          if (next != null && shipment.advanceError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(shipment.advanceError!, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  Future<void> _weigh(BuildContext context) async {
    final grams = await showDialog<int>(
      context: context,
      builder: (_) => WeightDialog(initialGrams: shipment.weightGrams),
    );
    if (grams == null || !context.mounted) return;
    await runWithMessage(context, () => detail.setWeight(grams), success: 'Жин бүртгэлээ');
  }
}
