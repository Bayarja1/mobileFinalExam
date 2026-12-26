import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../models/shipment.dart';
import '../providers/shipments_provider.dart';
import '../widgets/action_message.dart';

class ShipmentFormScreen extends StatefulWidget {
  const ShipmentFormScreen({super.key, this.shipment, this.onSave});

  final Shipment? shipment;
  final Future<void> Function(String trackCode, String description)? onSave;

  @override
  State<ShipmentFormScreen> createState() => _ShipmentFormScreenState();
}

class _ShipmentFormScreenState extends State<ShipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.shipment?.trackCode);
  late final _description = TextEditingController(text: widget.shipment?.description);
  bool _saving = false;

  @override
  void dispose() {
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final save = widget.onSave ?? context.read<ShipmentsProvider>().create;
    final ok = await runWithMessage(
      context,
      () => save(_code.text, _description.text),
      success: 'Хадгаллаа',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.shipment == null ? 'Ачаа нэмэх' : 'Ачаа засах')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _code,
            decoration: const InputDecoration(
              labelText: 'Трак код',
              helperText: '8–20 латин үсэг, тоо',
            ),
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            validator: validateTrackCode,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
            maxLines: 3,
            validator: validateDescription,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _saving ? null : _submit, child: const Text('Хадгалах')),
        ],
      ),
    ),
  );
}
