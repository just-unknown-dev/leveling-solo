import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/habits/data/habit.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/habits/ui/habit_labels.dart';

Habit habit({HabitSchedule schedule = HabitSchedule.daily, int? reminder}) =>
    Habit(
      uid: 'h-1',
      ownerUid: 'u',
      createdAt: '2026-09-01T00:00:00Z',
      updatedAt: '2026-09-01T00:00:00Z',
      name: 'Read',
      category: HabitCategory.learning,
      schedule: schedule,
      createdOn: LocalDate(2026, 9, 1),
      levelStartedOn: LocalDate(2026, 9, 10),
      level: 2,
      reminderMinutes: reminder,
    );

void main() {
  group('Habit record', () {
    test('round-trips through a database row', () {
      final original = habit(
        schedule: WeekdaysSchedule({1, 3}),
        reminder: 7 * 60 + 45,
      );
      final back = Habit.fromRow({...original.toMap(), 'id': 3});
      expect(back.id, 3);
      expect(back.schedule, WeekdaysSchedule({1, 3}));
      expect(back.levelStartedOn, LocalDate(2026, 9, 10));
      expect(back.reminderHour, 7);
      expect(back.reminderMinute, 45);
      expect(back.toMap(), original.toMap());
    });

    test('no reminder is stored as null, not a negative sentinel', () {
      final original = habit();
      expect(original.hasReminder, isFalse);
      expect(original.toMap()['reminder_minutes'], isNull);
      expect(
        original
            .copyWith(reminderMinutes: 60)
            .copyWith(clearReminder: true)
            .hasReminder,
        isFalse,
      );
    });

    test('completion ids are deterministic per habit and day', () {
      final completion = HabitCompletion(
        uid: habitCompletionUid('h-1', LocalDate(2026, 9, 25)),
        ownerUid: 'u',
        createdAt: '2026-09-25T20:00:00Z',
        updatedAt: '2026-09-25T20:00:00Z',
        habitUid: 'h-1',
        date: LocalDate(2026, 9, 25),
        levelAtCompletion: 2,
      );
      expect(completion.uid, 'h-1_2026-09-25');
      expect(completion.toXpSource().ledgerId, 'habit_complete:h-1:2026-09-25');
    });
  });

  group('labels', () {
    test('describe schedules and requirements', () {
      expect(scheduleLabel(HabitSchedule.daily), 'Every day');
      expect(scheduleLabel(const TimesPerWeekSchedule(3)), '3× a week');
      expect(scheduleLabel(WeekdaysSchedule({1, 5})), 'Mon · Fri');
      expect(periodCount(1, PeriodUnit.week), '1 week');
      expect(
        levelUpRequirement(const TimesPerWeekSchedule(3), 4),
        startsWith('Hit 3× a week for 4 weeks in a row.'),
      );
    });
  });

  test('framework max level matches the core rules', () {
    expect(HabitFramework.maxLevel, HabitRules.maxLevel);
    expect(HabitFramework.forLevel(99).level, HabitRules.maxLevel);
  });
}
