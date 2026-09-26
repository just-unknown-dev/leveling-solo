import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../habit_labels.dart';

/// A habit's progress towards its next level as HUD segments: one per
/// period the level needs, [HabitStats.levelProgress] of them filled with
/// [color] (the habit's category colour; mana by default).
///
/// At the max level it is a single full segment in the reward colour.
class LevelSegments extends StatelessWidget {
  const LevelSegments({
    super.key,
    required this.stats,
    this.height = 5,
    this.color,
  });

  final HabitStats stats;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final maxed = stats.isMaxLevel;
    final total = maxed ? 1 : math.max(1, stats.periodsRequired);
    final filled = maxed ? 1 : stats.levelProgress.clamp(0, total);
    final gap = total > 10 ? 2.0 : 3.0;
    final fill = maxed ? t.reward : (color ?? t.mana);
    final radius = BorderRadius.circular(2);

    return Semantics(
      label: l10n.habitsLevelProgressTitle,
      value: maxed ? l10n.habitsMaxLevelNote : levelProgressLabel(stats),
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i < filled ? fill : t.line,
                    borderRadius: radius,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
