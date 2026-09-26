import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart' show LevelProgress;

import '../../app/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// A circular XP progress ring showing the current profile level.
class LevelRing extends StatelessWidget {
  const LevelRing({super.key, required this.progress, this.size = 120});

  final LevelProgress progress;
  final double size;

  @override
  Widget build(BuildContext context) {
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
              strokeWidth: 9,
              backgroundColor: AppColors.surfaceHigh,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.secondary,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.sharedLevelRingLabel,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: size * 0.1,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${progress.level}',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: size * 0.32,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              Text(
                context.l10n.sharedXpProgress(
                  progress.xpIntoLevel,
                  progress.xpForNextLevel,
                ),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: size * 0.09,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
