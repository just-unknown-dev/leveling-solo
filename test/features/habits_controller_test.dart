import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/habits/data/habit.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';

import '../support/harness.dart';

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());

  Future<Habit> addHabit({
    HabitSchedule schedule = HabitSchedule.daily,
    int? reminderMinutes,
  }) => h.habits.addHabit(
    name: 'Push-up',
    category: HabitCategory.fitness,
    schedule: schedule,
    reminderMinutes: reminderMinutes,
  );

  test('completing earns XP once, even when tapped twice', () async {
    final habit = await addHabit();
    await Future.wait([
      h.habits.completeToday(habit),
      h.habits.completeToday(habit),
    ]);
    await h.habits.completeToday(habit);

    expect(h.totalXp, 10);
    expect(h.habits.statsFor(habit).doneToday, isTrue);
    expect(h.habits.completedToday, 1);
  });

  test('streaks come from completions, day after day', () async {
    final habit = await addHabit();
    for (var day = 0; day < 7; day++) {
      await h.habits.completeToday(habit);
      if (day < 6) h.advanceDays(1);
    }
    await h.habits.load();
    final stats = h.habits.statsFor(habit);
    expect(stats.currentStreak, 7);
    expect(stats.canLevelUp, isTrue);
    expect(h.totalXp, 70);
  });

  test('level up is gated, sets the new target and pays once', () async {
    final habit = await addHabit();
    await h.habits.levelUp(habit);
    expect(h.habits.habitByUid(habit.uid)!.level, 1, reason: 'not earned yet');

    for (var day = 0; day < 7; day++) {
      await h.habits.completeToday(habit);
      if (day < 6) h.advanceDays(1);
    }
    await h.habits.levelUp(habit);
    final leveled = h.habits.habitByUid(habit.uid)!;
    expect(leveled.level, 2);
    expect(leveled.targetMinutes, HabitFramework.forLevel(2).suggestedMinutes);
    expect(h.habits.statsFor(leveled).levelProgress, 1, reason: 'restarts');
    expect(h.totalXp, 70 + 100);

    // Dropping and re-earning level 2 never pays twice.
    await h.habits.dropLevel(leveled);
    expect(h.habits.habitByUid(habit.uid)!.level, 1);
    expect(h.totalXp, 170);
  });

  test('the editor cannot change the level', () async {
    final habit = await addHabit();
    await h.habits.editHabit(
      h.habits.habitByUid(habit.uid)!.copyWith(level: 4, name: 'Pull-up'),
    );
    final edited = h.habits.habitByUid(habit.uid)!;
    expect(edited.name, 'Pull-up');
    expect(edited.level, 1);
  });

  test('weekday habits remind only on their days', () async {
    final habit = await addHabit(
      schedule: WeekdaysSchedule({1, 3, 5}),
      reminderMinutes: 8 * 60 + 30,
    );
    final base = habit.id! * 10;
    expect(h.notifications.scheduled.keys, {base + 1, base + 3, base + 5});

    await h.habits.archiveHabit(habit);
    expect(h.notifications.scheduled, isEmpty);
  });

  test('undoing today restores the previous XP total', () async {
    final habit = await addHabit();
    h.advanceDays(1);
    await h.habits.completeToday(habit);
    final before = h.totalXp;
    h.advanceDays(1);

    await h.habits.completeTodayByUid(habit.uid);
    expect(h.totalXp, before + 10);
    expect(h.habits.statsFor(habit).doneToday, isTrue);

    await h.habits.undoCompleteToday(habit);
    expect(h.totalXp, before);
    expect(h.habits.statsFor(habit).doneToday, isFalse);
    expect(h.habits.completionsFor(habit.uid), hasLength(1));
    expect(h.habits.statsFor(habit).currentStreak, 1, reason: 'kept');

    // Nothing to undo: a no-op. Completing again pays again.
    await h.habits.undoCompleteToday(habit);
    expect(h.totalXp, before);
    await h.habits.completeToday(habit);
    expect(h.totalXp, before + 10);
    expect(h.habits.statsFor(habit).currentStreak, 2);
  });

  test('undo by uid ignores unknown habits', () async {
    await h.habits.undoCompleteTodayByUid('missing');
    await h.habits.completeTodayByUid('missing');
    expect(h.totalXp, 0);
  });

  test('unarchive brings the habit back with its reminders', () async {
    final habit = await addHabit(reminderMinutes: 7 * 60);
    await h.habits.completeToday(habit);
    await h.habits.archiveHabit(habit);
    expect(h.habits.habitByUid(habit.uid), isNull);
    expect(h.notifications.scheduled, isEmpty);
    expect(h.totalXp, 10, reason: 'archiving keeps XP');

    await h.habits.unarchive(habit.uid);
    final back = h.habits.habitByUid(habit.uid)!;
    expect(back.archived, isFalse);
    expect(h.habits.statsFor(back).doneToday, isTrue);
    expect(h.notifications.scheduled.keys, {habit.id! * 10});
    expect(h.totalXp, 10);
  });

  test('rest days: off-schedule weekdays and met weekly targets', () async {
    // The harness clock starts on Friday 25 September 2026.
    expect(h.habits.today.weekday, DateTime.friday);
    final daily = await addHabit();
    final weekdays = await addHabit(schedule: WeekdaysSchedule({1, 3}));
    final weekly = await addHabit(schedule: const TimesPerWeekSchedule(1));

    expect(h.habits.isRestingToday(daily), isFalse);
    expect(h.habits.isRestingToday(weekdays), isTrue);
    expect(h.habits.isRestingToday(weekly), isFalse);

    await h.habits.completeToday(weekly);
    expect(h.habits.isRestingToday(weekly), isFalse, reason: 'done today');

    h.advanceDays(1);
    h.habits.refreshForToday();
    expect(h.habits.isRestingToday(weekly), isTrue, reason: 'target met');
    expect(h.habits.activeToday.map((x) => x.uid), [daily.uid]);
  });
}
