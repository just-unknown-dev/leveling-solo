import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/app_router.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/today/today_screen.dart';
import 'package:leveling_solo/features/today/widgets/daily_quest_tile.dart';

import '../../support/app_harness.dart';
import 'today_test_utils.dart';

/// "Eat as planned · 1 of 3" as shown (the spaces from "planned" on are
/// non-breaking).
String planTitle(int done, int total) => 'Eat as planned · $done of $total';

void main() {
  late AppHarness app;

  // 09:00 on Friday 25 September 2026.
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  final today = LocalDate(2026, 9, 25);

  MealPlanController plan() => app.core.mealPlan;
  FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;

  /// Breakfast, lunch and dinner planned today; breakfast logged.
  Future<void> seed(WidgetTester tester, {bool logBreakfast = true}) =>
      tester.runAsync(() async {
        await plan().setMeal(today, MealType.breakfast, [
          PlateItem.of(food('poha')),
          PlateItem.of(food('chai')),
        ], MealPlanScope.everyWeek);
        await plan().setMeal(today, MealType.lunch, [
          PlateItem.of(food('rajma')),
          PlateItem.of(food('jeera_rice')),
          PlateItem.of(food('cucumber')),
        ], MealPlanScope.everyWeek);
        await plan().setMeal(today, MealType.dinner, [
          PlateItem.of(food('roti'), qty: 2),
          PlateItem.of(food('dal_tadka')),
        ], MealPlanScope.everyWeek);
        if (logBreakfast) await plan().logPlanned(MealType.breakfast);
      });

  DailyQuestTile mealTile(WidgetTester tester) => tester.widget(
    find.ancestor(
      of: find.textContaining('Eat as planned'),
      matching: find.byType(DailyQuestTile),
    ),
  );

  testWidgets('a planned day reads "Eat as planned · 1 of 3"', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    await scrollTo(tester, find.text(planTitle(1, 3)));

    expect(find.text(planTitle(1, 3)), findsOneWidget);
    expect(
      find.text('Lunch next: Rajma · Jeera rice · Cucumber'),
      findsOneWidget,
    );
    final tile = mealTile(tester);
    expect(tile.progress, 1);
    expect(tile.goal, 3);
    // No XP of its own: each meal earns what any meal earns.
    expect(tile.rewardLabel, isNull);
    expect(find.byTooltip('Log Lunch as planned'), findsOneWidget);
  });

  testWidgets('the tick logs the next planned meal, with a message and Undo', (
    tester,
  ) async {
    await seed(tester);
    final before = app.core.totalXp;
    await pumpApp(tester);
    final tick = find.byTooltip('Log Lunch as planned');
    await scrollTo(tester, tick);
    await tester.tap(tick);
    await settle(tester);

    final lunch = app.core.health.todayMeals.value.last;
    expect(lunch.mealType, MealType.lunch);
    expect(lunch.entries.map((e) => e.foodId), [
      'rajma',
      'jeera_rice',
      'cucumber',
    ]);
    expect(app.core.totalXp - before, 5, reason: 'one meal, nothing extra');
    expect(
      find.text('Lunch logged · ${lunch.totals.kcal.round()} kcal'),
      findsOneWidget,
    );
    expect(find.text(planTitle(2, 3)), findsOneWidget);
    expect(
      find.textContaining('Dinner next: 2 Roti · Dal tadka'),
      findsOneWidget,
    );

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text(planTitle(1, 3)), findsOneWidget);
    expect(app.core.health.todayMeals.value, hasLength(1));
    await finish(tester);
  });

  testWidgets('tapping the quest opens Add food with the next meal; back '
      'returns to Today', (tester) async {
    await seed(tester);
    await pumpApp(tester);
    final title = find.text(planTitle(1, 3));
    await scrollTo(tester, title);
    await tester.tap(title);
    await settle(tester);

    final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
    expect(screen.fromPlan, isTrue);
    expect(screen.meal, MealType.lunch);
    expect(find.text('Plate · 3 items'), findsOneWidget);

    // Pushed, not gone to: back is Today again.
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(
      GoRouter.of(rootNavigatorKey.currentContext!)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      Routes.today,
    );
  });

  testWidgets('once every planned meal is logged the quest is done', (
    tester,
  ) async {
    await seed(tester);
    await tester.runAsync(() async {
      await plan().logPlanned(MealType.lunch);
      await plan().logPlanned(MealType.dinner);
    });
    await pumpApp(tester);
    await scrollTo(tester, find.text(planTitle(3, 3)));
    expect(find.text('All planned meals logged'), findsOneWidget);
    final tile = mealTile(tester);
    expect(tile.done, isTrue);
    expect(tile.onTick, isNull);
  });

  testWidgets('without a plan the meal quest is as before', (tester) async {
    await pumpApp(tester);
    await scrollTo(tester, find.text('Log a meal'));
    final tile = tester.widget<DailyQuestTile>(
      find.ancestor(
        of: find.text('Log a meal'),
        matching: find.byType(DailyQuestTile),
      ),
    );
    expect(tile.goal, isNull);
    expect(tile.rewardLabel, '+5 XP');
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';
    testWidgets('the planned quest fits a small phone in $name', (
      tester,
    ) async {
      await seed(tester, logBreakfast: false);
      useSmallPhone(tester);
      await pumpApp(tester, themeMode: mode);
      await scrollThrough(tester);
      expect(tester.takeException(), isNull);
      expectTooltipsOnIconButtons(tester);
    });
  }
}
