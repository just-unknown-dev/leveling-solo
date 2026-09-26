import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart' show LevelProgress;

import '../../app/theme/app_tokens.dart';
import '../../l10n/l10n.dart';

/// A circular XP progress ring showing the current profile level.
class LevelRing extends StatelessWidget {
  const LevelRing({super.key, required this.progress, this.size = 120});

  final LevelProgress progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final styles = context.textStyles;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.fraction,
              strokeWidth: size / 16,
              backgroundColor: t.raised,
              valueColor: AlwaysStoppedAnimation<Color>(t.mana),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.sharedLevelRingLabel,
                style: styles.hud.copyWith(fontSize: size * 0.09),
              ),
              Text(
                '${progress.level}',
                style: styles.statLarge.copyWith(fontSize: size * 0.3),
              ),
              Text(
                context.l10n.sharedXpProgress(
                  progress.xpIntoLevel,
                  progress.xpForNextLevel,
                ),
                style: styles.stat.copyWith(
                  fontSize: size * 0.085,
                  color: t.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
