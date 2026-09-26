import 'dart:math' as math;

import '../pip/pip_look.dart';
import '../xp/ledger.dart';
import '../xp/ledger_kind.dart';

enum AchievementTier { bronze, silver, gold, platinum }

enum AchievementId {
  firstHabit,
  streak7,
  streak30,
  meals50,
  moves25,
  spends100,
  milestones10,
  questComplete,
  rankD,
  rankC,
  rankB,
  rankA,
  rankS,
  firstBoss,
  bossHunter,
  firstPlay,
  firstPurchase,
  fullyGrown;

  static AchievementId? tryParse(String? name) {
    for (final id in values) {
      if (id.name == name) return id;
    }
    return null;
  }
}

/// The number an achievement measures.
enum AchievementMetric {
  habitCompletions,
  bestHabitStreak,
  meals,
  qualifyingMoves,
  transactions,
  milestones,
  questsCompleted,
  level,
  bossesDefeated,
  rewardedPlays,
  purchases;

  int of(AchievementFacts facts) => switch (this) {
    habitCompletions => facts.habitCompletions,
    bestHabitStreak => facts.bestHabitStreak,
    meals => facts.meals,
    qualifyingMoves => facts.qualifyingMoves,
    transactions => facts.transactions,
    milestones => facts.milestones,
    questsCompleted => facts.questsCompleted,
    level => facts.level,
    bossesDefeated => facts.bossesDefeated,
    rewardedPlays => facts.rewardedPlays,
    purchases => facts.purchases,
  };
}

/// One achievement: earned once [metric] reaches [target].
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.tier,
    required this.metric,
    required this.target,
    this.grantsTitle = false,
  });

  final AchievementId id;
  final AchievementTier tier;
  final AchievementMetric metric;
  final int target;

  /// Whether earning it unlocks a profile title.
  final bool grantsTitle;

  bool isEarned(AchievementFacts facts) => metric.of(facts) >= target;

  /// Progress toward [target], 0..[target].
  int progress(AchievementFacts facts) =>
      math.min(target, math.max(0, metric.of(facts)));
}

/// Lifetime counters that achievements are judged on. All are derived from
/// records (never stored counters), so every device agrees.
class AchievementFacts {
  const AchievementFacts({
    this.habitCompletions = 0,
    this.bestHabitStreak = 0,
    this.meals = 0,
    this.qualifyingMoves = 0,
    this.transactions = 0,
    this.milestones = 0,
    this.questsCompleted = 0,
    this.level = 1,
    this.bossesDefeated = 0,
    this.rewardedPlays = 0,
    this.purchases = 0,
  });

  /// Counts events by ledger entry kind; duplicate ids count once. Only
  /// entries that earned XP exist in the ledger, so meals, moves and
  /// transactions here are the XP-earning ones (qualifying sessions, within
  /// the daily limits).
  factory AchievementFacts.fromLedger(
    Iterable<LedgerEntry> entries, {
    required int level,
    required int bestHabitStreak,
    required int bossesDefeated,
    required int rewardedPlays,
    required int purchases,
  }) {
    final seen = <String>{};
    final counts = <LedgerEntryKind, int>{};
    for (final entry in entries) {
      if (entry.amount <= 0 || !seen.add(entry.id)) continue;
      final kind = entry.kind;
      if (kind != null) counts[kind] = (counts[kind] ?? 0) + 1;
    }
    return AchievementFacts(
      habitCompletions: counts[LedgerEntryKind.habitCompletion] ?? 0,
      bestHabitStreak: bestHabitStreak,
      meals: counts[LedgerEntryKind.foodLog] ?? 0,
      qualifyingMoves: counts[LedgerEntryKind.activity] ?? 0,
      transactions: counts[LedgerEntryKind.transaction] ?? 0,
      milestones: counts[LedgerEntryKind.milestone] ?? 0,
      questsCompleted: counts[LedgerEntryKind.questCompletion] ?? 0,
      level: level,
      bossesDefeated: bossesDefeated,
      rewardedPlays: rewardedPlays,
      purchases: purchases,
    );
  }

  final int habitCompletions;

  /// Longest streak of any habit (in that habit's own period unit).
  final int bestHabitStreak;
  final int meals;
  final int qualifyingMoves;
  final int transactions;
  final int milestones;
  final int questsCompleted;

  /// Overall player level.
  final int level;
  final int bossesDefeated;
  final int rewardedPlays;
  final int purchases;
}

/// Every achievement and its threshold, versioned like the XP policy.
class AchievementCatalog {
  const AchievementCatalog({required this.version, required this.defs});

  static const AchievementCatalog v1 = AchievementCatalog(
    version: 1,
    defs: [
      AchievementDef(
        id: AchievementId.firstHabit,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.habitCompletions,
        target: 1,
      ),
      AchievementDef(
        id: AchievementId.streak7,
        tier: AchievementTier.silver,
        metric: AchievementMetric.bestHabitStreak,
        target: 7,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.streak30,
        tier: AchievementTier.gold,
        metric: AchievementMetric.bestHabitStreak,
        target: 30,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.meals50,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.meals,
        target: 50,
      ),
      AchievementDef(
        id: AchievementId.moves25,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.qualifyingMoves,
        target: 25,
      ),
      AchievementDef(
        id: AchievementId.spends100,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.transactions,
        target: 100,
      ),
      AchievementDef(
        id: AchievementId.milestones10,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.milestones,
        target: 10,
      ),
      AchievementDef(
        id: AchievementId.questComplete,
        tier: AchievementTier.silver,
        metric: AchievementMetric.questsCompleted,
        target: 1,
        grantsTitle: true,
      ),
      // Rank targets are PlayerRank.minLevel (checked by tests).
      AchievementDef(
        id: AchievementId.rankD,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.level,
        target: 5,
      ),
      AchievementDef(
        id: AchievementId.rankC,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.level,
        target: 10,
      ),
      AchievementDef(
        id: AchievementId.rankB,
        tier: AchievementTier.silver,
        metric: AchievementMetric.level,
        target: 20,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.rankA,
        tier: AchievementTier.gold,
        metric: AchievementMetric.level,
        target: 30,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.rankS,
        tier: AchievementTier.platinum,
        metric: AchievementMetric.level,
        target: 45,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.firstBoss,
        tier: AchievementTier.silver,
        metric: AchievementMetric.bossesDefeated,
        target: 1,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.bossHunter,
        tier: AchievementTier.gold,
        metric: AchievementMetric.bossesDefeated,
        target: 4,
        grantsTitle: true,
      ),
      AchievementDef(
        id: AchievementId.firstPlay,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.rewardedPlays,
        target: 1,
      ),
      AchievementDef(
        id: AchievementId.firstPurchase,
        tier: AchievementTier.bronze,
        metric: AchievementMetric.purchases,
        target: 1,
      ),
      AchievementDef(
        id: AchievementId.fullyGrown,
        tier: AchievementTier.platinum,
        metric: AchievementMetric.level,
        target: PipLook.fullyGrownLevel,
        grantsTitle: true,
      ),
    ],
  );

  static const AchievementCatalog current = v1;

  final int version;
  final List<AchievementDef> defs;

  /// The achievement named [id] (an [AchievementId] name).
  AchievementDef? byId(String id) {
    for (final def in defs) {
      if (def.id.name == id) return def;
    }
    return null;
  }

  /// Achievements earned with [facts], in catalog order.
  Set<AchievementId> earned(AchievementFacts facts) => {
    for (final def in defs)
      if (def.isEarned(facts)) def.id,
  };
}
