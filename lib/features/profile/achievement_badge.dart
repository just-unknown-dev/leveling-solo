import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_tokens.dart';
import '../../shared/widgets/rank_badge.dart';
import 'achievement_labels.dart';

/// An achievement's badge. Rank achievements show that rank's pixel gem;
/// the others a hexagon in their tier's colours with the achievement's
/// symbol. Locked badges are drawn muted.
///
/// Decorative: the surrounding tile carries the text for screen readers.
class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.def,
    required this.earned,
    this.size = 48,
    this.ring,
  });

  final AchievementDef def;
  final bool earned;

  /// Multiples of 16 keep a rank gem's cells on whole pixels.
  final double size;

  /// The colour behind the badge (the gap around a rank gem's letter tab);
  /// defaults to the surface colour.
  final Color? ring;

  /// Drains a locked gem's colour, like the muted hexagons.
  static const ColorFilter _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final rank = def.id.rank;
    if (rank != null) {
      final gemSize = math.max(16.0, (size / 16).floorToDouble() * 16);
      final gem = RankGem(rank: rank, size: gemSize, ring: ring);
      return ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: earned
                ? gem
                : Opacity(
                    opacity: 0.4,
                    child: ColorFiltered(colorFilter: _greyscale, child: gem),
                  ),
          ),
        ),
      );
    }
    final t = context.tokens;
    final colors = def.tier.colorsIn(t);
    final stroke = earned ? colors.stroke : t.line;
    final fill = earned ? colors.fill : t.raised;
    final glyph = earned ? colors.letter : t.muted;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _HexagonPainter(
            stroke: stroke,
            fill: fill,
            strokeWidth: math.max(1.5, size / 28),
          ),
          child: Center(
            child: Icon(def.id.icon, size: size * 0.42, color: glyph),
          ),
        ),
      ),
    );
  }
}

class _HexagonPainter extends CustomPainter {
  const _HexagonPainter({
    required this.stroke,
    required this.fill,
    required this.strokeWidth,
  });

  final Color stroke;
  final Color fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // A pointy-top hexagon inset by the stroke.
    final path = Path()
      ..moveTo(w * 0.5, h * 0.04)
      ..lineTo(w * 0.91, h * 0.27)
      ..lineTo(w * 0.91, h * 0.73)
      ..lineTo(w * 0.5, h * 0.96)
      ..lineTo(w * 0.09, h * 0.73)
      ..lineTo(w * 0.09, h * 0.27)
      ..close();
    canvas
      ..drawPath(path, Paint()..color = fill)
      ..drawPath(
        path,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_HexagonPainter oldDelegate) =>
      oldDelegate.stroke != stroke ||
      oldDelegate.fill != fill ||
      oldDelegate.strokeWidth != strokeWidth;
}
