import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

/// Consecutive dates ending at (and including) [last].
List<LocalDate> run(LocalDate last, int days) => [
  for (var i = days - 1; i >= 0; i--) last.addDays(-i),
];

HabitStats stats({
  HabitSchedule schedule = HabitSchedule.daily,
  int level = 1,
  required Iterable<LocalDate> done,
  required LocalDate created,
  LocalDate? levelStarted,
  required LocalDate today,
}) => HabitRules.computeStats(
  schedule: schedule,
  level: level,
  completions: done,
  createdOn: created,
  levelStartedOn: levelStarted ?? created,
  today: today,
);

void main() {
  final today = LocalDate(2026, 9, 25); // a Friday

  group('HabitSchedule', () {
    test('round-trips through encode/decode', () {
      for (final schedule in [
        HabitSchedule.daily,
        const TimesPerWeekSchedule(3),
        WeekdaysSchedule({1, 3, 5}),
      ]) {
        expect(HabitSchedule.decode(schedule.encode()), schedule);
      }
    });

    test('unknown or invalid values fall back to daily', () {
      expect(HabitSchedule.decode(null), HabitSchedule.daily);
      expect(HabitSchedule.decode('weekly:9'), HabitSchedule.daily);
      expect(HabitSchedule.decode('days:'), HabitSchedule.daily);
    });
  });

  group('daily habits', () {
    test('7 straight days unlock level 2', () {
      final s = stats(
        done: run(today, 7),
        created: today.addDays(-6),
        today: today,
      );
      expect(s.currentStreak, 7);
      expect(s.levelProgress, 7);
      expect(s.periodsRequired, 7);
      expect(s.canLevelUp, isTrue);
    });

    test('an unfinished today does not break the streak', () {
      final s = stats(
        done: run(today.addDays(-1), 5),
        created: today.addDays(-5),
        today: today,
      );
      expect(s.currentStreak, 5);
      expect(s.doneToday, isFalse);
      expect(s.missedInARow, 0);
    });

    test('one miss is forgiven for level progress but ends the streak', () {
      final done = [
        ...run(today.addDays(-5), 4), // days -8..-5
        ...run(today, 4), // days -3..0 (day -4 missed)
      ];
      final s = stats(done: done, created: today.addDays(-8), today: today);
      expect(s.currentStreak, 4);
      expect(s.longestStreak, 4);
      expect(s.levelProgress, 8);
    });

    test('two misses in a row reset level progress (never miss twice)', () {
      final done = [
        ...run(today.addDays(-6), 5), // days -10..-6
        ...run(today, 4), // days -3..0 (days -5 and -4 missed)
      ];
      final s = stats(done: done, created: today.addDays(-10), today: today);
      expect(s.levelProgress, 4);
      expect(s.longestStreak, 5);
    });

    test('reports missed days and suggests dropping a level', () {
      final s = stats(
        level: 2,
        done: run(today.addDays(-3), 3),
        created: today.addDays(-5),
        today: today,
      );
      expect(s.missedInARow, 2); // days -2 and -1; today is still open
      expect(s.shouldSuggestDropLevel, isTrue);
      expect(s.shouldNudge, isFalse);
    });

    test('progress only counts days since the current level started', () {
      final s = stats(
        level: 2,
        done: run(today, 10),
        created: today.addDays(-9),
        levelStarted: today.addDays(-2),
        today: today,
      );
      expect(s.levelProgress, 3);
      expect(s.periodsRequired, 14);
      expect(s.currentStreak, 10);
    });

    test('max level cannot level up', () {
      final s = stats(
        level: HabitRules.maxLevel,
        done: run(today, 40),
        created: today.addDays(-39),
        today: today,
      );
      expect(s.periodsRequired, 0);
      expect(s.canLevelUp, isFalse);
    });
  });

  group('weekday habits', () {
    test('unscheduled days never break the streak', () {
      final schedule = WeekdaysSchedule({1, 3, 5}); // Mon, Wed, Fri
      final done = [
        LocalDate(2026, 9, 14), // Mon
        LocalDate(2026, 9, 16), // Wed
        LocalDate(2026, 9, 18), // Fri
        LocalDate(2026, 9, 21), // Mon
        LocalDate(2026, 9, 23), // Wed
        today, // Fri
      ];
      final s = stats(
        schedule: schedule,
        done: done,
        created: LocalDate(2026, 9, 14),
        today: today,
      );
      expect(s.currentStreak, 6);
      expect(s.levelProgress, 6);
      expect(s.isScheduledToday, isTrue);
    });
  });

  group('times-per-week habits', () {
    const schedule = TimesPerWeekSchedule(3);

    test('4 qualifying weeks unlock the next level', () {
      final done = <LocalDate>[];
      for (var week = 0; week < 4; week++) {
        final monday = LocalDate(2026, 8, 31).addDays(7 * week);
        done.addAll([monday, monday.addDays(2), monday.addDays(4)]);
      }
      final s = stats(
        schedule: schedule,
        done: done,
        created: LocalDate(2026, 8, 31),
        today: today, // week of 21 Sep is the 4th and already satisfied
      );
      expect(s.unit, PeriodUnit.week);
      expect(s.periodsRequired, 4);
      expect(s.levelProgress, 4);
      expect(s.canLevelUp, isTrue);
      expect(s.completionsThisWeek, 3);
    });

    test('the current week only counts once its target is met', () {
      final monday = today.weekStart;
      final s = stats(
        schedule: schedule,
        done: [
          monday.addDays(-7),
          monday.addDays(-6),
          monday.addDays(-5),
          monday,
        ],
        created: monday.addDays(-7),
        today: today,
      );
      expect(s.currentStreak, 1);
      expect(s.currentPeriodDone, isFalse);
      expect(s.missedInARow, 0);
    });

    test('a partial first week cannot count as a miss', () {
      final s = stats(
        schedule: schedule,
        done: [today],
        created: today, // Friday: only 3 days left in the week
        today: today.addDays(7),
      );
      expect(s.missedInARow, 0);
    });
  });

  group('QuestRules', () {
    test('levels up only when every milestone at the level is done', () {
      expect(
        QuestRules.canLevelUp(level: 1, milestonesDone: [true, true]),
        isTrue,
      );
      expect(
        QuestRules.canLevelUp(level: 1, milestonesDone: [true, false]),
        isFalse,
      );
      expect(QuestRules.canLevelUp(level: 1, milestonesDone: []), isFalse);
      expect(QuestRules.canLevelUp(level: 5, milestonesDone: [true]), isFalse);
    });

    test('completes at the max level', () {
      expect(QuestRules.canComplete(level: 5, milestonesDone: [true]), isTrue);
      expect(QuestRules.canComplete(level: 4, milestonesDone: [true]), isFalse);
    });
  });

  group('ActivityRules', () {
    test('counts distinct qualifying days since the level started', () {
      final sessions = [
        (date: today, minutes: 5),
        (date: today, minutes: 30),
        (date: today.addDays(-1), minutes: 10),
        (date: today.addDays(-1), minutes: 45),
        (date: today.addDays(-2), minutes: 9),
        (date: today.addDays(-9), minutes: 60),
      ];
      final days = ActivityRules.qualifyingDaysSince(
        sessions,
        levelStartedOn: today.addDays(-3),
        today: today,
      );
      expect(days, 2);
      expect(ActivityRules.canLevelUp(level: 1, qualifyingDays: 7), isTrue);
      expect(ActivityRules.canLevelUp(level: 4, qualifyingDays: 99), isFalse);
    });
  });
}
