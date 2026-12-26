import 'package:flutter/material.dart';

class SyncNotice extends StatelessWidget {
  const SyncNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
    child: Row(
      children: [
        const Icon(Icons.cloud_off, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(message, style: Theme.of(context).textTheme.bodySmall)),
      ],
    ),
  );
}
