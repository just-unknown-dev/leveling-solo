import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// The game-HUD card: a surface panel with accent corner brackets.
class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.child,
    this.accent,
    this.padding = const EdgeInsets.fromLTRB(18, 18, 18, 16),
  });

  final Widget child;

  /// Bracket colour; defaults to mana.
  final Color? accent;
  final EdgeInsets padding;

  static const double radius = 16;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomPaint(
      foregroundPainter: BracketFramePainter(color: accent ?? t.mana),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: t.line),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Paints four corner brackets that follow a rounded rectangle's corners.
class BracketFramePainter extends CustomPainter {
  const BracketFramePainter({
    required this.color,
    this.radius = StatusPanel.radius,
    this.length = 14,
    this.strokeWidth = 2,
  });

  final Color color;

  /// Corner radius of the frame being decorated.
  final double radius;

  /// How far each bracket reaches along an edge.
  final double length;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    // Keep the stroke inside the bounds, over the frame's own border.
    final r = (Offset.zero & size).deflate(strokeWidth / 2);
    final reach = math.min(length, math.min(r.width, r.height) / 2);
    final arc = math.min(radius, reach);
    final corner = Radius.circular(arc);

    final path = Path()
      // Top left.
      ..moveTo(r.left, r.top + reach)
      ..lineTo(r.left, r.top + arc)
      ..arcToPoint(Offset(r.left + arc, r.top), radius: corner)
      ..lineTo(r.left + reach, r.top)
      // Top right.
      ..moveTo(r.right - reach, r.top)
      ..lineTo(r.right - arc, r.top)
      ..arcToPoint(Offset(r.right, r.top + arc), radius: corner)
      ..lineTo(r.right, r.top + reach)
      // Bottom right.
      ..moveTo(r.right, r.bottom - reach)
      ..lineTo(r.right, r.bottom - arc)
      ..arcToPoint(Offset(r.right - arc, r.bottom), radius: corner)
      ..lineTo(r.right - reach, r.bottom)
      // Bottom left.
      ..moveTo(r.left + reach, r.bottom)
      ..lineTo(r.left + arc, r.bottom)
      ..arcToPoint(Offset(r.left, r.bottom - arc), radius: corner)
      ..lineTo(r.left, r.bottom - reach);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(BracketFramePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.length != length ||
      oldDelegate.strokeWidth != strokeWidth;
}
