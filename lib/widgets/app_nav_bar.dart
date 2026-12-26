import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.isAdmin, required this.onProfile});

  final bool isAdmin;
  final bool onProfile;

  @override
  Widget build(BuildContext context) {
    final home = isAdmin ? '/admin' : '/home';
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _item(context, Icons.inventory_2_outlined, 'Ачаа', home, selected: !onProfile),
              if (!isAdmin)
                IconButton.filled(
                  tooltip: 'Ачаа нэмэх',
                  iconSize: 26,
                  padding: const EdgeInsets.all(14),
                  onPressed: () => context.go('/home/new'),
                  icon: const Icon(Icons.add),
                ),
              _item(context, Icons.person_outline, 'Профайл', '$home/profile', selected: onProfile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    String path, {
    required bool selected,
  }) {
    final color = selected ? AppColors.blue : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: selected ? null : () => context.go(path),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
