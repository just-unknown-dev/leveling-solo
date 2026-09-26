import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../l10n/l10n.dart';
import '../habits/data/habit.dart';
import '../habits/domain/habit_framework.dart';
import '../habits/state/habits_controller.dart';

/// Small first habits offered on the welcome flow, each easy enough to do
/// on day one.
enum HabitTemplate {
  read(HabitCategory.learning, 10, Icons.menu_book_rounded),
  water(HabitCategory.fitness, 1, Icons.water_drop_outlined),
  walk(HabitCategory.fitness, 10, Icons.directions_walk_rounded),
  stretch(HabitCategory.fitness, 5, Icons.accessibility_new_rounded),
  meditate(HabitCategory.mindfulness, 5, Icons.self_improvement_rounded),
  plan(HabitCategory.organization, 5, Icons.checklist_rounded);

  const HabitTemplate(this.category, this.targetMinutes, this.icon);

  final HabitCategory category;

  /// Minutes a day the habit asks for.
  final int targetMinutes;
  final IconData icon;

  /// Every template is daily.
  HabitSchedule get schedule => HabitSchedule.daily;

  /// The habit's name in the current language (it is stored as typed).
  String name(AppLocalizations l10n) => switch (this) {
    HabitTemplate.read => l10n.onboardingHabitRead,
    HabitTemplate.water => l10n.onboardingHabitWater,
    HabitTemplate.walk => l10n.onboardingHabitWalk,
    HabitTemplate.stretch => l10n.onboardingHabitStretch,
    HabitTemplate.meditate => l10n.onboardingHabitMeditate,
    HabitTemplate.plan => l10n.onboardingHabitPlan,
  };

  /// Creates the habit.
  Future<Habit> create(HabitsController habits, AppLocalizations l10n) =>
      habits.addHabit(
        name: name(l10n),
        category: category,
        schedule: schedule,
        targetMinutes: targetMinutes,
      );
}
