import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';

extension PlayerRankUi on PlayerRank {
  String get title => switch (this) {
    PlayerRank.e => L10n.current.rankAwakened,
    PlayerRank.d => L10n.current.rankSeeker,
    PlayerRank.c => L10n.current.rankAdept,
    PlayerRank.b => L10n.current.rankVeteran,
    PlayerRank.a => L10n.current.rankElite,
    PlayerRank.s => L10n.current.rankSovereign,
  };

  Color get color => switch (this) {
    PlayerRank.e => AppColors.textMuted,
    PlayerRank.d => AppColors.success,
    PlayerRank.c => AppColors.habits,
    PlayerRank.b => AppColors.custom,
    PlayerRank.a => AppColors.tertiary,
    PlayerRank.s => AppColors.finances,
  };
}

/// The player's rank letter and title for [level], e.g. "C · Adept".
/// With [showNext], adds the level needed for the next rank.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.level, this.showNext = false});

  final int level;
  final bool showNext;

  @override
  Widget build(BuildContext context) {
    final rank = PlayerRank.forLevel(level);
    final next = rank.next;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: rank.color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: rank.color.withValues(alpha: 0.5)),
          ),
          child: Text(
            context.l10n.rankBadgeLabel(rank.letter, rank.title),
            style: TextStyle(
              color: rank.color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        if (showNext && next != null)
          Text(
            context.l10n.rankNextAt(next.letter, next.minLevel),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
      ],
    );
  }
}
