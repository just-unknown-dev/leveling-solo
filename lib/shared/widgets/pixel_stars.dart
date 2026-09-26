import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// A few faint pixel stars behind [child], like the night sky over a game
/// HUD. In Day they read as soft motes. Purely decorative.
class PixelStars extends StatelessWidget {
  const PixelStars({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final night = t.isNight;
    return CustomPaint(
      painter: _StarsPainter([
        t.text.withValues(alpha: night ? 0.32 : 0.14),
        t.mana.withValues(alpha: night ? 0.55 : 0.3),
        t.reward.withValues(alpha: night ? 0.6 : 0.32),
        t.areaHabits.withValues(alpha: night ? 0.45 : 0.25),
      ]),
      child: child,
    );
  }
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter(this.colors);

  final List<Color> colors;

  // x, y (fractions of the box), colour index, size in px. Fixed, so the
  // sky doesn't shift between frames or screens.
  static const _stars = <(double, double, int, double)>[
    (0.16, 0.10, 0, 2),
    (0.38, 0.52, 0, 2),
    (0.61, 0.06, 2, 3),
    (0.55, 0.78, 1, 2),
    (0.80, 0.34, 0, 2),
    (0.04, 0.88, 3, 2),
    (0.92, 0.70, 1, 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (final (x, y, c, s) in _stars) {
      paint.color = colors[c];
      canvas.drawRect(
        Rect.fromLTWH(
          (x * size.width).roundToDouble(),
          (y * size.height).roundToDouble(),
          s,
          s,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) {
    if (oldDelegate.colors.length != colors.length) return true;
    for (var i = 0; i < colors.length; i++) {
      if (oldDelegate.colors[i] != colors[i]) return true;
    }
    return false;
  }
}
