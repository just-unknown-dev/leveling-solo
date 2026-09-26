import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/app_typography.dart';

/// A small XP orb flying from a completed quest to the XP bar, with the XP
/// it earned beside it. Lives in an overlay entry driven by [animation].
class XpOrb extends StatelessWidget {
  const XpOrb({
    super.key,
    required this.animation,
    required this.from,
    required this.to,
    required this.label,
  });

  /// How long the flight takes.
  static const Duration duration = Duration(milliseconds: 600);

  static const double _size = 14;

  final Animation<double> animation;

  /// Start and end points in the overlay's coordinates.
  final Offset from;
  final Offset to;

  /// "+10 XP".
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final v = Curves.easeInOutCubic.transform(animation.value);
          // An arc: rises a little above the straight line mid-flight.
          final lift = -40 * (1 - (2 * v - 1) * (2 * v - 1));
          final x = lerpDouble(from.dx, to.dx, v)!;
          final y = lerpDouble(from.dy, to.dy, v)! + lift;
          final fade = animation.value < 0.7
              ? 1.0
              : 1 - (animation.value - 0.7) / 0.3;
          final scale = 1 - 0.35 * v;
          return Stack(
            children: [
              Positioned(
                left: x - _size / 2,
                top: y - _size / 2,
                child: Opacity(
                  opacity: fade.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: scale,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: _size,
                          height: _size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: t.reward,
                            boxShadow: [
                              BoxShadow(
                                color: t.reward.withValues(
                                  alpha: t.isNight ? 0.6 : 0.3,
                                ),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontFamily: AppTypography.display,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: t.reward,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
