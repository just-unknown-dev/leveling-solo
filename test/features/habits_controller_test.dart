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
}
