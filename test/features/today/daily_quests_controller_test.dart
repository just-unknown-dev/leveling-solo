import 'package:flutter_test/flutter_test.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/today/state/daily_quests_controller.dart';

import '../../support/harness.dart';

void main() {
  late Harness h;
  late Signal<LocalDate> today;
  late DailyQuestsController c;

  setUp(() async {
    h = await Harness.create();
    today = Signal<LocalDate>(h.clock.today());
    c = DailyQuestsController(
      habits: h.habits,
      health: h.health,
      finances: h.finances,
      custom: h.custom,
      kv: h.kv,
      clock: h.clock,
      today: today,
    );
    await c.load();
  });
  tearDown(() => c.dispose());

  List<DailyQuestKind> kinds() => [for (final q in c.quests.value) q.kind];
  DailyQuest quest(DailyQuestKind kind) =>
      c.quests.value.firstWhere((q) => q.kind == kind);

  test('a new user sees open health items and setup prompts, nothing done', () {
    expect(kinds(), [
      DailyQuestKind.meal,
      DailyQuestKind.move,
      DailyQuestKind.setupHabit,
      DailyQuestKind.setupQuest,
      DailyQuestKind.setupMoney,
    ]);
    expect(c.quests.value.where((q) => q.done), isEmpty);
    expect(c.completedCount.value, 0);
    expect(c.countedTotal.value, 2, reason: 'setup prompts do not count');
    for (final kind in [
      DailyQuestKind.setupHabit,
      DailyQuestKind.setupQuest,
      DailyQuestKind.setupMoney,
    ]) {
      expect(c.rewardXp(quest(kind)), isNull);
    }
  });

  test('setup prompts open their editors and never become done', () async {
    expect(
      await c.complete(quest(DailyQuestKind.setupHabit)),
      isA<DailyQuestOpenRoute>().having(
        (a) => a.route,
        'route',
        Routes.habitNew,
      ),
    );
    expect(
      await c.complete(quest(DailyQuestKind.setupQuest)),
      isA<DailyQuestOpenRoute>().having(
        (a) => a.route,
        'route',
        Routes.questNew,
      ),
    );
    expect(
      await c.complete(quest(DailyQuestKind.setupMoney)),
      isA<DailyQuestOpenRoute>().having(
        (a) => a.route,
        'route',
        Routes.finances,
      ),
    );
    expect(c.quests.value.where((q) => q.isSetup && q.done), isEmpty);
  });

  test('a habit completes in place; undo takes the XP back', () async {
    await h.habits.addHabit(
      name: 'Read 10 pages',
      category: HabitCategory.learning,
      schedule: HabitSchedule.daily,
    );
    expect(kinds(), isNot(contains(DailyQuestKind.setupHabit)));
    final habit = quest(DailyQuestKind.habit);
    expect(habit.title, 'Read 10 pages');
    expect(habit.done, isFalse);
    expect(c.rewardXp(habit), 10);
    expect(c.countedTotal.value, 3);

    final counts = <int>[];
    c.completedCount.addListener(() => counts.add(c.completedCount.value));

    final action = await c.complete(habit);
    expect(action, isA<DailyQuestCompleted>());
    expect(quest(DailyQuestKind.habit).done, isTrue);
    expect(c.completedCount.value, 1);
    expect(h.totalXp, 10);

    // Completing again does nothing.
    expect(
      await c.complete(quest(DailyQuestKind.habit)),
      isA<DailyQuestNoop>(),
    );
    expect(h.totalXp, 10);

    await (action as DailyQuestCompleted).undo();
    expect(quest(DailyQuestKind.habit).done, isFalse);
    expect(c.completedCount.value, 0);
    expect(h.totalXp, 0);
    expect(counts, [1, 0]);
  });

  test('ticking a done habit again takes it back', () async {
    await h.habits.addHabit(
      name: 'Stretch',
      category: HabitCategory.fitness,
      schedule: HabitSchedule.daily,
    );
    await c.complete(quest(DailyQuestKind.habit));
    await c.uncomplete(quest(DailyQuestKind.habit));
    expect(quest(DailyQuestKind.habit).done, isFalse);
    expect(h.totalXp, 0);
  });

  test('meal, move and spend are done only by real logs', () async {
    expect(
      await c.complete(quest(DailyQuestKind.meal)),
      isA<DailyQuestOpenRoute>().having(
        (a) => a.route,
        'route',
        Routes.foodNew,
      ),
    );
    expect(quest(DailyQuestKind.meal).done, isFalse);
    await h.health.addFood(name: 'Dal', calories: 400, protein: 20);
    expect(quest(DailyQuestKind.meal).done, isTrue);

    expect(
      await c.complete(quest(DailyQuestKind.move)),
      isA<DailyQuestOpenRoute>().having(
        (a) => a.route,
        'route',
        Routes.activityNew,
      ),
    );
    await h.health.logActivity(type: ActivityType.walking, durationMinutes: 5);
    expect(quest(DailyQuestKind.move).done, isFalse, reason: 'too short');
    await h.health.logActivity(type: ActivityType.walking, durationMinutes: 12);
    expect(quest(DailyQuestKind.move).done, isTrue);

    // Spend appears once money tracking has started.
    expect(kinds(), isNot(contains(DailyQuestKind.spend)));
    await h.finances.completeOnboarding(income: 50000, balance: 10000);
    expect(kinds(), contains(DailyQuestKind.spend));
    expect(kinds(), isNot(contains(DailyQuestKind.setupMoney)));
    expect(
      await c.complete(quest(DailyQuestKind.spend)),
      isA<DailyQuestOpenRoute>().having(
        (a) => a.route,
        'route',
        Routes.transactionNew(kind: 'expense'),
      ),
    );
    await h.finances.addTransaction(
      category: FinanceCategory.values.firstWhere(
        (c) => c.kind == TransactionKind.expense,
      ),
      amount: Money.fromMajor(120, 'INR'),
    );
    expect(quest(DailyQuestKind.spend).done, isTrue);
    expect(c.completedCount.value, 3);
  });

  test('the next milestone completes in place and stays done today', () async {
    await h.custom.addQuest(
      title: 'Run a 10K',
      milestones: ['Run 3K without stopping', 'Run 5K'],
    );
    final milestone = quest(DailyQuestKind.milestone);
    expect(milestone.title, 'Run 3K without stopping');
    expect(c.questFor(milestone)!.title, 'Run a 10K');
    expect(c.rewardXp(milestone), 10);
    expect(kinds(), isNot(contains(DailyQuestKind.setupQuest)));

    final action = await c.complete(milestone);
    expect(action, isA<DailyQuestCompleted>());
    final done = quest(DailyQuestKind.milestone);
    expect(done.title, 'Run 3K without stopping');
    expect(done.done, isTrue);
    expect(h.totalXp, 10);

    await (action as DailyQuestCompleted).undo();
    expect(quest(DailyQuestKind.milestone).done, isFalse);
    expect(h.totalXp, 0);

    // Tomorrow the next open milestone shows up.
    await c.complete(quest(DailyQuestKind.milestone));
    h.advanceDays(1);
    await h.reloadAll();
    today.value = h.clock.today();
    expect(quest(DailyQuestKind.milestone).title, 'Run 5K');
    expect(quest(DailyQuestKind.milestone).done, isFalse);
  });

  test('focus areas limit everything but habits due', () async {
    await h.habits.addHabit(
      name: 'Walk',
      category: HabitCategory.fitness,
      schedule: HabitSchedule.daily,
    );
    await c.setFocusAreas({XpCategory.finances});
    expect(h.kvValues.values[StorageKeys.focusAreas], 'finances');
    expect(kinds(), [DailyQuestKind.habit, DailyQuestKind.setupMoney]);

    await c.setFocusAreas({});
    expect(kinds(), contains(DailyQuestKind.meal));
  });

  test('focus areas and the name load from storage', () async {
    h.kvValues.values[StorageKeys.focusAreas] = 'health, custom,bogus';
    h.kvValues.values[StorageKeys.profileName] = '  Aarav ';
    await c.load();
    expect(c.focusAreas.value, {XpCategory.health, XpCategory.custom});
    expect(c.profileName.value, 'Aarav');
    expect(kinds(), [
      DailyQuestKind.meal,
      DailyQuestKind.move,
      DailyQuestKind.setupQuest,
    ]);
  });

  test('a new day starts a fresh checklist', () async {
    await h.habits.addHabit(
      name: 'Read',
      category: HabitCategory.learning,
      schedule: HabitSchedule.daily,
    );
    await c.complete(quest(DailyQuestKind.habit));
    expect(c.completedCount.value, 1);
    final firstId = quest(DailyQuestKind.habit).id;

    h.advanceDays(1);
    today.value = h.clock.today();
    expect(quest(DailyQuestKind.habit).done, isFalse);
    expect(quest(DailyQuestKind.habit).id, isNot(firstId));
    expect(c.completedCount.value, 0);
  });

  test('weekly habits at their target rest and leave the list', () async {
    final weekly = await h.habits.addHabit(
      name: 'Long run',
      category: HabitCategory.fitness,
      schedule: const TimesPerWeekSchedule(1),
    );
    await h.habits.completeToday(weekly);
    expect(quest(DailyQuestKind.habit).done, isTrue);
    h.advanceDays(1);
    await h.habits.load();
    today.value = h.clock.today();
    // 2026-09-25 is a Friday; Saturday is the same ISO week.
    expect(kinds(), isNot(contains(DailyQuestKind.habit)));
  });
}
