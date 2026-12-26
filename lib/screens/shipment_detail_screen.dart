import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shipment_detail_provider.dart';
import '../widgets/action_message.dart';
import '../widgets/admin_actions.dart';
import '../widgets/panel.dart';
import '../widgets/shipment_card.dart';
import '../widgets/status_timeline.dart';
import 'shipment_form_screen.dart';

class ShipmentDetailScreen extends StatelessWidget {
  const ShipmentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<ShipmentDetailProvider>();
    final s = detail.shipment;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Дэлгэрэнгүй'),
        actions: [
          if (detail.canModify) ...[
            IconButton(
              tooltip: 'Засах',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ShipmentFormScreen(shipment: s, onSave: detail.update),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Устгах',
              icon: const Icon(Icons.delete_outline),
              onPressed: detail.isBusy ? null : () => _delete(context, detail),
            ),
          ],
        ],
      ),
      body: s == null
          ? Center(
              child: detail.error == null ? const CircularProgressIndicator() : Text(detail.error!),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                ShipmentCard(s),
                if (detail.isAdmin) ...[
                  const SizedBox(height: 12),
                  Panel(
                    child: InfoRow(
                      icon: Icons.person_outline,
                      label: 'Ачааны эзэн · ${s.ownerPhone}',
                      value: s.ownerName,
                    ),
                  ),
                  if (s.status.next != null) AdminActions(detail: detail, shipment: s),
                ],
                const SizedBox(height: 24),
                Text('Ачааны явц', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Panel(
                  padding: const EdgeInsets.all(20),
                  child: StatusTimeline(current: s.status, history: detail.history),
                ),
              ],
            ),
    );
  }

  Future<void> _delete(BuildContext context, ShipmentDetailProvider detail) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ачааг устгах уу?'),
        content: Text('${detail.shipment!.trackCode} бүртгэлийг буцаах боломжгүй.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Болих')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Устгах')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final navigator = Navigator.of(context);
    if (await runWithMessage(context, detail.delete, success: 'Устгалаа')) navigator.pop();
  }
}
