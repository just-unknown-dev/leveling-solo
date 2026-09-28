import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/health_screen.dart';
import 'package:leveling_solo/features/health/ui/plan/meal_plan_screen.dart';
import 'package:leveling_solo/features/health/ui/plan/planned_meal_card.dart';
import 'package:leveling_solo/features/today/state/daily_quests_controller.dart';

import '../../support/app_harness.dart';

/// A small phone with large text.
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  late AppHarness app;

  // 09:00 on Friday 25 September 2026.
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  final today = LocalDate(2026, 9, 25);

  MealPlanController plan() => app.core.mealPlan;
  FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;

  /// Lunch and dinner planned today (lunch is next at 09:00).
  Future<void> seedPlan(WidgetTester tester) => tester.runAsync(() async {
    await plan().setMeal(today, MealType.lunch, [
      PlateItem.of(food('rajma')),
      PlateItem.of(food('jeera_rice')),
    ], MealPlanScope.everyWeek);
    await plan().setMeal(today, MealType.dinner, [
      PlateItem.of(food('roti'), qty: 2),
      PlateItem.of(food('dal_tadka')),
    ], MealPlanScope.everyWeek);
  });

  Finder list() => find.byType(Scrollable).first;

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 150, scrollable: list());
    await settle(tester);
  }

  /// Lets snack bars time out so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
  }

  DailyQuest mealQuest() => DailyQuestsController.instance.quests.value
      .firstWhere((q) => q.kind == DailyQuestKind.meal);

  testWidgets('planned meals not logged yet show as planned cards', (
    tester,
  ) async {
    await seedPlan(tester);
    await pumpApp(tester, location: Routes.health);
    await scrollTo(tester, find.byType(PlannedMealCard).last);

    final cards = tester
        .widgetList<PlannedMealCard>(find.byType(PlannedMealCard))
        .toList();
    expect(cards.map((c) => c.meal.mealType), [
      MealType.lunch,
      MealType.dinner,
    ]);
    // The next one is open, later ones are a line.
    expect(cards.map((c) => c.expanded), [true, false]);
    expect(find.text('PLANNED'), findsNWidgets(2));
    expect(find.text('Rajma · Jeera rice'), findsOneWidget);
    expect(find.text('Ate this'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    expect(find.textContaining('2 Roti · Dal tadka · '), findsOneWidget);
    // Nothing logged, so no invitation to log either.
    expect(find.text('No food logged yet today.'), findsNothing);
    // A plan exists: no invitation to plan.
    expect(find.text('Plan meals once, they repeat every week'), findsNothing);
  });

  testWidgets('"Ate this" logs the meal once; Undo takes it back', (
    tester,
  ) async {
    await seedPlan(tester);
    await pumpApp(tester, location: Routes.health);
    final ate = find.text('Ate this');
    await scrollTo(tester, ate);

    // A quick second tap logs nothing more.
    await tester.tap(ate);
    await tester.tap(ate, warnIfMissed: false);
    await settle(tester);

    final meals = app.core.health.todayMeals.value;
    expect(meals, hasLength(1));
    expect(meals.single.mealType, MealType.lunch);
    expect(meals.single.entries.map((e) => e.foodId), ['rajma', 'jeera_rice']);
    // One meal's XP, nothing extra for the plan.
    expect(app.core.totalXp, 5);
    expect(plan().todayProgress.value.logged, {MealType.lunch});
    expect(mealQuest().progress, 1);
    expect(mealQuest().goal, 2);

    final kcal = meals.single.totals.kcal.round();
    expect(find.text('Lunch logged · $kcal kcal'), findsOneWidget);
    // Lunch is a logged meal now; dinner is next and open.
    final cards = tester
        .widgetList<PlannedMealCard>(find.byType(PlannedMealCard))
        .toList();
    expect(cards.single.meal.mealType, MealType.dinner);
    expect(cards.single.expanded, isTrue);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(app.core.health.todayMeals.value, isEmpty);
    expect(app.core.totalXp, 0);
    expect(find.byType(PlannedMealCard), findsNWidgets(2));
    await finish(tester);
  });

  testWidgets('a planned card sits among logged meals in eating order', (
    tester,
  ) async {
    await seedPlan(tester);
    await tester.runAsync(
      () => app.core.health.logPlate([
        PlateItem.of(food('poha')),
      ], mealType: MealType.breakfast),
    );
    await tester.runAsync(
      () => app.core.health.logPlate([
        PlateItem.of(food('banana')),
      ], mealType: MealType.snack),
    );
    await pumpApp(tester, location: Routes.health);
    await scrollTo(tester, find.byType(PlannedMealCard).last);

    double top(Finder f) => tester.getTopLeft(f).dy;
    final breakfast = top(find.text('Breakfast'));
    final lunch = top(find.byType(PlannedMealCard).first);
    final snack = top(find.text('Snack'));
    final dinner = top(find.byType(PlannedMealCard).last);
    expect(breakfast < lunch && lunch < snack && snack < dinner, isTrue);
  });

  testWidgets('"Change" opens Add food with the planned meal', (tester) async {
    await seedPlan(tester);
    await pumpApp(tester, location: Routes.health);
    await scrollTo(tester, find.text('Change'));
    await tester.tap(find.text('Change'));
    await settle(tester);

    final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
    expect(screen.fromPlan, isTrue);
    expect(screen.meal, MealType.lunch);
    expect(find.text('LUNCH · TODAY'), findsOneWidget);
    expect(find.text('Plate · 2 items'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(HealthScreen), findsOneWidget);
    expect(app.core.health.todayFood.value, isEmpty);
  });

  testWidgets('a later planned meal opens Add food for it', (tester) async {
    await seedPlan(tester);
    await pumpApp(tester, location: Routes.health);
    final dinner = find.textContaining('2 Roti · Dal tadka · ');
    await scrollTo(tester, dinner);
    await tester.tap(dinner);
    await settle(tester);
    final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
    expect(screen.fromPlan, isTrue);
    expect(screen.meal, MealType.dinner);
  });

  testWidgets('without a plan a quiet line invites to plan', (tester) async {
    await pumpApp(tester, location: Routes.health);
    final invite = find.text('Plan meals once, they repeat every week');
    await scrollTo(tester, invite);
    expect(find.byType(PlannedMealCard), findsNothing);
    await tester.tap(invite);
    await settle(tester);
    expect(find.byType(MealPlanScreen), findsOneWidget);
  });

  testWidgets('the calendar button and the link open the meal plan', (
    tester,
  ) async {
    await pumpApp(tester, location: Routes.health);
    final calendar = find.byTooltip('Meal plan');
    expect(tester.getSize(calendar).shortestSide, greaterThanOrEqualTo(44));
    await tester.tap(calendar);
    await settle(tester);
    expect(find.byType(MealPlanScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);

    final link = find.widgetWithText(TextButton, 'Meal plan');
    await scrollTo(tester, link);
    expect(tester.getSize(link).height, greaterThanOrEqualTo(44));
    await tester.tap(link);
    await settle(tester);
    expect(find.byType(MealPlanScreen), findsOneWidget);
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';
    testWidgets('planned cards fit a small phone in $name', (tester) async {
      await seedPlan(tester);
      await tester.runAsync(
        () => plan().setMeal(today, MealType.snack, [
          PlateItem.of(food('masala_dosa')),
          PlateItem.of(food('coconut_chutney')),
          PlateItem.of(food('filter_coffee')),
        ], MealPlanScope.thisDay),
      );
      usePhone(tester);
      await pumpApp(tester, location: Routes.health, themeMode: mode);
      for (var i = 0; i < 8; i++) {
        await tester.drag(list(), const Offset(0, -250));
        await settle(tester);
        expect(tester.takeException(), isNull);
        for (final b in tester.widgetList<IconButton>(
          find.byType(IconButton),
        )) {
          expect(b.tooltip, isNotEmpty);
        }
      }
    });
  }
}
