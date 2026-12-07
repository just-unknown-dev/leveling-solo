import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

final LocalDate day = LocalDate(2026, 9, 26);

List<DailyQuestKind> kinds(List<DailyQuest> quests) =>
    quests.map((q) => q.kind).toList();

void main() {
  group('DailyQuests.build', () {
    test(
      'a brand-new user gets generic items and setup prompts, none done',
      () {
        final quests = DailyQuests.build(DailyQuestInputs(date: day));
        expect(kinds(quests), [
          DailyQuestKind.meal,
          DailyQuestKind.move,
          DailyQuestKind.setupHabit,
          DailyQuestKind.setupQuest,
          DailyQuestKind.setupMoney,
        ]);
        expect(quests.where((q) => q.done), isEmpty);
        expect(DailyQuests.completedCount(quests), 0);
        expect(DailyQuests.countedTotal(quests), 2);
      },
    );

    test('ids are deterministic', () {
      final quests = DailyQuests.build(
        DailyQuestInputs(
          date: day,
          habitsDue: const [(uid: 'h1', name: 'Read', done: false)],
          moneyStarted: true,
          nextMilestone: (uid: 'm1', title: 'Draft outline', done: false),
          hasActiveQuests: true,
        ),
      );
      expect(quests.map((q) => q.id), [
        'dq:2026-09-26:habit:h1',
        'dq:2026-09-26:meal',
        'dq:2026-09-26:move',
        'dq:2026-09-26:spend',
        'dq:2026-09-26:milestone:m1',
      ]);
      expect(quests.first.refUid, 'h1');
      expect(quests.first.title, 'Read');
      expect(quests.last.refUid, 'm1');
      expect(quests.last.title, 'Draft outline');

      final setup = DailyQuests.build(DailyQuestInputs(date: day));
      expect(setup.where((q) => q.isSetup).map((q) => q.id), [
        'dq:2026-09-26:setup:habit',
        'dq:2026-09-26:setup:quest',
        'dq:2026-09-26:setup:money',
      ]);
    });

    test('habits due come first, in the given order, once each', () {
      final quests = DailyQuests.build(
        DailyQuestInputs(
          date: day,
          hasHabits: true,
          habitsDue: const [
            (uid: 'b', name: 'Walk', done: true),
            (uid: 'a', name: 'Read', done: false),
            (uid: 'b', name: 'Walk', done: true),
          ],
        ),
      );
      final habits = quests.where((q) => q.kind == DailyQuestKind.habit);
      expect(habits.map((q) => q.refUid), ['b', 'a']);
      expect(habits.map((q) => q.done), [true, false]);
      expect(kinds(quests).take(2), everyElement(DailyQuestKind.habit));
    });

    test('items are done only with matching data', () {
      DailyQuest item(DailyQuestKind kind, DailyQuestInputs inputs) =>
          DailyQuests.build(inputs).firstWhere((q) => q.kind == kind);

      expect(
        item(DailyQuestKind.meal, DailyQuestInputs(date: day)).done,
        isFalse,
      );
      expect(
        item(
          DailyQuestKind.meal,
          DailyQuestInputs(date: day, foodLogsToday: 1),
        ).done,
        isTrue,
      );

      final minMinutes = ActivityRules.minQualifyingMinutes;
      expect(
        item(
          DailyQuestKind.move,
          DailyQuestInputs(
            date: day,
            longestActivityMinutesToday: minMinutes - 1,
          ),
        ).done,
        isFalse,
      );
      expect(
        item(
          DailyQuestKind.move,
          DailyQuestInputs(date: day, longestActivityMinutesToday: minMinutes),
        ).done,
        isTrue,
      );

      expect(
        item(
          DailyQuestKind.spend,
          DailyQuestInputs(date: day, moneyStarted: true),
        ).done,
        isFalse,
      );
      expect(
        item(
          DailyQuestKind.spend,
          DailyQuestInputs(date: day, moneyStarted: true, transactionsToday: 2),
        ).done,
        isTrue,
      );

      expect(
        item(
          DailyQuestKind.milestone,
          DailyQuestInputs(
            date: day,
            hasActiveQuests: true,
            nextMilestone: (uid: 'm', title: 'x', done: true),
          ),
        ).done,
        isTrue,
      );
    });

    test('spend needs money started; otherwise a setup prompt', () {
      final notStarted = DailyQuests.build(
        DailyQuestInputs(date: day, transactionsToday: 3),
      );
      expect(kinds(notStarted), isNot(contains(DailyQuestKind.spend)));
      expect(kinds(notStarted), contains(DailyQuestKind.setupMoney));

      final started = DailyQuests.build(
        DailyQuestInputs(date: day, moneyStarted: true),
      );
      expect(kinds(started), contains(DailyQuestKind.spend));
      expect(kinds(started), isNot(contains(DailyQuestKind.setupMoney)));
    });

    test('habits or quests that exist replace their setup prompts', () {
      final quests = DailyQuests.build(
        DailyQuestInputs(date: day, hasHabits: true, hasActiveQuests: true),
      );
      // No habit is due today and no milestone is open: nothing to show.
      expect(kinds(quests), [
        DailyQuestKind.meal,
        DailyQuestKind.move,
        DailyQuestKind.setupMoney,
      ]);
    });

    test('focus areas limit everything but habits due', () {
      final inputs = DailyQuestInputs(
        date: day,
        habitsDue: const [(uid: 'h', name: 'Stretch', done: true)],
        hasHabits: true,
        nextMilestone: (uid: 'm', title: 'Plan', done: false),
        hasActiveQuests: true,
        moneyStarted: true,
        focusAreas: const {XpCategory.finances},
      );
      expect(kinds(DailyQuests.build(inputs)), [
        DailyQuestKind.habit,
        DailyQuestKind.spend,
      ]);

      final fresh = DailyQuests.build(
        DailyQuestInputs(
          date: day,
          focusAreas: const {XpCategory.health, XpCategory.custom},
        ),
      );
      expect(kinds(fresh), [
        DailyQuestKind.meal,
        DailyQuestKind.move,
        DailyQuestKind.setupQuest,
      ]);
    });

    test('empty focus areas means every area', () {
      final all = DailyQuests.build(DailyQuestInputs(date: day));
      final everyArea = DailyQuests.build(
        DailyQuestInputs(date: day, focusAreas: XpCategory.values.toSet()),
      );
      expect(everyArea, all);
    });

    test('full order: habits, meal, move, spend, milestone, setup', () {
      final quests = DailyQuests.build(
        DailyQuestInputs(
          date: day,
          habitsDue: const [(uid: 'h', name: 'Read', done: false)],
          nextMilestone: (uid: 'm', title: 'Plan', done: false),
          moneyStarted: true,
        ),
      );
      expect(kinds(quests), [
        DailyQuestKind.habit,
        DailyQuestKind.meal,
        DailyQuestKind.move,
        DailyQuestKind.spend,
        DailyQuestKind.milestone,
      ]);
    });
  });

  group('DailyQuests.completedCount', () {
    test('counts done items and never setup prompts', () {
      final quests = DailyQuests.build(
        DailyQuestInputs(
          date: day,
          habitsDue: const [
            (uid: 'a', name: 'A', done: true),
            (uid: 'b', name: 'B', done: false),
          ],
          foodLogsToday: 2,
          longestActivityMinutesToday: 30,
        ),
      );
      expect(DailyQuests.completedCount(quests), 3);
      expect(DailyQuests.countedTotal(quests), 4);
      expect(quests.where((q) => q.isSetup), hasLength(2));
      expect(quests.where((q) => q.isSetup && q.done), isEmpty);

      // Even a hand-made "done" setup prompt is not counted.
      const setup = DailyQuest(
        id: 'dq:x:setup:habit',
        kind: DailyQuestKind.setupHabit,
        done: true,
      );
      expect(DailyQuests.completedCount([setup]), 0);
    });
  });

  group('meal plan', () {
    DailyQuest meal(DailyQuestInputs inputs) =>
        DailyQuests.build(inputs)
            .firstWhere((q) => q.kind == DailyQuestKind.meal);

    test('without a plan the meal item is the classic one', () {
      final q = meal(DailyQuestInputs(date: day, foodLogsToday: 1));
      expect(q.done, isTrue);
      expect(q.progress, isNull);
      expect(q.goal, isNull);
      expect(q.refUid, isNull);
    });

    test('with a plan it counts planned meals and names the next one', () {
      final q = meal(
        DailyQuestInputs(
          date: day,
          foodLogsToday: 2,
          plannedMeals: 3,
          plannedMealsLogged: 2,
          nextPlannedMeal: 'dinner',
        ),
      );
      expect(q.id, 'dq:${day.key}:meal');
      expect(q.kind, DailyQuestKind.meal);
      expect(q.done, isFalse, reason: 'two logs are not the whole plan');
      expect(q.progress, 2);
      expect(q.goal, 3);
      expect(q.refUid, 'dinner');
    });

    test('it is done once every planned meal is logged', () {
      final q = meal(
        DailyQuestInputs(
          date: day,
          foodLogsToday: 3,
          plannedMeals: 3,
          plannedMealsLogged: 3,
          nextPlannedMeal: 'dinner',
        ),
      );
      expect(q.done, isTrue);
      expect(q.progress, 3);
      expect(q.refUid, isNull, reason: 'nothing left to log');
    });

    test('progress never exceeds the plan', () {
      final q = meal(
        DailyQuestInputs(date: day, plannedMeals: 2, plannedMealsLogged: 5),
      );
      expect(q.progress, 2);
      expect(q.done, isTrue);
    });

    test('progress is part of equality so the list repaints', () {
      DailyQuest at(int logged) => meal(
        DailyQuestInputs(
          date: day,
          plannedMeals: 3,
          plannedMealsLogged: logged,
        ),
      );
      expect(at(1), isNot(at(2)));
      expect(at(2), at(2));
    });

    test('focus areas still hide it', () {
      final quests = DailyQuests.build(
        DailyQuestInputs(
          date: day,
          plannedMeals: 3,
          focusAreas: const {XpCategory.finances},
        ),
      );
      expect(kinds(quests), isNot(contains(DailyQuestKind.meal)));
    });
  });
}
