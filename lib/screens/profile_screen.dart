import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../core/pricing.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_nav_bar.dart';
import '../widgets/panel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл'), automaticallyImplyLeading: false),
      bottomNavigationBar: AppNavBar(isAdmin: user.isAdmin, onProfile: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: CircleIcon(Icons.person_outline, size: 84)),
          const SizedBox(height: 12),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(user.isAdmin ? 'Админ' : 'Хэрэглэгч', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Panel(
            child: Column(
              children: [
                InfoRow(icon: Icons.phone_outlined, label: 'Утас', value: user.phone),
                const Divider(height: 28),
                InfoRow(
                  icon: Icons.scale_outlined,
                  label: '1 кг-ийн тариф',
                  value: formatPrice(tariffPerKg),
                ),
                const Divider(height: 28),
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: 'Доод үнэ',
                  value: formatPrice(minPrice),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: auth.isLoading ? null : auth.logout,
            icon: const Icon(Icons.logout),
            label: const Text('Гарах'),
          ),
        ],
      ),
    );
  }
}
