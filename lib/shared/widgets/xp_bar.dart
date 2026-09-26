import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// A thin progress bar: raised track, mana fill and, in Night, a soft glow.
///
/// With [segments] the track is split into that many blocks, like a game
/// HUD (the XP bar on Today and Profile uses 10).
class XpBar extends StatelessWidget {
  const XpBar({
    super.key,
    required this.fraction,
    this.height = 6,
    this.color,
    this.semanticsLabel,
    this.segments,
  });

  /// Progress from 0 to 1 (clamped).
  final double fraction;
  final double height;

  /// Fill colour; defaults to mana.
  final Color? color;

  /// What the bar measures, for screen readers.
  final String? semanticsLabel;

  /// Splits the bar into this many blocks; null draws one continuous bar.
  final int? segments;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fill = color ?? t.mana;
    final glow = t.glow == null
        ? null
        : (color == null ? t.glow! : fill.withValues(alpha: t.glow!.a));
    final value = fraction.isNaN ? 0.0 : fraction.clamp(0.0, 1.0);
    final animate = !MediaQuery.disableAnimationsOf(context);
    final count = segments;

    return Semantics(
      label: semanticsLabel,
      value: '${(value * 100).round()}%',
      // Full width: FractionallySizedBox would otherwise shrink the track
      // to the fill in a loosely constrained parent (a start-aligned Column).
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value),
          duration: animate ? const Duration(milliseconds: 450) : Duration.zero,
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => count == null || count < 2
              ? _Track(
                  fraction: v,
                  fill: fill,
                  track: t.raised,
                  glow: glow,
                  radius: height / 2,
                )
              : Row(
                  children: [
                    for (var i = 0; i < count; i++) ...[
                      if (i > 0) SizedBox(width: height >= 6 ? 3 : 2),
                      Expanded(
                        child: _Track(
                          fraction: (v * count - i).clamp(0.0, 1.0),
                          fill: fill,
                          track: t.raised,
                          glow: glow,
                          radius: 2,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({
    required this.fraction,
    required this.fill,
    required this.track,
    required this.glow,
    required this.radius,
  });

  final double fraction;
  final Color fill;
  final Color track;
  final Color? glow;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(color: track, borderRadius: shape),
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: fraction,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: shape,
            boxShadow: glow == null || fraction == 0
                ? null
                : [BoxShadow(color: glow!, blurRadius: 10)],
          ),
        ),
      ),
    );
  }
}
