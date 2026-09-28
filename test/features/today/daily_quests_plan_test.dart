import 'package:flutter_test/flutter_test.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/today/state/daily_quests_controller.dart';
import 'package:leveling_solo/features/today/state/today_pip_line.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../../support/app_harness.dart';
import '../../support/harness.dart';

PlateItem quick(String name, double kcal) => PlateItem.quick(
  name: name,
  nutrients: Nutrients(kcal: kcal),
);

void main() {
  // Logging a planned meal reads the food library from the asset bundle.
  TestWidgetsFlutterBinding.ensureInitialized();

  final monday = LocalDate(2026, 9, 28);

  group('the meal item', () {
    late Harness h;
    late DailyQuestsController c;

    setUp(() async {
      h = await Harness.create(now: DateTime(2026, 9, 28, 9));
      c = DailyQuestsController(
        habits: h.habits,
        health: h.health,
        finances: h.finances,
        custom: h.custom,
        kv: h.kv,
        clock: h.clock,
        today: h.lifecycle.today,
        mealPlan: h.mealPlan,
      );
      await c.load();
    });
    tearDown(() => c.dispose());

    DailyQuest meal() =>
        c.quests.value.firstWhere((q) => q.kind == DailyQuestKind.meal);

    Future<void> planToday(List<MealType> meals) async {
      for (final type in meals) {
        await h.mealPlan.setMeal(monday, type, [
          quick('${type.title} plate', type == MealType.dinner ? 540 : 300),
        ], MealPlanScope.thisDay);
      }
    }

    test('without a plan: one logged meal of any kind', () async {
      expect(meal().goal, isNull);
      expect(meal().progress, isNull);
      expect(c.routeFor(meal()), Routes.foodNew);
      expect(DailyQuestsController.completesInPlace(meal()), isFalse);
      expect(
        await c.complete(meal()),
        isA<DailyQuestOpenRoute>().having(
          (a) => a.route,
          'route',
          Routes.foodNew,
        ),
      );

      await h.health.logPlate([quick('Chai', 90)], mealType: MealType.snack);
      expect(meal().done, isTrue);
      expect(h.totalXp, 5);
    });

    test('with a plan: planned meals logged, "2 of 3"', () async {
      await planToday([MealType.breakfast, MealType.lunch, MealType.dinner]);
      expect(meal().goal, 3);
      expect(meal().progress, 0);
      expect(meal().refUid, 'breakfast');
      expect(meal().done, isFalse);
      expect(
        c.routeFor(meal()),
        Routes.foodNewFor('breakfast', fromPlan: true),
      );
      expect(DailyQuestsController.completesInPlace(meal()), isTrue);

      // A snack is not planned: no progress.
      await h.health.logPlate([quick('Chai', 90)], mealType: MealType.snack);
      expect(meal().progress, 0);

      // Breakfast as changed still counts.
      await h.health.logPlate([
        quick('Upma', 250),
      ], mealType: MealType.breakfast);
      await h.health.logPlate([quick('Thali', 700)], mealType: MealType.lunch);
      expect(meal().progress, 2);
      expect(meal().goal, 3);
      expect(meal().refUid, 'dinner');
      expect(meal().done, isFalse);
      expect(c.routeFor(meal()), Routes.foodNewFor('dinner', fromPlan: true));

      await h.health.logPlate([quick('Roti', 300)], mealType: MealType.dinner);
      expect(meal().progress, 3);
      expect(meal().done, isTrue);
      expect(meal().refUid, isNull);
      expect(DailyQuestsController.completesInPlace(meal()), isFalse);
      expect(await c.complete(meal()), isA<DailyQuestNoop>());
      // XP only from the four meals logged, through the ledger.
      expect(h.totalXp, 20);
    });

    test('ticking logs the next planned meal, with an undo', () async {
      await planToday([MealType.lunch, MealType.dinner]);
      await h.health.logPlate([quick('Dal', 300)], mealType: MealType.lunch);
      expect(meal().refUid, 'dinner');
      final xp = h.totalXp;

      final action = await c.complete(meal());
      expect(action, isA<DailyQuestCompleted>());
      final completed = action as DailyQuestCompleted;
      expect(completed.message, 'Dinner logged · 540 kcal');
      final dinner = h.health.todayFood.value.where(
        (e) => e.mealType == MealType.dinner,
      );
      expect(dinner.single.name, 'Dinner plate');
      expect(meal().done, isTrue);
      expect(meal().progress, 2);
      expect(h.totalXp, xp + 5, reason: 'the meal earns; the plan never');

      await completed.undo();
      expect(
        h.health.todayFood.value.where((e) => e.mealType == MealType.dinner),
        isEmpty,
      );
      expect(meal().done, isFalse);
      expect(meal().refUid, 'dinner');
      expect(h.totalXp, xp);
    });

    test('the meal item follows the plan as the day rolls over', () async {
      await planToday([MealType.lunch]);
      expect(meal().goal, 1);
      h.clock.value = DateTime(2026, 9, 29, 9);
      await h.lifecycle.checkDay();
      expect(meal().goal, isNull, reason: 'nothing planned on Tuesday');
      expect(meal().id, 'dq:2026-09-29:meal');
    });
  });

  group("Pip's line", () {
    late AppHarness app;

    setUp(() async {
      app = await AppHarness.create(now: DateTime(2026, 9, 28, 15));
    });
    tearDown(AppHarness.reset);

    String line() =>
        todayPipLine(JustDi.get<DailyQuestsController>(), L10n.current).text;

    test('"No meal logged" only while no planned meal is logged', () async {
      final h = app.core;
      final noMeal = L10n.current.pipLineMealNotLogged;
      for (final type in [
        MealType.breakfast,
        MealType.lunch,
        MealType.dinner,
      ]) {
        await h.mealPlan.setMeal(monday, type, [
          quick('Plate', 300),
        ], MealPlanScope.thisDay);
      }
      expect(line(), noMeal);

      await h.health.logPlate([
        quick('Poha', 250),
      ], mealType: MealType.breakfast);
      final quest = JustDi.get<DailyQuestsController>().quests.value.firstWhere(
        (q) => q.kind == DailyQuestKind.meal,
      );
      expect(quest.progress, 1);
      expect(quest.done, isFalse);
      expect(line(), isNot(noMeal));
    });
  });
}
