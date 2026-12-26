import 'package:flutter/material.dart';

import '../core/theme.dart';

class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.navy, AppColors.royal],
      ),
    ),
    child: CustomPaint(painter: const _LightStreaks(), child: child),
  );
}

class _LightStreaks extends CustomPainter {
  const _LightStreaks();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.04);
    for (final (start, width) in const [(0.55, 0.08), (0.72, 0.16), (0.98, 0.05)]) {
      final x = size.width * start;
      final w = size.width * width;
      canvas.drawPath(
        Path()
          ..moveTo(x + size.height * 0.6, 0)
          ..lineTo(x + size.height * 0.6 + w, 0)
          ..lineTo(x + w, size.height)
          ..lineTo(x, size.height)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LightStreaks oldDelegate) => false;
}
