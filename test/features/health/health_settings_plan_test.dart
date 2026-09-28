import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_reminder_scheduler.dart';
import 'package:leveling_solo/features/health/ui/food/food_widgets.dart';

import '../../support/app_harness.dart';
import '../../support/harness.dart';

/// Notifications where they can't be shown (the web).
class _NoNotifications extends FakeNotifications {
  @override
  bool get isSupported => false;
}

void main() {
  late AppHarness app;

  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  MealReminderScheduler reminders() => app.core.mealReminders;

  Finder list() => find.byType(Scrollable).first;

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 150, scrollable: list());
    await settle(tester);
  }

  HealthChoiceChip chip(WidgetTester tester, String label) => tester.widget(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(HealthChoiceChip),
    ),
  );

  /// The switch on the row that shows [text].
  Finder switchBy(String text) => find.descendant(
    of: find.ancestor(of: find.text(text), matching: find.byType(Row)).first,
    matching: find.byType(Switch),
  );

  Finder masterSwitch() => find.descendant(
    of: find
        .ancestor(
          of: find.text('Remind me at meal times'),
          matching: find.byType(MergeSemantics),
        )
        .first,
    matching: find.byType(Switch),
  );

  /// Lets snack bars time out so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
  }

  testWidgets('the diet applies as soon as it is picked', (tester) async {
    await pumpApp(tester, location: Routes.healthSettings);
    await scrollTo(tester, find.text('Vegetarian'));
    expect(find.text('DIET'), findsOneWidget);
    expect(
      find.text(
        "Hides library foods that don't fit. You can still show all while "
        'searching.',
      ),
      findsOneWidget,
    );
    expect(chip(tester, 'Everything').selected, isTrue);

    await tester.tap(find.text('Vegetarian'));
    await settle(tester);
    expect(app.core.mealPlan.diet.value, FoodDiet.veg);
    expect(chip(tester, 'Vegetarian').selected, isTrue);
    expect(chip(tester, 'Everything').selected, isFalse);
    expect(
      await tester.runAsync(
        () => app.core.kv.readString(StorageKeys.healthDiet),
      ),
      'veg',
    );

    await tester.tap(find.text('Eggetarian'));
    await settle(tester);
    expect(app.core.mealPlan.diet.value, FoodDiet.egg);

    await tester.tap(find.text('Everything'));
    await settle(tester);
    expect(app.core.mealPlan.diet.value, isNull);
    // Nothing else changed: the targets still wait for their button.
    expect(find.text('Save targets'), findsOneWidget);
  });

  testWidgets('non-veg reads as "Everything"', (tester) async {
    await tester.runAsync(() => app.core.mealPlan.setDiet(FoodDiet.nonveg));
    await pumpApp(tester, location: Routes.healthSettings);
    await scrollTo(tester, find.text('Everything'));
    expect(chip(tester, 'Everything').selected, isTrue);
  });

  testWidgets('reminders stay off when notifications are not allowed', (
    tester,
  ) async {
    app.core.notifications.enabled = false;
    await pumpApp(tester, location: Routes.healthSettings);
    await scrollTo(tester, find.text('Remind me at meal times'));
    expect(
      find.text('Only when that meal is planned and not logged yet.'),
      findsOneWidget,
    );
    expect(tester.widget<Switch>(masterSwitch()).value, isFalse);
    expect(find.text('Breakfast'), findsNothing);

    // Asked first; "Not now" leaves it off.
    await tester.tap(masterSwitch());
    await settle(tester);
    expect(find.text('Allow reminders?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await settle(tester);
    expect(reminders().enabled.value, isFalse);

    // Allowed in the app but not by the system: still off.
    await tester.tap(masterSwitch());
    await settle(tester);
    await tester.tap(find.text('Allow'));
    await settle(tester);
    expect(reminders().enabled.value, isFalse);
    expect(tester.widget<Switch>(masterSwitch()).value, isFalse);
    expect(
      find.text(
        'Notifications are off. You can turn them on in system settings.',
      ),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('with permission, each meal has a time or is off', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, location: Routes.healthSettings);
    await scrollTo(tester, find.text('Remind me at meal times'));
    await tester.tap(masterSwitch());
    await settle(tester);
    expect(find.text('Allow reminders?'), findsNothing);
    expect(reminders().enabled.value, isTrue);

    await scrollTo(tester, find.text('Dinner'));
    expect(find.text('8:30 AM'), findsOneWidget);
    expect(find.text('1:00 PM'), findsOneWidget);
    expect(find.text('8:00 PM'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(tester.widget<Switch>(switchBy('Snack')).value, isFalse);

    // Snack on: a mid-afternoon default.
    await tester.tap(switchBy('Snack'));
    await settle(tester);
    expect(reminders().times.value[MealType.snack], 16 * 60 + 30);
    expect(find.text('4:30 PM'), findsOneWidget);

    // Breakfast off and on again keeps its time.
    await tester.tap(switchBy('Breakfast'));
    await settle(tester);
    expect(reminders().times.value[MealType.breakfast], isNull);
    expect(find.text('8:30 AM'), findsNothing);
    await tester.tap(switchBy('Breakfast'));
    await settle(tester);
    expect(reminders().times.value[MealType.breakfast], 8 * 60 + 30);

    // A new time from the picker.
    await tester.tap(find.text('8:30 AM'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await settle(tester);
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '9');
    await tester.enterText(fields.at(1), '15');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(reminders().times.value[MealType.breakfast], 9 * 60 + 15);
    expect(find.text('9:15 AM'), findsOneWidget);

    // Turning reminders off hides the meals.
    await tester.tap(masterSwitch());
    await settle(tester);
    expect(reminders().enabled.value, isFalse);
    expect(find.text('9:15 AM'), findsNothing);
  });

  testWidgets('no reminders where they cannot be shown', (tester) async {
    final h = app.core;
    JustDi.unregister<MealReminderScheduler>();
    JustDi.registerSingleton<MealReminderScheduler>(
      MealReminderScheduler(
        plan: h.mealPlan,
        health: h.health,
        notifications: _NoNotifications(),
        kv: h.kv,
        clock: h.clock,
      ),
    );
    await pumpApp(tester, location: Routes.healthSettings);
    await scrollTo(tester, find.text('Vegetarian'));
    await tester.drag(list(), const Offset(0, -600));
    await settle(tester);
    expect(find.text('MEAL REMINDERS'), findsNothing);
    expect(find.text('Remind me at meal times'), findsNothing);
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';
    testWidgets('diet and reminders fit a small phone in $name', (
      tester,
    ) async {
      await tester.runAsync(() => reminders().setEnabled(true));
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, location: Routes.healthSettings, themeMode: mode);
      for (var i = 0; i < 8; i++) {
        await tester.drag(list(), const Offset(0, -300));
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
