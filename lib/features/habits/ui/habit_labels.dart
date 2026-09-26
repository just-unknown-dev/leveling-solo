import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../l10n/l10n.dart';

/// ISO weekdays (1 = Monday) in display order.
const List<int> isoWeekdays = [
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
  DateTime.saturday,
  DateTime.sunday,
];

/// Short weekday name ("Mon") for an ISO weekday, in the current locale.
String weekdayShortName(int weekday) =>
    // 1 January 2024 was a Monday, so day N of that week is ISO weekday N.
    DateFormat.E().format(DateTime(2024, 1, weekday));

String scheduleLabel(HabitSchedule schedule) => switch (schedule) {
  DailySchedule() => L10n.current.habitsScheduleEveryDay,
  TimesPerWeekSchedule(:final times) => L10n.current.habitsTimesPerWeek(times),
  WeekdaysSchedule(:final days) => days.map(weekdayShortName).join(' · '),
};

/// "5 days", "1 week", ...
String periodCount(int count, PeriodUnit unit) => unit == PeriodUnit.week
    ? L10n.current.commonWeeks(count)
    : L10n.current.commonDays(count);

/// How the next level is earned, in plain words.
String levelUpRequirement(HabitSchedule schedule, int periodsRequired) =>
    switch (schedule) {
      TimesPerWeekSchedule(:final times) =>
        L10n.current.habitsLevelUpRequirementWeekly(times, periodsRequired),
      WeekdaysSchedule() => L10n.current.habitsLevelUpRequirementWeekdays(
        periodsRequired,
      ),
      DailySchedule() => L10n.current.habitsLevelUpRequirementDaily(
        periodsRequired,
      ),
    };

/// The current streak in the habit's unit: "12-day streak", "3-week streak".
String streakLabel(HabitStats stats) => stats.unit == PeriodUnit.week
    ? L10n.current.habitsStreakWeeks(stats.currentStreak)
    : L10n.current.habitsStreakDays(stats.currentStreak);

/// Progress towards the next level: "5/7 days", "2/4 weeks".
String levelProgressLabel(HabitStats stats) => stats.unit == PeriodUnit.week
    ? L10n.current.habitsLevelProgressWeeks(
        stats.levelProgress,
        stats.periodsRequired,
      )
    : L10n.current.habitsLevelProgressDays(
        stats.levelProgress,
        stats.periodsRequired,
      );
