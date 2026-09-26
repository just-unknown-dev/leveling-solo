import 'dart:math' as math;

/// Life area an XP entry counts toward.
enum XpCategory {
  habits,
  health,
  finances,
  custom;

  static XpCategory? tryParse(String? name) {
    for (final category in values) {
      if (category.name == name) return category;
    }
    return null;
  }
}

/// Every XP amount and anti-farming limit, versioned so ledger entries can
/// record which rules produced them.
class XpPolicy {
  const XpPolicy({
    required this.version,
    required this.habitCompletionPerLevel,
    required this.levelUpPerLevel,
    required this.foodLog,
    required this.foodLogsPerDay,
    required this.activityPerLevel,
    required this.activitiesPerDay,
    required this.transactionLog,
    required this.transactionsPerDay,
    required this.milestone,
    required this.questCompletion,
    required this.habitBackfillDays,
    required this.dailyCategoryCaps,
  });

  static const XpPolicy v1 = XpPolicy(
    version: 1,
    habitCompletionPerLevel: 10,
    levelUpPerLevel: 50,
    foodLog: 5,
    foodLogsPerDay: 6,
    activityPerLevel: 10,
    activitiesPerDay: 3,
    transactionLog: 5,
    transactionsPerDay: 10,
    milestone: 10,
    questCompletion: 250,
    habitBackfillDays: 2,
    dailyCategoryCaps: {
      XpCategory.habits: 300,
      XpCategory.health: 200,
      XpCategory.finances: 100,
      XpCategory.custom: 300,
    },
  );

  static const XpPolicy current = v1;

  final int version;

  /// Habit completion: this × the habit's level at completion.
  final int habitCompletionPerLevel;

  /// Any level-up (habit, quest, activity, finance): this × the new level.
  final int levelUpPerLevel;

  final int foodLog;

  /// Food entries per day that earn XP; later ones earn nothing.
  final int foodLogsPerDay;

  /// Qualifying activity session: this × the activity level at logging time.
  final int activityPerLevel;
  final int activitiesPerDay;

  final int transactionLog;
  final int transactionsPerDay;

  /// Per milestone, paid once for its lifetime.
  final int milestone;

  /// Finishing a quest at its max level.
  final int questCompletion;

  /// How many days after the fact a habit completion can still earn XP.
  final int habitBackfillDays;

  /// Daily ceiling per category for everyday activity. Level-ups and quest
  /// completions are gated by their own rules and are not capped.
  final Map<XpCategory, int> dailyCategoryCaps;

  /// Largest amount a single ledger entry can carry (used by validators).
  int maxEntryAmount({int maxLevel = 5}) => math.max(
    levelUpPerLevel * maxLevel,
    math.max(questCompletion, habitCompletionPerLevel * maxLevel),
  );
}
