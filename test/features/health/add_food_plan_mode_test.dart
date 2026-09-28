import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/food/food_widgets.dart';
import 'package:leveling_solo/features/health/ui/food/plate_review_screen.dart';

import '../../support/app_harness.dart';

/// A small phone at a large text size.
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
  final saturday = today.addDays(1);

  MealPlanController mealPlan() => app.core.mealPlan;
  FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;

  Future<void> planMeal(
    WidgetTester tester,
    LocalDate date,
    MealType meal,
    List<PlateItem> items, {
    MealPlanScope scope = MealPlanScope.everyWeek,
  }) => tester.runAsync(() => mealPlan().setMeal(date, meal, items, scope));

  List<String?> plannedIds(LocalDate date, MealType meal) => [
    ...?mealPlan().dayPlan(date).meals[meal]?.items.map((i) => i.foodId),
  ];

  /// What the screen opened by [open] popped with, once it has.
  late Future<Object?> popped;

  /// Opens [screen] over the health tab, as the meal plan would.
  Future<void> open(
    WidgetTester tester,
    Widget screen, {
    ThemeMode themeMode = ThemeMode.dark,
  }) async {
    await pumpApp(tester, location: Routes.health, themeMode: themeMode);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    popped = navigator.push<Object?>(MaterialPageRoute(builder: (_) => screen));
    await settle(tester);
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AddFoodScreen),
        matching: find.byType(TextField),
      ),
      query,
    );
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
  }

  /// The chip whose label starts with [label].
  HealthChoiceChip chip(WidgetTester tester, String label) => tester.widget(
    find.ancestor(
      of: find.textContaining(RegExp('^$label')),
      matching: find.byType(HealthChoiceChip),
    ),
  );

  String shortDate(LocalDate date) =>
      DateFormat.MMMEd().format(date.toDateTime());

  group('logging from the plan', () {
    testWidgets("starts with today's planned meal, food ids and all", (
      tester,
    ) async {
      final rajma = food('rajma');
      await planMeal(tester, today, MealType.lunch, [
        PlateItem.of(rajma, unit: rajma.unit(FoodUnitKind.katori), qty: 1),
        PlateItem.of(food('roti'), qty: 2),
      ]);
      await open(
        tester,
        const AddFoodScreen(meal: MealType.lunch, fromPlan: true),
      );

      expect(find.text('LUNCH · TODAY'), findsOneWidget);
      expect(find.byTooltip('Change meal'), findsNothing, reason: 'fixed');
      expect(find.text('Plate · 2 items'), findsOneWidget);

      await tester.tap(find.text('Review'));
      await settle(tester);
      expect(find.text('Your plate'), findsOneWidget);
      expect(find.byType(HealthChoiceChip), findsNothing, reason: 'no meals');
      expect(find.text('1 katori · 150 g · 179 kcal'), findsOneWidget);
      expect(find.text('2 medium · 80 g · 206 kcal'), findsOneWidget);

      await tester.tap(find.text('Log meal · 385 kcal'));
      await settle(tester);
      final meal = app.core.health.todayMeals.value.single;
      expect(meal.mealType, MealType.lunch);
      expect(meal.entries.map((e) => e.foodId), ['rajma', 'roti']);
      expect(meal.entries.first.unit, 'katori');
      expect(find.byType(AddFoodScreen), findsNothing);
      expect(find.text('Lunch logged · 385 kcal'), findsOneWidget);
    });

    testWidgets('an unchanged plate leaves without asking', (tester) async {
      await planMeal(tester, today, MealType.lunch, [
        PlateItem.of(food('rajma')),
      ]);
      await open(
        tester,
        const AddFoodScreen(meal: MealType.lunch, fromPlan: true),
      );
      expect(find.text('Plate · 1 item'), findsOneWidget);

      await back(tester);
      expect(find.text('Discard this plate?'), findsNothing);
      expect(find.byType(AddFoodScreen), findsNothing);
      expect(app.core.health.todayFood.value, isEmpty);
    });

    testWidgets('with nothing planned it is a plain Add food', (tester) async {
      await open(
        tester,
        const AddFoodScreen(meal: MealType.dinner, fromPlan: true),
      );
      expect(find.text('DINNER · TODAY'), findsOneWidget);
      expect(find.textContaining('Plate ·'), findsNothing);
      await search(tester, 'rajma');
      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);

      await back(tester);
      expect(find.text('Discard this plate?'), findsOneWidget);
    });
  });

  group('planning', () {
    testWidgets('shows the date and meal; adding never logs', (tester) async {
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.dinner),
      );
      expect(
        find.text('DINNER · ${shortDate(saturday).toUpperCase()}'),
        findsOneWidget,
      );
      expect(find.text('Plan dinner'), findsOneWidget);
      expect(find.byTooltip('Change meal'), findsNothing);

      await search(tester, 'rajma');
      await tester.tap(find.text('Rajma').first);
      await settle(tester);
      expect(find.text('Add to plate'), findsOneWidget);
      expect(find.text('Log just this'), findsNothing);
      await tester.tap(find.text('Add to plate'));
      await settle(tester);

      await tester.tap(find.text('Quick add'));
      await settle(tester);
      expect(find.text('Log just this'), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Food name'),
        'Salad',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
        '80',
      );
      await tester.tap(find.text('Add to plate'));
      await settle(tester);
      expect(find.text('Plate · 2 items'), findsOneWidget);
      expect(app.core.health.todayFood.value, isEmpty);
    });

    testWidgets('starts as planned; unchanged it leaves without asking', (
      tester,
    ) async {
      await planMeal(tester, saturday, MealType.dinner, [
        PlateItem.of(food('dal_tadka')),
        PlateItem.of(food('rice')),
      ]);
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.dinner),
      );
      expect(find.text('Plate · 2 items'), findsOneWidget);

      await back(tester);
      expect(find.text('Discard these changes?'), findsNothing);
      expect(find.byType(AddFoodScreen), findsNothing);
      expect(await popped, isNull);

      // Changed, it asks, and discarding leaves the plan as it was.
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.dinner),
      );
      await search(tester, 'roti');
      await tester.tap(find.byTooltip('Add Roti'));
      await settle(tester);
      await back(tester);
      expect(find.text('Discard these changes?'), findsOneWidget);
      expect(find.text('The plan stays as it was.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(find.byType(AddFoodScreen), findsOneWidget);
      await back(tester);
      await tester.tap(find.text('Discard'));
      await settle(tester);
      expect(find.byType(AddFoodScreen), findsNothing);
      expect(plannedIds(saturday, MealType.dinner), ['dal_tadka', 'rice']);
    });

    testWidgets('saves to the weekly plan and pops with true', (tester) async {
      // Breakfast is planned too: the day bar counts it with this plate.
      await planMeal(tester, saturday, MealType.breakfast, [
        PlateItem.of(food('poha')),
      ]);
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.dinner),
      );
      await search(tester, 'rajma');
      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);
      await tester.tap(find.text('Review'));
      await settle(tester);

      expect(find.byType(PlateReviewScreen), findsOneWidget);
      expect(find.text('Plan dinner'), findsOneWidget);
      expect(find.text('Save as my meal'), findsNothing);
      expect(find.text('Planned for the day'), findsOneWidget);
      // 160 kcal of poha + 119 of rajma; fibre 1.5 + 5.5 g.
      expect(find.text('279 / 2,000 kcal'), findsOneWidget);
      expect(find.text('7 / 30 g'), findsOneWidget);
      expect(chip(tester, 'Every Saturday').selected, isTrue);
      expect(chip(tester, 'Only ${shortDate(saturday)}').selected, isFalse);

      await tester.tap(find.text('Save to plan · 119 kcal'));
      await settle(tester);
      expect(await popped, isTrue);
      expect(find.byType(PlateReviewScreen), findsNothing);
      expect(find.byType(AddFoodScreen), findsNothing);

      expect(plannedIds(saturday, MealType.dinner), ['rajma']);
      expect(plannedIds(saturday.addDays(7), MealType.dinner), ['rajma']);
      // Nothing logged, no XP.
      expect(app.core.health.todayFood.value, isEmpty);
      expect(app.core.totalXp, 0);
    });

    testWidgets('a day with its own change saves for that day only', (
      tester,
    ) async {
      await planMeal(tester, saturday, MealType.dinner, [
        PlateItem.of(food('dal_tadka')),
      ]);
      await planMeal(tester, saturday, MealType.dinner, [
        PlateItem.of(food('khichdi')),
      ], scope: MealPlanScope.thisDay);
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.dinner),
      );
      await search(tester, 'raita');
      await tester.tap(find.byTooltip('Add Raita'));
      await settle(tester);
      await tester.tap(find.text('Review'));
      await settle(tester);

      final only = 'Only ${shortDate(saturday)}';
      expect(chip(tester, only).selected, isTrue);
      expect(chip(tester, 'Every Saturday').selected, isFalse);
      await tester.tap(find.textContaining('Save to plan'));
      await settle(tester);
      expect(await popped, isTrue);

      expect(plannedIds(saturday, MealType.dinner), ['khichdi', 'raita']);
      expect(plannedIds(saturday.addDays(7), MealType.dinner), ['dal_tadka']);
    });

    testWidgets('the scope can be switched to every week', (tester) async {
      await planMeal(tester, saturday, MealType.lunch, [
        PlateItem.of(food('rajma_chawal')),
      ], scope: MealPlanScope.thisDay);
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.lunch),
      );
      await tester.tap(find.text('Review'));
      await settle(tester);
      await tester.tap(find.text('Every Saturday'));
      await settle(tester);
      expect(chip(tester, 'Every Saturday').selected, isTrue);
      await tester.tap(find.textContaining('Save to plan'));
      await settle(tester);
      expect(await popped, isTrue);
      expect(plannedIds(saturday, MealType.lunch), ['rajma_chawal']);
      expect(plannedIds(saturday.addDays(7), MealType.lunch), ['rajma_chawal']);
    });

    testWidgets('a past day is not saved, calmly', (tester) async {
      final yesterday = today.addDays(-1);
      await open(
        tester,
        AddFoodScreen.plan(date: yesterday, meal: MealType.dinner),
      );
      await search(tester, 'rajma');
      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);
      await tester.tap(find.text('Review'));
      await settle(tester);
      await tester.tap(find.textContaining('Save to plan'));
      await settle(tester);
      expect(find.text("Past days can't be changed."), findsOneWidget);
      expect(find.byType(PlateReviewScreen), findsOneWidget);
      expect(mealPlan().dayPlan(yesterday).meals, isEmpty);
    });

    testWidgets('an empty plate cannot be saved', (tester) async {
      await planMeal(tester, saturday, MealType.dinner, [
        PlateItem.of(food('rajma')),
      ]);
      await open(
        tester,
        AddFoodScreen.plan(date: saturday, meal: MealType.dinner),
      );
      await tester.tap(find.text('Review'));
      await settle(tester);
      await tester.tap(find.byTooltip('Remove Rajma'));
      await settle(tester);
      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save to plan · 0 kcal'),
      );
      expect(save.onPressed, isNull);
    });
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';
    testWidgets('planning fits a small phone in $name', (tester) async {
      await planMeal(tester, today.addDays(5), MealType.breakfast, [
        PlateItem.of(food('masala_dosa')),
        PlateItem.of(food('coconut_chutney')),
        PlateItem.of(food('filter_coffee')),
      ], scope: MealPlanScope.thisDay);
      usePhone(tester);
      // Wednesday: the longest weekday name.
      await open(
        tester,
        AddFoodScreen.plan(date: today.addDays(5), meal: MealType.breakfast),
        themeMode: mode,
      );
      Future<void> checked() async {
        await settle(tester);
        expect(tester.takeException(), isNull);
        for (final b in tester.widgetList<IconButton>(
          find.byType(IconButton),
        )) {
          expect(b.tooltip, isNotEmpty, reason: '$b has no tooltip');
        }
      }

      await checked();
      expect(find.text('Plan breakfast'), findsOneWidget);
      expect(find.text('Plate · 3 items'), findsOneWidget);
      await search(tester, 'rajma');
      await checked();
      await tester.tap(find.text('Rajma').first);
      await checked();
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await checked();

      await tester.tap(find.text('Review'));
      await checked();
      await tester.drag(
        find
            .descendant(
              of: find.byType(PlateReviewScreen),
              matching: find.byType(Scrollable),
            )
            .first,
        const Offset(0, -600),
      );
      await checked();
      expect(find.text('Every Wednesday'), findsOneWidget);
      expect(chip(tester, 'Only ').selected, isTrue);
      expect(find.textContaining('Save to plan'), findsOneWidget);
    });
  }
}
