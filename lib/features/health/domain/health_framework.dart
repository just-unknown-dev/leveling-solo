import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';

/// When a food entry was eaten.
enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get title => switch (this) {
    MealType.breakfast => L10n.current.healthMealBreakfast,
    MealType.lunch => L10n.current.healthMealLunch,
    MealType.dinner => L10n.current.healthMealDinner,
    MealType.snack => L10n.current.healthMealSnack,
  };

  IconData get icon => switch (this) {
    MealType.breakfast => Icons.free_breakfast_rounded,
    MealType.lunch => Icons.lunch_dining_rounded,
    MealType.dinner => Icons.dinner_dining_rounded,
    MealType.snack => Icons.cookie_rounded,
  };

  /// The meal usually eaten at [time]: breakfast before 11:00, lunch until
  /// 16:00, an afternoon snack until 18:00, dinner until 23:00 and a late
  /// snack after that.
  static MealType forTime(DateTime time) => switch (time.hour) {
    < 11 => MealType.breakfast,
    < 16 => MealType.lunch,
    < 18 => MealType.snack,
    < 23 => MealType.dinner,
    _ => MealType.snack,
  };

  static MealType fromName(String name) => MealType.values.firstWhere(
    (m) => m.name == name,
    orElse: () => MealType.snack,
  );
}

/// How much of a food's listed serving was eaten. Scales its calories and
/// macros when it is logged.
enum FoodPortion {
  half(0.5),
  one(1),
  two(2);

  const FoodPortion(this.factor);

  final double factor;

  String get label => switch (this) {
    FoodPortion.half => L10n.current.healthPortionHalf,
    FoodPortion.one => L10n.current.healthPortionOne,
    FoodPortion.two => L10n.current.healthPortionTwo,
  };

  /// [value] (calories or grams for one serving) scaled to this portion,
  /// rounded to a whole number.
  int apply(int value) => (value * factor).round();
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
    ActivityType.walking => L10n.current.healthActivityTypeWalking,
    ActivityType.running => L10n.current.healthActivityTypeRunning,
    ActivityType.cycling => L10n.current.healthActivityTypeCycling,
    ActivityType.swimming => L10n.current.healthActivityTypeSwimming,
    ActivityType.strength => L10n.current.healthActivityTypeStrength,
    ActivityType.mobility => L10n.current.healthActivityTypeMobility,
    ActivityType.sports => L10n.current.healthActivityTypeSports,
    ActivityType.other => L10n.current.healthActivityTypeOther,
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
    Intensity.light => L10n.current.healthIntensityLight,
    Intensity.moderate => L10n.current.healthIntensityModerate,
    Intensity.vigorous => L10n.current.healthIntensityVigorous,
  };

  /// The intensity's accent in the active theme ([t]).
  Color colorIn(AppTokens t) => switch (this) {
    Intensity.light => t.positive,
    Intensity.moderate => t.reward,
    Intensity.vigorous => t.danger,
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
    required this.weeklyTarget,
    required this.suggestedMinutes,
  });

  final int level;

  /// Target qualifying sessions per week at this level.
  final int weeklyTarget;
  final int suggestedMinutes;

  String get title {
    final l10n = L10n.current;
    return switch (level) {
      1 => l10n.healthActivityLevel1Title,
      2 => l10n.healthActivityLevel2Title,
      3 => l10n.healthActivityLevel3Title,
      _ => l10n.healthActivityLevel4Title,
    };
  }

  String get focus {
    final l10n = L10n.current;
    return switch (level) {
      1 => l10n.healthActivityLevel1Focus,
      2 => l10n.healthActivityLevel2Focus,
      3 => l10n.healthActivityLevel3Focus,
      _ => l10n.healthActivityLevel4Focus,
    };
  }

  String get levelUpRule {
    final l10n = L10n.current;
    return switch (level) {
      1 => l10n.healthActivityLevel1Rule,
      2 => l10n.healthActivityLevel2Rule,
      3 => l10n.healthActivityLevel3Rule,
      _ => l10n.healthActivityLevel4Rule,
    };
  }
}

/// The fixed 4-level physical-activity framework that coaches the user from a
/// sedentary baseline to a sustainable optimization zone.
abstract final class HealthActivityFramework {
  static const List<ActivityLevelInfo> levels = [
    ActivityLevelInfo(level: 1, weeklyTarget: 4, suggestedMinutes: 15),
    ActivityLevelInfo(level: 2, weeklyTarget: 5, suggestedMinutes: 25),
    ActivityLevelInfo(level: 3, weeklyTarget: 5, suggestedMinutes: 30),
    ActivityLevelInfo(level: 4, weeklyTarget: 6, suggestedMinutes: 35),
  ];

  // The numbers live in leveling_core so the server can apply the same rules.
  static const int maxLevel = ActivityRules.maxLevel;
  static const int minQualifyingMinutes = ActivityRules.minQualifyingMinutes;

  static ActivityLevelInfo forLevel(int level) =>
      levels[level.clamp(1, maxLevel) - 1];

  static int daysRequiredForLevel(int level) =>
      ActivityRules.daysRequired(level);

  static bool isQualifyingSession(int durationMinutes) =>
      ActivityRules.isQualifying(durationMinutes);

  static bool canLevelUp(int level, int progressDays) =>
      ActivityRules.canLevelUp(level: level, qualifyingDays: progressDays);
}
