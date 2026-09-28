import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/app/theme/app_tokens.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/activity_log_editor_screen.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/food/custom_food_editor_screen.dart';
import 'package:leveling_solo/features/health/ui/food/food_amount_sheet.dart';
import 'package:leveling_solo/features/health/ui/food/plate_review_screen.dart';
import 'package:leveling_solo/features/health/ui/food/quick_add_sheet.dart';
import 'package:leveling_solo/features/health/ui/health_screen.dart';
import 'package:leveling_solo/features/health/ui/health_settings_screen.dart';
import 'package:leveling_solo/features/health/ui/widgets/health_widgets.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';
import 'package:leveling_solo/shared/widgets/xp_bar.dart';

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

/// Every icon-only button explains itself.
void expectIconButtonsHaveTooltips(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotNull, reason: '$button has no tooltip');
    expect(button.tooltip, isNotEmpty);
  }
}

/// The page's vertical list (not a text field's or a chip row's).
Finder verticalList() => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

/// Scrolls the page's main list to the end, checking each step.
Future<void> scrollThrough(WidgetTester tester) async {
  final list = verticalList();
  for (var i = 0; i < 6; i++) {
    await tester.drag(list, const Offset(0, -400));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expectIconButtonsHaveTooltips(tester);
  }
}

void main() {
  late AppHarness app;

  setUp(() async {
    app = await AppHarness.create();
    final health = app.core.health;
    await health.addFood(
      name: 'Oats',
      calories: 150,
      protein: 5,
      carbs: 27,
      fat: 3,
      mealType: MealType.breakfast,
    );
    await health.addFood(
      name: 'Chicken breast',
      calories: 165,
      protein: 31,
      mealType: MealType.lunch,
    );
    await health.logActivity(
      type: ActivityType.running,
      title: 'Morning park loop around the lake and back again',
      durationMinutes: 25,
      intensity: Intensity.vigorous,
    );
  });
  tearDown(AppHarness.reset);

  final pages = <String, Type>{
    Routes.health: HealthScreen,
    Routes.foodNew: AddFoodScreen,
    Routes.customFoodNew(): CustomFoodEditorScreen,
    Routes.activityNew: ActivityLogEditorScreen,
    Routes.healthSettings: HealthSettingsScreen,
  };

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';
    for (final page in pages.entries) {
      testWidgets('${page.key} renders on a small phone in $name', (
        tester,
      ) async {
        usePhone(tester);
        await pumpApp(tester, location: page.key, themeMode: mode);

        expect(find.byType(page.value), findsOneWidget);
        expect(tester.takeException(), isNull);
        expectIconButtonsHaveTooltips(tester);
        await scrollThrough(tester);
      });
    }
  }

  group('health screen', () {
    testWidgets('shows calories left, meals by type and sessions', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.health);

      expect(find.text('1,685 kcal left'), findsOneWidget);
      // The list builds lazily: bring the meals into view first.
      await tester.scrollUntilVisible(
        find.text('Breakfast'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Breakfast'), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Oats'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Morning park loop around the lake and back again'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('has a character-card header, HUD bar and area tiles', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.health);
      final t = AppTokens.night;

      // Today's date as a HUD label in the health colour.
      final date = find.text('FRIDAY, SEPTEMBER 25');
      expect(date, findsOneWidget);
      expect(tester.widget<Text>(date).style?.color, t.areaHealth);

      // Calories on a 10-segment HUD bar in the health colour.
      final calories = tester.widget<XpBar>(
        find.byWidgetPredicate(
          (w) => w is XpBar && w.semanticsLabel == 'Calories',
        ),
      );
      expect(calories.segments, 10);
      expect(calories.color, t.areaHealth);

      // Each meal is a tile led by its icon in the health colour.
      final breakfast = tester.widget<AreaIconTile>(
        find.ancestor(
          of: find.byIcon(MealType.breakfast.icon),
          matching: find.byType(AreaIconTile),
        ),
      );
      expect(breakfast.color, t.areaHealth);
      expect(
        find.ancestor(of: find.text('Oats'), matching: find.byType(GameTile)),
        findsOneWidget,
      );

      // Sessions take their intensity's colour.
      await tester.scrollUntilVisible(
        find.byIcon(ActivityType.running.icon),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final session = tester.widget<AreaIconTile>(
        find.ancestor(
          of: find.byIcon(ActivityType.running.icon),
          matching: find.byType(AreaIconTile),
        ),
      );
      expect(session.color, Intensity.vigorous.colorIn(t));
    });

    testWidgets('the targets button is a 44 px target that opens settings', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.health);

      final button = find.byTooltip('Health settings');
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(button);
      await settle(tester);
      expect(find.byType(HealthSettingsScreen), findsOneWidget);
    });

    testWidgets('an empty day invites to log food and activity', (
      tester,
    ) async {
      final health = app.core.health;
      await tester.runAsync(() async {
        for (final entry in [...health.todayFood.value]) {
          await health.deleteFood(entry);
        }
        for (final log in [...health.recentActivities.value]) {
          await health.deleteActivity(log);
        }
      });
      usePhone(tester);
      await pumpApp(tester, location: Routes.health);

      final list = find.byType(Scrollable).first;
      final food = find.widgetWithText(
        HealthInviteTile,
        'No food logged yet today.',
      );
      final activity = find.widgetWithText(
        HealthInviteTile,
        'No activity sessions logged yet.',
      );
      await tester.scrollUntilVisible(activity, 200, scrollable: list);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(food, -200, scrollable: list);
      await settle(tester);
      expect(
        tester
            .widget<GameTile>(
              find.descendant(of: food, matching: find.byType(GameTile)),
            )
            .state,
        GameTileState.invite,
      );

      await tester.tap(food);
      await settle(tester);
      expect(find.byType(AddFoodScreen), findsOneWidget);
    });

    testWidgets('says how far over the target once above it', (tester) async {
      await tester.runAsync(
        () => app.core.health.setTargets(calories: 300, protein: 100),
      );
      await pumpApp(tester, location: Routes.health);

      expect(find.text('15 kcal over'), findsOneWidget);
      expect(find.textContaining('kcal left'), findsNothing);
    });

    testWidgets('deleting a meal can be undone', (tester) async {
      await pumpApp(tester, location: Routes.health);
      final health = app.core.health;
      expect(app.core.totalXp, greaterThan(0));
      final xpBefore = app.core.totalXp;

      await tester.ensureVisible(find.byTooltip('Delete Oats'));
      await settle(tester);
      await tester.tap(find.byTooltip('Delete Oats'));
      await settle(tester);

      expect(health.todayFood.value.map((f) => f.name), ['Chicken breast']);
      expect(app.core.totalXp, xpBefore - 5);
      expect(find.text('Removed Oats'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await settle(tester);

      expect(health.todayFood.value, hasLength(2));
      expect(app.core.totalXp, xpBefore);
      expect(find.text('Oats'), findsOneWidget);
    });
  });

  group('logged meals', () {
    FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;

    Future<void> logDinner(WidgetTester tester) => tester.runAsync(
      () => app.core.health.logPlate([
        PlateItem.of(
          food('rajma'),
          unit: food('rajma').unit(FoodUnitKind.katori),
          qty: 1,
        ),
        PlateItem.of(food('roti'), qty: 2),
      ], mealType: MealType.dinner),
    );

    testWidgets('shows each meal with its totals and items', (tester) async {
      await logDinner(tester);
      await pumpApp(tester, location: Routes.health);

      await tester.scrollUntilVisible(
        find.text('Rajma'),
        200,
        scrollable: verticalList(),
      );
      await settle(tester);
      expect(find.text('Dinner'), findsOneWidget);
      // Stored values: 179 + 206 kcal, 10 + 7 g protein, 8 + 6 g fibre.
      expect(find.text('385 kcal · 17 g protein · 14 g fibre'), findsOneWidget);
      expect(find.text('1 katori · 179 kcal'), findsOneWidget);
      expect(find.text('2 medium · 206 kcal'), findsOneWidget);
      // A typed-in entry shows its protein instead of an amount.
      expect(find.text('150 kcal · 5 g protein'), findsOneWidget);
    });

    testWidgets('tapping an item changes its amount', (tester) async {
      await logDinner(tester);
      await pumpApp(tester, location: Routes.health);
      final health = app.core.health;
      final before = health.todayFood.value.firstWhere(
        (e) => e.name == 'Rajma',
      );

      await tester.scrollUntilVisible(
        find.text('Rajma'),
        200,
        scrollable: verticalList(),
      );
      await settle(tester);
      await tester.tap(find.text('Rajma'));
      await settle(tester);
      expect(find.byType(FoodAmountSheet), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.byTooltip('Increase by ½ katori'));
      await settle(tester);
      await tester.tap(find.text('Save'));
      await settle(tester);

      final after = health.todayFood.value.firstWhere((e) => e.name == 'Rajma');
      expect(after.uid, before.uid);
      expect(after.mealId, before.mealId);
      expect(after.qty, 1.5);
      expect(after.grams, 225);
      expect(after.calories, 268);
      expect(find.text('1½ katoris · 268 kcal'), findsOneWidget);
    });

    testWidgets('a typed-in item reopens with its values', (tester) async {
      await pumpApp(tester, location: Routes.health);
      await tester.scrollUntilVisible(
        find.text('Oats'),
        200,
        scrollable: verticalList(),
      );
      await settle(tester);
      await tester.tap(find.text('Oats'));
      await settle(tester);
      expect(find.byType(QuickAddSheet), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
        '180',
      );
      await tester.tap(find.text('Save'));
      await settle(tester);
      final oats = app.core.health.todayFood.value.firstWhere(
        (e) => e.name == 'Oats',
      );
      expect(oats.calories, 180);
      expect(oats.protein, 5);
    });

    testWidgets('a meal moves, saves and deletes from its menu', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.health);
      final health = app.core.health;
      final xpBefore = app.core.totalXp;

      Future<void> menu(String meal, String item) async {
        await tester.ensureVisible(find.byTooltip('Options for $meal'));
        await settle(tester);
        await tester.tap(find.byTooltip('Options for $meal'));
        await settle(tester);
        await tester.tap(find.text(item));
        await settle(tester);
      }

      await menu('Lunch', 'Move to Dinner');
      expect(
        health.todayFood.value
            .singleWhere((e) => e.name == 'Chicken breast')
            .mealType,
        MealType.dinner,
      );

      await menu('Dinner', 'Save as my meal');
      expect(find.text('My dinner'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await settle(tester);
      expect(health.savedMeals.value.single.name, 'My dinner');
      expect(find.text('Saved as My dinner'), findsOneWidget);

      await menu('Breakfast', 'Delete meal');
      expect(health.todayFood.value.map((f) => f.name), ['Chicken breast']);
      expect(app.core.totalXp, xpBefore - 5);
      expect(find.text('Removed Breakfast'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(health.todayFood.value, hasLength(2));
      expect(app.core.totalXp, xpBefore);
    });
  });

  group('add food', () {
    testWidgets('defaults the meal to the time of day', (tester) async {
      app.core.clock.value = DateTime(2026, 9, 25, 19, 30);
      await pumpApp(tester, location: Routes.foodNew);
      expect(find.text('DINNER · TODAY'), findsOneWidget);
    });

    testWidgets('lists recent foods first', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);
      expect(find.text('RECENT'), findsOneWidget);
      expect(find.text('Oats'), findsOneWidget);
      expect(find.text('Chicken breast'), findsOneWidget);
    });

    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      final name = mode == ThemeMode.dark ? 'Night' : 'Day';
      testWidgets('the whole flow fits a small phone in $name', (tester) async {
        await tester.runAsync(
          () => app.core.health.saveMeal('My usual breakfast', [
            PlateItem.quick(
              name: 'Oats',
              nutrients: const Nutrients(kcal: 150),
            ),
          ]),
        );
        usePhone(tester);
        await pumpApp(tester, location: Routes.foodNew, themeMode: mode);
        expectIconButtonsHaveTooltips(tester);

        Future<void> checked() async {
          await settle(tester);
          expect(tester.takeException(), isNull);
          expectIconButtonsHaveTooltips(tester);
        }

        Future<void> search(String query) async {
          await tester.enterText(
            find.descendant(
              of: find.byType(AddFoodScreen),
              matching: find.byType(TextField),
            ),
            query,
          );
          await checked();
        }

        for (final (query, food) in [
          ('rajma', 'Rajma'),
          ('aloo paratha', 'Aloo paratha'),
          ('lassi', 'Sweet lassi'),
        ]) {
          await search(query);
          await tester.tap(find.byTooltip('Add $food').first);
          await checked();
        }
        expect(find.text('Plate · 3 items'), findsOneWidget);

        // The amount sheet of a food with sizes and household measures.
        await search('mango');
        await tester.tap(find.text('Mango').first);
        await checked();
        expect(find.byType(FoodAmountSheet), findsOneWidget);
        await tester.drag(find.byType(FoodAmountSheet), const Offset(0, -300));
        await checked();
        Navigator.of(tester.element(find.byType(FoodAmountSheet))).pop();
        await checked();

        await tester.tap(find.text('Quick add'));
        await checked();
        expect(find.byType(QuickAddSheet), findsOneWidget);
        Navigator.of(tester.element(find.byType(QuickAddSheet))).pop();
        await checked();

        // The start page and the whole library scroll without overflow.
        await tester.tap(find.byTooltip('Clear search'));
        await checked();
        await scrollThrough(tester);

        await tester.tap(find.text('Review'));
        await checked();
        expect(find.byType(PlateReviewScreen), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Save as my meal'),
          200,
          scrollable: verticalList(),
        );
        await checked();
        await tester.tap(find.text('Save as my meal'));
        await checked();
        await scrollThrough(tester);
      });
    }
  });

  group('settings', () {
    testWidgets('steppers change targets in exact steps', (tester) async {
      await pumpApp(tester, location: Routes.healthSettings);

      for (final tooltip in [
        'Increase by 50 kcal',
        'Increase by 50 kcal',
        'Decrease by 5 g',
      ]) {
        await tester.tap(find.byTooltip(tooltip));
        await settle(tester);
      }
      expect(find.text('2,100 kcal'), findsOneWidget);
      expect(find.text('115 g'), findsOneWidget);

      await tester.tap(find.text('Save targets'));
      await settle(tester);

      expect(app.core.health.calorieTarget.value, 2100);
      expect(app.core.health.proteinTarget.value, 115);
    });

    testWidgets('sets the daily fibre target', (tester) async {
      await pumpApp(tester, location: Routes.healthSettings);
      expect(find.text('Daily fibre'), findsOneWidget);
      expect(find.text('30 g'), findsOneWidget);

      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Increase by 1 g'));
        await settle(tester);
      }
      expect(find.text('32 g'), findsOneWidget);
      await tester.ensureVisible(find.text('Save targets'));
      await tester.tap(find.text('Save targets'));
      await settle(tester);

      expect(app.core.health.fiberTarget.value, 32);
      // The nutrition panel measures fibre against it.
      expect(find.text('FIBRE'), findsOneWidget);
      expect(find.text('0 / 32 g'), findsOneWidget);
    });
  });

  group('activity editor', () {
    testWidgets('logs a session with the stepped duration', (tester) async {
      await pumpApp(tester, location: Routes.activityNew);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byTooltip('Decrease by 5 min'));
        await settle(tester);
      }
      expect(find.text('5 min'), findsWidgets);
      expect(find.byTooltip('Decrease by 5 min'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byIcon(Icons.remove_rounded),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed,
        isNull,
        reason: 'already at the minimum',
      );

      await tester.tap(find.text('Log session'));
      await settle(tester);

      final sessions = app.core.health.todayActivities.value;
      expect(sessions, hasLength(2));
      expect(sessions.where((s) => s.durationMinutes == 5), hasLength(1));
    });
  });
}
