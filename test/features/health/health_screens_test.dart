import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/app/theme/app_tokens.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/activity_log_editor_screen.dart';
import 'package:leveling_solo/features/health/ui/food_entry_editor_screen.dart';
import 'package:leveling_solo/features/health/ui/health_screen.dart';
import 'package:leveling_solo/features/health/ui/health_settings_screen.dart';
import 'package:leveling_solo/features/health/ui/widgets/health_widgets.dart';
import 'package:leveling_solo/shared/widgets/app_choice_chip.dart';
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

/// Scrolls the page's main list to the end, checking each step.
Future<void> scrollThrough(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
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

  const pages = <String, Type>{
    Routes.health: HealthScreen,
    Routes.foodNew: FoodEntryEditorScreen,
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

      final button = find.byTooltip('Daily targets');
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
      expect(find.byType(FoodEntryEditorScreen), findsOneWidget);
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

  group('food editor', () {
    testWidgets('defaults the meal to the time of day', (tester) async {
      app.core.clock.value = DateTime(2026, 9, 25, 19, 30);
      await pumpApp(tester, location: Routes.foodNew);

      bool selected(String meal) => tester
          .widget<AppChoiceChip>(find.widgetWithText(AppChoiceChip, meal))
          .selected;
      expect(selected('Dinner'), isTrue);
      expect(selected('Breakfast'), isFalse);
    });

    testWidgets('lists recent foods first and logs a scaled portion', (
      tester,
    ) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.foodNew);
      final health = app.core.health;

      expect(find.text('RECENT'), findsOneWidget);
      expect(find.text('Oats'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Banana'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Banana'));
      await settle(tester);
      await tester.tap(find.text('Banana'));
      await settle(tester);
      // The pick is lifted as the active tile, with a health-coloured edge.
      final picked = tester.widget<GameTile>(
        find.ancestor(of: find.text('Banana'), matching: find.byType(GameTile)),
      );
      expect(picked.state, GameTileState.active);
      expect(picked.accent, AppTokens.night.areaHealth);
      await tester.tap(find.text('×2'));
      await settle(tester);
      expect(
        find.textContaining('210 kcal · 2g protein', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.text('Add to log'));
      await settle(tester);

      final banana = health.todayFood.value.singleWhere(
        (f) => f.name == 'Banana',
      );
      expect(banana.calories, 210);
      expect(banana.protein, 2);
      expect(banana.carbs, 54);
      expect(banana.fat, 0);
      expect(banana.mealType, MealType.breakfast);
      expect(find.byType(HealthScreen), findsOneWidget);
    });

    testWidgets('asks for a pick before adding', (tester) async {
      await pumpApp(tester, location: Routes.foodNew);

      await tester.tap(find.text('Add to log'));
      await settle(tester);

      expect(find.text('Pick a food or use Manual entry'), findsOneWidget);
      expect(app.core.health.todayFood.value, hasLength(2));
    });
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
