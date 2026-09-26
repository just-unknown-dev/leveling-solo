import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/rank_badge.dart';

/// Translated names, goals and titles of achievements.
extension AchievementIdLabels on AchievementId {
  /// The achievement's name, e.g. "Steady".
  String get label {
    final l10n = L10n.current;
    return switch (this) {
      AchievementId.firstHabit => l10n.achFirstHabitName,
      AchievementId.streak7 => l10n.achStreak7Name,
      AchievementId.streak30 => l10n.achStreak30Name,
      AchievementId.meals50 => l10n.achMeals50Name,
      AchievementId.moves25 => l10n.achMoves25Name,
      AchievementId.spends100 => l10n.achSpends100Name,
      AchievementId.milestones10 => l10n.achMilestones10Name,
      AchievementId.questComplete => l10n.achQuestCompleteName,
      AchievementId.rankD => l10n.achRankName(PlayerRank.d.letter),
      AchievementId.rankC => l10n.achRankName(PlayerRank.c.letter),
      AchievementId.rankB => l10n.achRankName(PlayerRank.b.letter),
      AchievementId.rankA => l10n.achRankName(PlayerRank.a.letter),
      AchievementId.rankS => l10n.achRankName(PlayerRank.s.letter),
      AchievementId.firstBoss => l10n.achFirstBossName,
      AchievementId.bossHunter => l10n.achBossHunterName,
      AchievementId.firstPlay => l10n.achFirstPlayName,
      AchievementId.firstPurchase => l10n.achFirstPurchaseName,
      AchievementId.fullyGrown => l10n.achFullyGrownName,
    };
  }

  /// The profile title this achievement grants (when its definition
  /// grants one), e.g. "The Steady".
  String get titleLabel {
    final l10n = L10n.current;
    return switch (this) {
      AchievementId.streak7 => l10n.achTitleSteady,
      AchievementId.streak30 => l10n.achTitleUnbroken,
      AchievementId.questComplete => l10n.achTitlePathfinder,
      AchievementId.rankB => PlayerRank.b.title,
      AchievementId.rankA => PlayerRank.a.title,
      AchievementId.rankS => PlayerRank.s.title,
      AchievementId.firstBoss => l10n.achTitleBossbreaker,
      AchievementId.bossHunter => l10n.achTitleBossHunter,
      AchievementId.fullyGrown => l10n.achTitleGroveKeeper,
      _ => label,
    };
  }

  /// The badge's symbol.
  IconData get icon => switch (this) {
    AchievementId.firstHabit => Icons.check_rounded,
    AchievementId.streak7 => Icons.local_fire_department_rounded,
    AchievementId.streak30 => Icons.whatshot_rounded,
    AchievementId.meals50 => Icons.restaurant_rounded,
    AchievementId.moves25 => Icons.directions_run_rounded,
    AchievementId.spends100 => Icons.receipt_long_rounded,
    AchievementId.milestones10 => Icons.flag_rounded,
    AchievementId.questComplete => Icons.emoji_events_rounded,
    AchievementId.rankD ||
    AchievementId.rankC ||
    AchievementId.rankB ||
    AchievementId.rankA ||
    AchievementId.rankS => Icons.diamond_rounded,
    AchievementId.firstBoss => Icons.shield_rounded,
    AchievementId.bossHunter => Icons.military_tech_rounded,
    AchievementId.firstPlay => Icons.sports_esports_rounded,
    AchievementId.firstPurchase => Icons.storefront_rounded,
    AchievementId.fullyGrown => Icons.eco_rounded,
  };

  /// The rank a rank achievement stands for (its badge shows the letter).
  PlayerRank? get rank => switch (this) {
    AchievementId.rankD => PlayerRank.d,
    AchievementId.rankC => PlayerRank.c,
    AchievementId.rankB => PlayerRank.b,
    AchievementId.rankA => PlayerRank.a,
    AchievementId.rankS => PlayerRank.s,
    _ => null,
  };
}

/// Translated goal and title of an achievement definition.
extension AchievementDefLabels on AchievementDef {
  String get label => id.label;

  /// What earns it, with its target, e.g. "Log 50 meals."
  String get description {
    final l10n = L10n.current;
    if (id == AchievementId.fullyGrown) return l10n.achFullyGrownDesc(target);
    return switch (metric) {
      AchievementMetric.habitCompletions => l10n.achHabitsDesc(target),
      AchievementMetric.bestHabitStreak => l10n.achStreakDesc(target),
      AchievementMetric.meals => l10n.achMealsDesc(target),
      AchievementMetric.qualifyingMoves => l10n.achMovesDesc(target),
      AchievementMetric.transactions => l10n.achTransactionsDesc(target),
      AchievementMetric.milestones => l10n.achMilestonesDesc(target),
      AchievementMetric.questsCompleted => l10n.achQuestsDesc(target),
      AchievementMetric.level => l10n.achLevelDesc(target),
      AchievementMetric.bossesDefeated => l10n.achBossesDesc(target),
      AchievementMetric.rewardedPlays => l10n.achPlaysDesc(target),
      AchievementMetric.purchases => l10n.achPurchasesDesc(target),
    };
  }

  /// The title it grants, or null.
  String? get titleLabel => grantsTitle ? id.titleLabel : null;
}

/// Tier names and badge colours.
extension AchievementTierUi on AchievementTier {
  String get label {
    final l10n = L10n.current;
    return switch (this) {
      AchievementTier.bronze => l10n.achTierBronze,
      AchievementTier.silver => l10n.achTierSilver,
      AchievementTier.gold => l10n.achTierGold,
      AchievementTier.platinum => l10n.achTierPlatinum,
    };
  }

  /// Badge colours for this tier, borrowed from the rank gems so they stay
  /// readable in Night and Day: copper, silver, gold and lavender.
  GemColors colorsIn(AppTokens tokens) => switch (this) {
    AchievementTier.bronze => tokens.gem(PlayerRank.a),
    AchievementTier.silver => tokens.gem(PlayerRank.e),
    AchievementTier.gold => tokens.gem(PlayerRank.s),
    AchievementTier.platinum => tokens.gem(PlayerRank.b),
  };
}
