import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Habit domains, mirroring the reference framework examples.
enum HabitCategory {
  fitness,
  learning,
  mindfulness,
  organization;

  String get title => switch (this) {
    HabitCategory.fitness => 'Fitness',
    HabitCategory.learning => 'Focus & Learning',
    HabitCategory.mindfulness => 'Mindfulness',
    HabitCategory.organization => 'Organization',
  };

  IconData get icon => switch (this) {
    HabitCategory.fitness => Icons.fitness_center_rounded,
    HabitCategory.learning => Icons.menu_book_rounded,
    HabitCategory.mindfulness => Icons.self_improvement_rounded,
    HabitCategory.organization => Icons.checklist_rounded,
  };

  Color get color => switch (this) {
    HabitCategory.fitness => AppColors.success,
    HabitCategory.learning => AppColors.secondary,
    HabitCategory.mindfulness => AppColors.tertiary,
    HabitCategory.organization => AppColors.warning,
  };

  static HabitCategory fromName(String name) => HabitCategory.values.firstWhere(
    (c) => c.name == name,
    orElse: () => HabitCategory.fitness,
  );
}

/// One stage of the Habit Level-Up Framework (levels 1-4).
class HabitLevelInfo {
  const HabitLevelInfo({
    required this.level,
    required this.title,
    required this.goal,
    required this.activity,
    required this.suggestedMinutes,
    required this.levelUpRule,
  });

  final int level;
  final String title;
  final String goal;
  final String activity;
  final int suggestedMinutes;
  final String levelUpRule;
}

/// The fixed 4-level framework used to coach the user through each habit.
abstract final class HabitFramework {
  static const List<HabitLevelInfo> levels = [
    HabitLevelInfo(
      level: 1,
      title: 'Micro-Habits',
      goal: 'Build the identity without relying on willpower. Under 2 minutes.',
      activity:
          'Scale the habit to its absolute minimum — 1 push-up, 1 page, 3 breaths, clear 1 item.',
      suggestedMinutes: 2,
      levelUpRule: 'Done daily for 7-10 days straight, then level up.',
    ),
    HabitLevelInfo(
      level: 2,
      title: 'Anchor & Stack',
      goal: 'Link a 5-10 minute habit to an existing automatic routine.',
      activity:
          'Use habit stacking: "After I [anchor], I will [new habit]." 5-10 minutes.',
      suggestedMinutes: 10,
      levelUpRule: 'When the stack feels automatic — friction if you skip it.',
    ),
    HabitLevelInfo(
      level: 3,
      title: 'Deep Focus Block',
      goal: 'Expand into a meaningful 20-30 minute, distraction-free block.',
      activity:
          'Protect a 20-30 minute timed block with notifications off before the clock starts.',
      suggestedMinutes: 25,
      levelUpRule: 'Sustained 4-5 days a week for a month.',
    ),
    HabitLevelInfo(
      level: 4,
      title: 'The Boss Fight',
      goal: 'Scale to full capacity with tracking and an if-then fallback.',
      activity:
          'Run a full 45-60 minute session. Add an "If-Then" plan so the habit survives chaos.',
      suggestedMinutes: 50,
      levelUpRule: 'Optimize, track your streak, protect the neural pathway.',
    ),
  ];

  static HabitLevelInfo forLevel(int level) => levels[(level.clamp(1, 4)) - 1];

  static const int maxLevel = 4;
}
