import '../time/local_date.dart';
import 'habit_schedule.dart';

/// Streak and level-progress snapshot for one habit, derived entirely from its
/// completion dates (no stored counters, so two devices can never disagree).
class HabitStats {
  const HabitStats({
    required this.level,
    required this.unit,
    required this.currentStreak,
    required this.longestStreak,
    required this.levelProgress,
    required this.periodsRequired,
    required this.missedInARow,
    required this.doneToday,
    required this.isScheduledToday,
    required this.currentPeriodDone,
    required this.completionsThisWeek,
  });

  final int level;

  /// Unit of [currentStreak], [levelProgress] and [periodsRequired].
  final PeriodUnit unit;

  /// Consecutive satisfied periods. The current period only breaks the streak
  /// once it has ended unsatisfied.
  final int currentStreak;
  final int longestStreak;

  /// Qualifying periods since the current level started. One missed period is
  /// forgiven; two in a row reset progress ("never miss twice").
  final int levelProgress;

  /// Periods needed to advance; 0 at the max level.
  final int periodsRequired;

  /// Consecutive missed periods ending with the most recent finished period.
  final int missedInARow;

  final bool doneToday;
  final bool isScheduledToday;

  /// Whether the period containing today is already satisfied.
  final bool currentPeriodDone;
  final int completionsThisWeek;

  bool get isMaxLevel => level >= HabitRules.maxLevel;

  bool get canLevelUp => !isMaxLevel && levelProgress >= periodsRequired;

  bool get canDropLevel => level > 1;

  /// One miss: remind the user not to miss twice.
  bool get shouldNudge => missedInARow == 1;

  /// Two or more misses: suggest dropping a level instead of quitting.
  bool get shouldSuggestDropLevel => missedInARow >= 2 && canDropLevel;
}

/// Level thresholds and the streak / progress calculation for habits.
abstract final class HabitRules {
  static const int maxLevel = 4;

  /// Consecutive qualifying weeks needed per level for weekly-count habits.
  static const int weeklyPeriodsPerLevel = 4;

  /// Periods needed to advance from [level] (0 at the max level).
  static int periodsRequired(HabitSchedule schedule, int level) {
    if (level >= maxLevel) return 0;
    if (schedule.unit == PeriodUnit.week) return weeklyPeriodsPerLevel;
    return switch (level) {
      1 => 7,
      2 => 14,
      _ => 20,
    };
  }

  static HabitStats computeStats({
    required HabitSchedule schedule,
    required int level,
    required Iterable<LocalDate> completions,
    required LocalDate createdOn,
    required LocalDate levelStartedOn,
    required LocalDate today,
  }) {
    final done = completions.toSet();
    final levelStart = levelStartedOn.isBefore(createdOn)
        ? createdOn
        : levelStartedOn;

    final history = _periods(schedule, done, from: createdOn, today: today);
    final sinceLevel = _periods(
      schedule,
      done.where((d) => !d.isBefore(levelStart)).toSet(),
      from: levelStart,
      today: today,
    );

    final weekStart = today.weekStart;
    final current = history.isNotEmpty && history.last.open
        ? history.last
        : null;

    return HabitStats(
      level: level,
      unit: schedule.unit,
      currentStreak: _currentStreak(history),
      longestStreak: _longestStreak(history),
      levelProgress: _levelProgress(sinceLevel),
      periodsRequired: periodsRequired(schedule, level),
      missedInARow: _missedInARow(history),
      doneToday: done.contains(today),
      isScheduledToday: schedule.isScheduledOn(today),
      currentPeriodDone: current?.satisfied ?? false,
      completionsThisWeek: done
          .where((d) => !d.isBefore(weekStart) && !d.isAfter(today))
          .length,
    );
  }

  static List<_Period> _periods(
    HabitSchedule schedule,
    Set<LocalDate> done, {
    required LocalDate from,
    required LocalDate today,
  }) {
    final periods = <_Period>[];
    if (from.isAfter(today)) return periods;

    switch (schedule) {
      case TimesPerWeekSchedule(:final times):
        for (
          var week = from.weekStart;
          !week.isAfter(today.weekStart);
          week = week.addDays(7)
        ) {
          final first = week.isBefore(from) ? from : week;
          final last = week.addDays(6);
          final count = done
              .where((d) => !d.isBefore(first) && !d.isAfter(last))
              .length;
          periods.add(
            _Period(
              satisfied: count >= times,
              open: week == today.weekStart,
              // A week that started before tracking began is only partly
              // available, so missing its target does not count as a miss.
              neutral: week.isBefore(from),
            ),
          );
        }
      case DailySchedule() || WeekdaysSchedule():
        for (var day = from; !day.isAfter(today); day = day.addDays(1)) {
          if (!schedule.isScheduledOn(day)) continue;
          periods.add(
            _Period(
              satisfied: done.contains(day),
              open: day == today,
              neutral: false,
            ),
          );
        }
    }
    return periods;
  }

  static int _currentStreak(List<_Period> periods) {
    var index = periods.length - 1;
    if (index >= 0 && periods[index].open && !periods[index].satisfied) {
      index--; // Today is still in play.
    }
    var streak = 0;
    for (; index >= 0 && periods[index].satisfied; index--) {
      streak++;
    }
    return streak;
  }

  static int _longestStreak(List<_Period> periods) {
    var longest = 0, run = 0;
    for (final period in periods) {
      if (period.satisfied) {
        run++;
        if (run > longest) longest = run;
      } else if (!period.open && !period.neutral) {
        run = 0;
      }
    }
    return longest;
  }

  static int _levelProgress(List<_Period> periods) {
    var progress = 0, misses = 0;
    for (final period in periods) {
      if (period.satisfied) {
        progress++;
        misses = 0;
      } else if (!period.open && !period.neutral) {
        misses++;
        if (misses >= 2) progress = 0;
      }
    }
    return progress;
  }

  static int _missedInARow(List<_Period> periods) {
    var index = periods.length - 1;
    if (index >= 0 && periods[index].open && !periods[index].satisfied) {
      index--;
    }
    var missed = 0;
    for (; index >= 0; index--) {
      final period = periods[index];
      if (period.satisfied || period.neutral) break;
      missed++;
    }
    return missed;
  }
}

class _Period {
  const _Period({
    required this.satisfied,
    required this.open,
    required this.neutral,
  });

  final bool satisfied;

  /// The period containing today (not finished yet).
  final bool open;

  /// A partial first period that cannot count as a miss.
  final bool neutral;
}
