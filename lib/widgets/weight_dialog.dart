import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/pricing.dart';
import '../core/validators.dart';

class WeightDialog extends StatefulWidget {
  const WeightDialog({super.key, this.initialGrams});

  final int? initialGrams;

  @override
  State<WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<WeightDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _weight = TextEditingController(
    text: widget.initialGrams == null ? '' : weightInput(widget.initialGrams!),
  );

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, parseWeightGrams(_weight.text));
  }

  @override
  Widget build(BuildContext context) {
    final grams = parseWeightGrams(_weight.text);
    return AlertDialog(
      title: const Text('Жин бүртгэх'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _weight,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Жин',
                suffixText: 'кг',
                errorMaxLines: 2,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              onFieldSubmitted: (_) => _submit(),
              validator: validateWeight,
            ),
            const SizedBox(height: 16),
            Text('Үнэ: ${grams == null ? '—' : formatPrice(calculatePrice(grams))}'),
            Text(
              '1 кг = ${formatPrice(tariffPerKg)}, доод үнэ ${formatPrice(minPrice)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болих')),
        FilledButton(onPressed: _submit, child: const Text('Хадгалах')),
      ],
    );
  }
}
