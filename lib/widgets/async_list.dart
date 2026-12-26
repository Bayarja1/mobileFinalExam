import 'package:flutter/material.dart';

import 'panel.dart';

class AsyncList<T> extends StatelessWidget {
  const AsyncList({
    super.key,
    required this.items,
    required this.isLoading,
    required this.error,
    required this.emptyMessage,
    required this.onRefresh,
    required this.itemBuilder,
  });

  final List<T> items;
  final bool isLoading;
  final String? error;
  final String emptyMessage;
  final Future<void> Function() onRefresh;
  final Widget Function(T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return _Message(
        icon: Icons.error_outline,
        text: error!,
        action: FilledButton(onPressed: onRefresh, child: const Text('Дахин оролдох')),
      );
    }
    if (items.isEmpty && isLoading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: items.isEmpty
          ? CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Message(icon: Icons.inventory_2_outlined, text: emptyMessage),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => itemBuilder(items[i]),
            ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleIcon(icon, size: 84),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
