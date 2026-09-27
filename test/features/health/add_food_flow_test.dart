import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/food/custom_food_editor_screen.dart';
import 'package:leveling_solo/features/health/ui/food/food_widgets.dart';
import 'package:leveling_solo/features/health/ui/food/plate_review_screen.dart';
import 'package:leveling_solo/features/health/ui/health_screen.dart';

import '../../support/app_harness.dart';

void main() {
  late AppHarness app;

  // 09:00 on a Friday: breakfast time, nothing logged yet.
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;

  Finder searchField() => find.descendant(
    of: find.byType(AddFoodScreen),
    matching: find.byType(TextField),
  );

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(searchField(), query);
    await settle(tester);
  }

  /// Lets a "+" button's tick go back to "+".
  Future<void> waitForTicks(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
  }

  /// The chip whose label starts with [label] ("Large  140 g").
  HealthChoiceChip chip(WidgetTester tester, String label) => tester.widget(
    find.ancestor(
      of: find.textContaining(RegExp('^$label')),
      matching: find.byType(HealthChoiceChip),
    ),
  );

  group('search', () {
    testWidgets('+ puts the usual amount on the plate', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      expect(find.text('BREAKFAST · TODAY'), findsOneWidget);
      expect(find.text('MY MEALS'), findsOneWidget);
      expect(find.text('Save a plate'), findsOneWidget);
      expect(find.textContaining('LIBRARY · '), findsOneWidget);

      await search(tester, 'rajma');
      expect(
        find.text('100 g · 119 kcal · 6.5 g protein · 5.5 g fibre'),
        findsOneWidget,
      );
      expect(find.textContaining('Plate ·'), findsNothing);

      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);
      expect(find.byTooltip('Added Rajma'), findsOneWidget);
      expect(
        find.text('119 kcal · 6.5 g protein · 5.5 g fibre'),
        findsOneWidget,
      );

      // The same food again joins the item already on the plate.
      await waitForTicks(tester);
      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);
      expect(find.text('238 kcal · 13 g protein · 11 g fibre'), findsOneWidget);
    });

    testWidgets('filters by shelf and finds Hindi aliases', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);

      await tester.tap(find.text('Dals'));
      await settle(tester);
      final dals = app.core.foods.catalog.value.inCategory(FoodCategory.dals);
      expect(find.text('LIBRARY · ${dals.length} FOODS'), findsOneWidget);
      expect(find.text('MY MEALS'), findsNothing);

      await tester.tap(find.text('All'));
      await search(tester, 'राजमा');
      expect(find.byTooltip('Add Rajma'), findsOneWidget);

      await search(tester, 'zzqx');
      expect(find.text('No matches for “zzqx”'), findsOneWidget);
      expect(find.text('Create a food'), findsOneWidget);
    });

    testWidgets('the meal comes from ?meal= and can be changed', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.foodNewFor('dinner'));
      expect(find.text('DINNER · TODAY'), findsOneWidget);

      await tester.tap(find.byTooltip('Change meal'));
      await settle(tester);
      await tester.tap(find.text('Lunch').last);
      await settle(tester);
      expect(find.text('LUNCH · TODAY'), findsOneWidget);
    });
  });

  group('amount sheet', () {
    testWidgets('sizes and the stepper update the values live', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'aloo paratha');
      await tester.tap(find.text('Aloo paratha'));
      await settle(tester);

      // 249 kcal per 100 g; medium (110 g) is the default size.
      expect(find.text('BREAKFAST'), findsOneWidget);
      expect(find.textContaining('Per 100 g: 249 kcal'), findsOneWidget);
      expect(chip(tester, 'Medium').selected, isTrue);
      expect(find.text('274'), findsOneWidget);

      await tester.tap(find.textContaining(RegExp('^Large')));
      await settle(tester);
      expect(chip(tester, 'Large').selected, isTrue);
      expect(find.text('349'), findsOneWidget, reason: '140 g');

      await tester.tap(find.byTooltip('Increase by ½ large'));
      await settle(tester);
      expect(find.text('1½'), findsOneWidget);
      expect(find.text('large'), findsOneWidget);
      expect(find.text('210'), findsOneWidget, reason: 'the grams field');
      expect(find.text('523'), findsOneWidget, reason: '210 g');

      await tester.tap(find.text('Add to plate'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);
      expect(find.textContaining('523 kcal'), findsOneWidget);
    });

    testWidgets('typing grams measures the food in grams', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'aloo paratha');
      await tester.tap(find.text('Aloo paratha'));
      await settle(tester);

      final grams = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(grams, '250');
      await settle(tester);
      expect(chip(tester, 'Grams').selected, isTrue);
      expect(chip(tester, 'Medium').selected, isFalse);
      expect(find.text('623'), findsOneWidget, reason: '2.5 × 249 kcal');

      // No amount, no adding.
      await tester.enterText(grams, '');
      await settle(tester);
      final add = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Add to plate'),
      );
      expect(add.onPressed, isNull);

      // A size puts the stepper back in pieces.
      await tester.tap(find.textContaining(RegExp('^Small')));
      await settle(tester);
      expect(find.text('80'), findsOneWidget);
    });

    testWidgets('"Log just this" logs one food as a meal', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'poha');
      await tester.tap(find.text('Poha').first);
      await settle(tester);
      await tester.tap(find.text('Log just this'));
      await settle(tester);

      final entry = app.core.health.todayFood.value.single;
      expect(entry.name, 'Poha');
      expect(entry.foodId, 'poha');
      expect(entry.grams, 100);
      expect(entry.calories, 160);
      expect(entry.mealType, MealType.breakfast);
      expect(app.core.health.mealsToday, 1);
      expect(find.byType(AddFoodScreen), findsNothing);
      expect(find.text('Breakfast logged · 160 kcal'), findsOneWidget);
    });
  });

  group('plate', () {
    testWidgets('logs every item as one meal, with Undo', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'rajma');
      await tester.tap(find.text('Rajma').first);
      await settle(tester);
      await tester.tap(find.textContaining(RegExp('^Katori')));
      await settle(tester);
      await tester.tap(find.text('Add to plate'));
      await settle(tester);
      await search(tester, 'roti');
      await tester.tap(find.byTooltip('Add Roti'));
      await settle(tester);
      expect(find.text('Plate · 2 items'), findsOneWidget);

      await tester.tap(find.text('Review'));
      await settle(tester);
      expect(find.byType(PlateReviewScreen), findsOneWidget);
      expect(find.text('1 katori · 150 g · 179 kcal'), findsOneWidget);
      expect(find.text('Values are estimates'), findsOneWidget);
      // 179 + 103 kcal against 2,000; fibre 8.3 + 2.8 g against 30.
      expect(find.text('282 / 2,000 kcal'), findsOneWidget);
      expect(find.text('11 / 30 g'), findsOneWidget);

      await tester.tap(find.text('Dinner'));
      await settle(tester);
      await tester.tap(find.text('Log meal · 282 kcal'));
      await settle(tester);

      final health = app.core.health;
      final meal = health.todayMeals.value.single;
      expect(meal.mealType, MealType.dinner);
      expect(meal.entries.map((e) => e.name), ['Rajma', 'Roti']);
      expect(meal.entries.map((e) => e.mealId).toSet(), {meal.mealId});
      expect(meal.entries.first.unit, 'katori');
      expect(meal.entries.last.unit, 'medium');
      expect(app.core.totalXp, 5, reason: 'one meal is one food log');

      expect(find.byType(AddFoodScreen), findsNothing);
      expect(find.byType(HealthScreen), findsOneWidget);
      expect(find.text('Dinner logged · 282 kcal'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(health.todayFood.value, isEmpty);
      expect(app.core.totalXp, 0);
    });

    testWidgets('items can be changed or removed on the review', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'roti');
      await tester.tap(find.byTooltip('Add Roti'));
      await search(tester, 'dal fry');
      await tester.tap(find.byTooltip('Add Dal fry'));
      await settle(tester);
      await tester.tap(find.text('Review'));
      await settle(tester);

      await tester.tap(find.bySemanticsLabel('Change amount of Roti'));
      await settle(tester);
      await tester.tap(find.byTooltip('Increase by ½ medium'));
      await settle(tester);
      await tester.tap(find.text('Update'));
      await settle(tester);
      expect(find.text('1½ medium'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove Dal fry'));
      await settle(tester);
      expect(find.text('Dal fry'), findsNothing);

      // Back to search: the plate is still there.
      await tester.tap(find.text('Add more food'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);
    });

    testWidgets('saves the plate as my meal, to add again in one tap', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'rajma');
      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);
      await tester.tap(find.text('Review'));
      await settle(tester);

      await tester.tap(find.text('Save as my meal'));
      await settle(tester);
      expect(find.text('My breakfast'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Meal name'),
        'Rajma bowl',
      );
      await tester.tap(find.textContaining('Log meal'));
      await settle(tester);
      final saved = app.core.health.savedMeals.value.single;
      expect(saved.name, 'Rajma bowl');
      expect(saved.items.single.foodId, 'rajma');

      await pumpApp(tester, location: Routes.foodNew);
      expect(find.text('Rajma bowl'), findsOneWidget);
      expect(find.text('1 item · 119 kcal'), findsOneWidget);
      await tester.tap(
        find.bySemanticsLabel('Add all of Rajma bowl to the plate'),
      );
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);

      // Deleting a saved meal can be undone.
      await tester.tap(find.byTooltip('Options for Rajma bowl'));
      await settle(tester);
      await tester.tap(find.text('Delete saved meal'));
      await settle(tester);
      expect(app.core.health.savedMeals.value, isEmpty);
      expect(find.text('Deleted Rajma bowl'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(app.core.health.savedMeals.value, hasLength(1));
    });

    testWidgets('leaving with food on the plate asks first', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'rajma');
      await tester.tap(find.byTooltip('Add Rajma'));
      await settle(tester);

      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(find.text('Discard this plate?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(find.byType(AddFoodScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      await tester.tap(find.text('Discard'));
      await settle(tester);
      expect(find.byType(AddFoodScreen), findsNothing);
      expect(app.core.health.todayFood.value, isEmpty);
    });
  });

  group('quick add', () {
    testWidgets('logs typed-in values', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      await tester.tap(find.text('Quick add'));
      await settle(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Food name'),
        'Street momos',
      );
      await tester.tap(find.text('Add to plate'));
      await settle(tester);
      expect(find.text('Enter the calories'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
        '350',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Protein (g)'),
        '12',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Fibre (g)'),
        '3',
      );
      await tester.tap(find.text('Add to plate'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);

      await tester.tap(find.text('Review'));
      await settle(tester);
      await tester.tap(find.text('Log meal · 350 kcal'));
      await settle(tester);

      final entry = app.core.health.todayFood.value.single;
      expect(entry.name, 'Street momos');
      expect(entry.calories, 350);
      expect(entry.protein, 12);
      expect(entry.fiber, 3);
      expect(entry.isQuick, isTrue);
    });
  });

  group('my foods', () {
    testWidgets('a created food opens to log and turns up in search', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'ragi cookie');
      await tester.tap(find.text('Create a food'));
      await settle(tester);
      expect(find.byType(CustomFoodEditorScreen), findsOneWidget);
      expect(find.text('ragi cookie'), findsOneWidget, reason: 'preset name');

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
        '1200',
      );
      await tester.tap(find.text('Save food'));
      await settle(tester);
      expect(find.text('At most 900'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
        '450',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Protein (g)'),
        '8,5',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'One piece weighs (optional)'),
        '12',
      );
      await tester.tap(find.text('Save food'));
      await settle(tester);

      // Back on search with the new food's amount sheet: 1 piece of 12 g.
      final created = app.core.health.customFoods.value.single;
      expect(created.name, 'ragi cookie');
      expect(created.per100.protein, 8.5);
      expect(find.text('MY FOOD'), findsOneWidget);
      expect(chip(tester, 'Piece').selected, isTrue);
      expect(find.text('54'), findsOneWidget, reason: '12 g × 4.5 kcal');
      await tester.tap(find.text('Add to plate'));
      await settle(tester);
      expect(find.text('Plate · 1 item'), findsOneWidget);

      await search(tester, 'ragi');
      expect(
        find.textContaining('Yours · 1 piece (12 g)', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Clear search'));
      await tester.tap(find.text('My foods'));
      await settle(tester);
      expect(find.text('MY FOODS'), findsOneWidget);
      expect(find.byTooltip('Add ragi cookie'), findsOneWidget);
    });

    testWidgets('a created food can be edited and deleted with Undo', (
      tester,
    ) async {
      final health = app.core.health;
      await tester.runAsync(
        () => health.saveCustomFood(
          name: 'Ragi cookie',
          per100: const Nutrients(kcal: 450, protein: 8),
        ),
      );
      final id = health.customFoods.value.single.id;
      await pumpApp(tester, location: Routes.customFood(id));
      expect(find.text('Edit food'), findsOneWidget);
      expect(find.text('450'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete'));
      await settle(tester);
      expect(health.customFoods.value, isEmpty);
      expect(find.text('Deleted Ragi cookie'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(health.customFoods.value.single.name, 'Ragi cookie');
    });
  });

  testWidgets('recent foods come back at their last amount', (tester) async {
    await tester.runAsync(
      () => app.core.health.logPlate([
        PlateItem.of(
          food('rajma'),
          unit: food('rajma').unit(FoodUnitKind.bowl),
          qty: 1,
        ),
      ], mealType: MealType.lunch),
    );
    await pumpApp(tester, location: Routes.foodNew);
    expect(find.text('RECENT'), findsOneWidget);
    expect(find.textContaining('1 bowl (250 g) · 298 kcal'), findsOneWidget);

    await tester.tap(find.byTooltip('Add Rajma').first);
    await settle(tester);
    expect(find.text('298 kcal · 16 g protein · 14 g fibre'), findsOneWidget);
  });
}
