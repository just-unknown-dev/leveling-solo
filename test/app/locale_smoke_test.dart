import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/l10n/l10n.dart';

import '../support/app_harness.dart';

/// Every main screen in every language on a small phone with large text:
/// translations (German compounds, CJK, Devanagari) must not overflow.
///
/// The test font draws each glyph 1 em wide, wider than real Latin text,
/// so this errs on the side of catching overflows.
void main() {
  final routes = [
    Routes.today,
    Routes.habits,
    Routes.health,
    Routes.foodNew,
    Routes.healthSettings,
    Routes.mealPlan,
    Routes.mealPlanAt(LocalDate(2026, 9, 21)),
    Routes.grocery(),
    Routes.planMeal(LocalDate(2026, 9, 26), 'dinner'),
    Routes.finances,
    Routes.quests,
    Routes.profile,
    Routes.settings,
    Routes.achievements,
    Routes.grove,
    Routes.groveFirefly,
    Routes.groveGlide,
    Routes.groveLantern,
    Routes.shop,
    Routes.boss,
  ];

  late AppHarness app;

  Future<void> seed() async {
    final h = app.core;
    await h.habits.addHabit(
      name: 'Read 10 pages',
      category: HabitCategory.learning,
      schedule: HabitSchedule.daily,
      targetMinutes: 10,
    );
    await h.health.addFood(name: 'Poha', calories: 1240, protein: 30);
    await h.finances.completeOnboarding(income: 60000, balance: 20000);
    await h.finances.addTransaction(
      category: FinanceCategory.food,
      amount: Money.fromMajor(600, 'INR'),
    );
    await h.custom.addQuest(
      title: 'Run a 10K',
      milestones: ['Run 3K without stopping', 'Run 5K'],
    );
    // A meal plan (lunch changed for today, a planned dinner) and a
    // template, so the plan pages and the planned cards show.
    FoodDef food(String id) => h.foods.catalog.value.byId(id)!;
    final today = h.clock.today();
    await h.mealPlan.setMeal(today, MealType.lunch, [
      PlateItem.of(food('rajma')),
      PlateItem.of(food('jeera_rice')),
    ], MealPlanScope.everyWeek);
    await h.mealPlan.setMeal(today, MealType.lunch, [
      PlateItem.of(food('khichdi')),
    ], MealPlanScope.thisDay);
    await h.mealPlan.setMeal(today, MealType.dinner, [
      PlateItem.of(food('roti'), qty: 2),
      PlateItem.of(food('palak_paneer')),
      PlateItem.of(food('banana')),
    ], MealPlanScope.everyWeek);
    await h.mealPlan.saveWeekAsTemplate('Busy week', IsoWeek.of(today));
    await h.mealReminders.setEnabled(true);
    await h.settle();
  }

  for (final locale in L10n.supportedLocales) {
    group(locale.toLanguageTag(), () {
      setUp(() async => app = await AppHarness.create());
      tearDown(AppHarness.reset);

      for (final route in routes) {
        testWidgets(route, (tester) async {
          tester.view
            ..physicalSize = const Size(360, 640)
            ..devicePixelRatio = 1;
          tester.platformDispatcher
            ..textScaleFactorTestValue = 1.3
            ..localesTestValue = [locale];
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          await tester.runAsync(seed);

          // Layout errors (overflows) fail the test with the full report.
          await pumpApp(tester, location: route);

          // Build the whole page: overflows only show once laid out.
          final scrollables = find.byType(Scrollable);
          if (scrollables.evaluate().isNotEmpty) {
            for (var i = 0; i < 6; i++) {
              await tester.drag(
                scrollables.first,
                const Offset(0, -300),
                warnIfMissed: false,
              );
              await settle(tester);
            }
          }
          // Let snack bars and short animations finish.
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(seconds: 1));
          }
        });
      }
    });
  }
}
