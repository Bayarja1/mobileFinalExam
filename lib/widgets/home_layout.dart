import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_user.dart';
import 'app_nav_bar.dart';
import 'brand_background.dart';

class HomeLayout extends StatelessWidget {
  const HomeLayout({
    super.key,
    required this.user,
    required this.summaryLabel,
    required this.summaryValue,
    required this.children,
  });

  final AppUser user;
  final String summaryLabel;
  final String summaryValue;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    child: Scaffold(
      bottomNavigationBar: AppNavBar(isAdmin: user.isAdmin, onProfile: false),
      body: BrandBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), child: _header()),
              Expanded(child: BrandSheet(children: children)),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header() {
    const soft = TextStyle(fontSize: 13, color: Colors.white70);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const GlassIcon(Icons.person_outline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Сайн байна уу', style: soft),
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(summaryLabel, style: soft),
        const SizedBox(height: 4),
        Text(
          summaryValue,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ],
    );
  }
}

class BrandSheet extends StatelessWidget {
  const BrandSheet({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).scaffoldBackgroundColor,
    clipBehavior: Clip.antiAlias,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

class GlassIcon extends StatelessWidget {
  const GlassIcon(this.icon, {super.key, this.size = 46});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: 0.12),
      border: Border.all(color: Colors.white24),
    ),
    child: Icon(icon, size: size * 0.5, color: Colors.white),
  );
}
