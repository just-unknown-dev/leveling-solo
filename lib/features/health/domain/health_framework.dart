import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// When a food entry was eaten.
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get title => switch (this) {
    MealType.breakfast => 'Breakfast',
    MealType.lunch => 'Lunch',
    MealType.dinner => 'Dinner',
    MealType.snack => 'Snack',
  };

  IconData get icon => switch (this) {
    MealType.breakfast => Icons.free_breakfast_rounded,
    MealType.lunch => Icons.lunch_dining_rounded,
    MealType.dinner => Icons.dinner_dining_rounded,
    MealType.snack => Icons.cookie_rounded,
  };

  static MealType fromName(String name) => MealType.values.firstWhere(
    (m) => m.name == name,
    orElse: () => MealType.snack,
  );
}

/// The kind of physical activity logged.
enum ActivityType {
  walking,
  running,
  cycling,
  swimming,
  strength,
  mobility,
  sports,
  other;

  String get title => switch (this) {
    ActivityType.walking => 'Walking',
    ActivityType.running => 'Running',
    ActivityType.cycling => 'Cycling',
    ActivityType.swimming => 'Swimming',
    ActivityType.strength => 'Strength',
    ActivityType.mobility => 'Mobility',
    ActivityType.sports => 'Sports',
    ActivityType.other => 'Other',
  };

  IconData get icon => switch (this) {
    ActivityType.walking => Icons.directions_walk_rounded,
    ActivityType.running => Icons.directions_run_rounded,
    ActivityType.cycling => Icons.directions_bike_rounded,
    ActivityType.swimming => Icons.pool_rounded,
    ActivityType.strength => Icons.fitness_center_rounded,
    ActivityType.mobility => Icons.self_improvement_rounded,
    ActivityType.sports => Icons.sports_basketball_rounded,
    ActivityType.other => Icons.bolt_rounded,
  };

  bool get isCardio => switch (this) {
    ActivityType.walking ||
    ActivityType.running ||
    ActivityType.cycling ||
    ActivityType.swimming => true,
    _ => false,
  };

  static ActivityType fromName(String name) => ActivityType.values.firstWhere(
    (a) => a.name == name,
    orElse: () => ActivityType.other,
  );
}

/// How hard a session was.
enum Intensity {
  light,
  moderate,
  vigorous;

  String get title => switch (this) {
    Intensity.light => 'Light',
    Intensity.moderate => 'Moderate',
    Intensity.vigorous => 'Vigorous',
  };

  Color get color => switch (this) {
    Intensity.light => AppColors.secondary,
    Intensity.moderate => AppColors.warning,
    Intensity.vigorous => AppColors.danger,
  };

  static Intensity fromName(String name) => Intensity.values.firstWhere(
    (i) => i.name == name,
    orElse: () => Intensity.moderate,
  );
}

/// One stage of the 4-level physical activity path.
class ActivityLevelInfo {
  const ActivityLevelInfo({
    required this.level,
    required this.title,
    required this.focus,
    required this.weeklyTarget,
    required this.suggestedMinutes,
    required this.levelUpRule,
  });

  final int level;
  final String title;
  final String focus;

  /// Target qualifying sessions per week at this level.
  final int weeklyTarget;
  final int suggestedMinutes;
  final String levelUpRule;
}

/// The fixed 4-level physical-activity framework that coaches the user from a
/// sedentary baseline to a sustainable optimization zone.
abstract final class HealthActivityFramework {
  static const List<ActivityLevelInfo> levels = [
    ActivityLevelInfo(
      level: 1,
      title: 'Foundation & Habit Building',
      focus:
          'Break sedentary patterns: 10-15 min daily walks, activity snacks, movement by design.',
      weeklyTarget: 4,
      suggestedMinutes: 15,
      levelUpRule: 'Move on 7 qualifying days, then level up.',
    ),
    ActivityLevelInfo(
      level: 2,
      title: 'Building Aerobic Base',
      focus:
          'Brisk walking 20-30 min, 4-5 days/week; add low-impact swimming or cycling.',
      weeklyTarget: 5,
      suggestedMinutes: 25,
      levelUpRule: 'Sustain the aerobic base for 14 qualifying days.',
    ),
    ActivityLevelInfo(
      level: 3,
      title: 'Functional Strength',
      focus:
          'Bodyweight circuits 2-3 days/week: squats, incline push-ups, glute bridges, planks.',
      weeklyTarget: 5,
      suggestedMinutes: 30,
      levelUpRule: 'Hold the cardio + strength mix for 20 qualifying days.',
    ),
    ActivityLevelInfo(
      level: 4,
      title: 'Health Optimization Zone',
      focus: '150 min moderate cardio/week + 2 full-body strength sessions.',
      weeklyTarget: 6,
      suggestedMinutes: 35,
      levelUpRule: 'Optimization is ongoing — protect the routine.',
    ),
  ];

  static const int maxLevel = 4;

  static ActivityLevelInfo forLevel(int level) =>
      levels[(level.clamp(1, maxLevel)) - 1];

  /// Qualifying active days needed to advance from [level].
  static int daysRequiredForLevel(int level) => switch (level) {
    1 => 7,
    2 => 14,
    3 => 20,
    _ => 30,
  };

  /// Whether an activity session counts toward level progress.
  static const int minQualifyingMinutes = 10;

  static bool isQualifyingSession(int durationMinutes) =>
      durationMinutes >= minQualifyingMinutes;

  static bool canLevelUp(int level, int progressDays) =>
      level < maxLevel && progressDays >= daysRequiredForLevel(level);
}
