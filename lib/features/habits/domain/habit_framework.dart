import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';

/// Habit domains, mirroring the reference framework examples.
enum HabitCategory {
  fitness,
  learning,
  mindfulness,
  organization;

  String get title => switch (this) {
    HabitCategory.fitness => L10n.current.habitsCategoryFitness,
    HabitCategory.learning => L10n.current.habitsCategoryLearning,
    HabitCategory.mindfulness => L10n.current.habitsCategoryMindfulness,
    HabitCategory.organization => L10n.current.habitsCategoryOrganization,
  };

  IconData get icon => switch (this) {
    HabitCategory.fitness => Icons.fitness_center_rounded,
    HabitCategory.learning => Icons.menu_book_rounded,
    HabitCategory.mindfulness => Icons.self_improvement_rounded,
    HabitCategory.organization => Icons.checklist_rounded,
  };

  /// The category's accent colour in the active theme (`context.tokens`).
  Color colorIn(AppTokens t) => switch (this) {
    HabitCategory.fitness => t.positive,
    HabitCategory.learning => t.areaHabits,
    HabitCategory.mindfulness => t.areaQuests,
    HabitCategory.organization => t.reward,
  };

  static HabitCategory fromName(String name) => HabitCategory.values.firstWhere(
    (c) => c.name == name,
    orElse: () => HabitCategory.fitness,
  );
}

/// One stage of the Habit Level-Up Framework (levels 1-4).
///
/// The copy ([title], [goal], [activity]) is looked up in the active
/// language each time it is read.
class HabitLevelInfo {
  const HabitLevelInfo({required this.level, required this.suggestedMinutes});

  final int level;
  final int suggestedMinutes;

  String get title => switch (level) {
    1 => L10n.current.habitsLevel1Title,
    2 => L10n.current.habitsLevel2Title,
    3 => L10n.current.habitsLevel3Title,
    _ => L10n.current.habitsLevel4Title,
  };

  String get goal => switch (level) {
    1 => L10n.current.habitsLevel1Goal,
    2 => L10n.current.habitsLevel2Goal,
    3 => L10n.current.habitsLevel3Goal,
    _ => L10n.current.habitsLevel4Goal,
  };

  String get activity => switch (level) {
    1 => L10n.current.habitsLevel1Activity,
    2 => L10n.current.habitsLevel2Activity,
    3 => L10n.current.habitsLevel3Activity,
    _ => L10n.current.habitsLevel4Activity,
  };
}

/// The fixed 4-level framework used to coach the user through each habit.
abstract final class HabitFramework {
  static const List<HabitLevelInfo> levels = [
    HabitLevelInfo(level: 1, suggestedMinutes: 2),
    HabitLevelInfo(level: 2, suggestedMinutes: 10),
    HabitLevelInfo(level: 3, suggestedMinutes: 25),
    HabitLevelInfo(level: 4, suggestedMinutes: 50),
  ];

  static const int maxLevel = HabitRules.maxLevel;

  static HabitLevelInfo forLevel(int level) =>
      levels[level.clamp(1, maxLevel) - 1];
}
