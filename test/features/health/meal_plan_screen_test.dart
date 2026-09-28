import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/food/food_widgets.dart';
import 'package:leveling_solo/features/health/ui/food/plate_review_screen.dart';
import 'package:leveling_solo/features/health/ui/plan/meal_plan_screen.dart';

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
void expectTooltips(WidgetTester tester) {
  for (final button in tester.widgetList<IconButton>(find.byType(IconButton))) {
    expect(button.tooltip, isNotEmpty, reason: '$button has no tooltip');
  }
}

/// The page's vertical list.
Finder verticalList() => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

/// Something inside the open bottom sheet.
Finder inSheet(Finder finder) =>
    find.descendant(of: find.byType(BottomSheet), matching: finder);

/// The copy sheet's chip for [day] ("Tue  29").
Finder dayChip(String day) => inSheet(
  find.byWidgetPredicate(
    (w) =>
        w is Text && (w.textSpan?.toPlainText().startsWith('$day  ') ?? false),
  ),
);

/// Closes the open bottom sheet.
Future<void> closeSheet(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(BottomSheet))).pop();
  await settle(tester);
}

void main() {
  late AppHarness app;

  // 09:00 on Friday 25 September 2026 (week 39: 21–27 September).
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  final today = LocalDate(2026, 9, 25);

  MealPlanController plan() => app.core.mealPlan;
  FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;
  PlateItem item(String id, {FoodUnitKind? unit, double? qty}) {
    final f = food(id);
    return PlateItem.of(f, unit: unit == null ? null : f.unit(unit), qty: qty);
  }

  Future<void> setMeal(
    WidgetTester tester,
    LocalDate date,
    MealType meal,
    List<String> ids, {
    MealPlanScope scope = MealPlanScope.everyWeek,
  }) => tester.runAsync(
    () => plan().setMeal(date, meal, [for (final id in ids) item(id)], scope),
  );

  List<String?> ids(LocalDate date, MealType meal) => [
    ...?plan().dayPlan(date).meals[meal]?.items.map((i) => i.foodId),
  ];

  /// Lets the snack bar time out so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> menu(WidgetTester tester, String tooltip, String item) async {
    await tap(tester, find.byTooltip(tooltip));
    await tester.tap(find.text(item).last);
    await settle(tester);
  }

  Finder addTile(String meal) => find.textContaining(
    meal == 'snack' ? 'Plan a snack' : 'Plan $meal',
    findRichText: true,
  );

  group('empty plan', () {
    testWidgets('explains the plan in one line and starts with today', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.mealPlan);

      expect(find.text('Plan your meals once'), findsOneWidget);
      expect(
        find.text(
          'The plan repeats every week, and any day can be changed on its own.',
        ),
        findsOneWidget,
      );
      expect(find.text('Start from a template'), findsNothing);
      expect(find.text('Planned for the day'), findsNothing);
      for (final meal in ['breakfast', 'lunch', 'snack', 'dinner']) {
        await tester.scrollUntilVisible(
          addTile(meal),
          100,
          scrollable: verticalList(),
        );
        expect(addTile(meal), findsOneWidget);
      }

      // 09:00: breakfast is next.
      await tap(tester, find.text("Plan today's meals"));
      final screen = tester.widget<AddFoodScreen>(find.byType(AddFoodScreen));
      expect(screen.purpose, FoodPurpose.plan);
      expect(screen.date, today);
      expect(screen.meal, MealType.breakfast);
    });

    testWidgets('offers templates when there are some', (tester) async {
      await setMeal(tester, today, MealType.lunch, ['rajma']);
      await tester.runAsync(() async {
        await plan().saveWeekAsTemplate('Busy week', IsoWeek.of(today));
        await plan().clearDay(today, MealPlanScope.everyWeek);
      });
      await pumpApp(tester, location: Routes.mealPlan);

      expect(find.text('Plan your meals once'), findsOneWidget);
      await tap(tester, find.text('Start from a template'));
      expect(inSheet(find.text('Busy week')), findsOneWidget);
    });
  });

  testWidgets('a meal planned through Add food shows on its card', (
    tester,
  ) async {
    await pumpApp(tester, location: Routes.mealPlan);
    await tap(tester, addTile('lunch'));
    expect(find.text('Plan lunch'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(AddFoodScreen),
        matching: find.byType(TextField),
      ),
      'rajma',
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Add Rajma'));
    await settle(tester);
    await tester.tap(find.text('Review'));
    await settle(tester);
    expect(find.byType(PlateReviewScreen), findsOneWidget);
    final every = tester.widget<HealthChoiceChip>(
      find.ancestor(
        of: find.text('Every Friday'),
        matching: find.byType(HealthChoiceChip),
      ),
    );
    expect(every.selected, isTrue);
    await tap(tester, find.textContaining('Save to plan'));

    expect(find.byType(AddFoodScreen), findsNothing);
    expect(find.byType(MealPlanScreen), findsOneWidget);
    expect(find.text('Rajma'), findsOneWidget);
    expect(addTile('lunch'), findsNothing);
    expect(find.text('Planned for the day'), findsOneWidget);
    // Every Friday, nothing logged.
    expect(ids(today.addDays(7), MealType.lunch), ['rajma']);
    expect(app.core.health.todayFood.value, isEmpty);
    expect(app.core.totalXp, 0);
  });

  testWidgets('shows counted foods with how many, and the day totals', (
    tester,
  ) async {
    await tester.runAsync(
      () => plan().setMeal(today, MealType.dinner, [
        item('roti', qty: 2),
        item('palak_paneer'),
        item('dal_tadka'),
      ], MealPlanScope.everyWeek),
    );
    await pumpApp(tester, location: Routes.mealPlan);
    expect(find.text('2 Roti · Palak paneer · Dal tadka'), findsOneWidget);
    final totals = plan().dayPlan(today).totals;
    expect(
      find.text(
        '${totals.kcal.round()} / 2,000 kcal · '
        '${totals.fiber.round()} / 30 g fibre',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a change for today is tagged; "Use weekly plan" resets it', (
    tester,
  ) async {
    await setMeal(tester, today, MealType.lunch, ['rajma']);
    await setMeal(tester, today, MealType.lunch, [
      'khichdi',
    ], scope: MealPlanScope.thisDay);
    await pumpApp(tester, location: Routes.mealPlan);
    expect(find.text('Changed for today'), findsOneWidget);
    expect(find.text('Khichdi'), findsOneWidget);

    await menu(tester, 'Options for Lunch', 'Use weekly plan');
    expect(find.text('Changed for today'), findsNothing);
    expect(find.text('Rajma'), findsOneWidget);
    expect(plan().dayPlan(today).changed, isEmpty);
    expect(find.text('Friday follows your weekly plan again'), findsOneWidget);

    // Undo puts the change back.
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Changed for today'), findsOneWidget);
    expect(ids(today, MealType.lunch), ['khichdi']);
    expect(ids(today.addDays(7), MealType.lunch), ['rajma']);
    await finish(tester);

    // The same from the page menu, for the whole day.
    await menu(tester, 'More options', 'Use weekly plan');
    expect(ids(today, MealType.lunch), ['rajma']);
    await finish(tester);
  });

  testWidgets('another day is "Changed for this day"', (tester) async {
    final saturday = today.addDays(1);
    await setMeal(tester, saturday, MealType.snack, [
      'banana',
    ], scope: MealPlanScope.thisDay);
    await pumpApp(tester, location: Routes.mealPlanAt(saturday));
    expect(find.text('Changed for this day'), findsOneWidget);
  });

  testWidgets('a meal clears for this day or every week, with Undo', (
    tester,
  ) async {
    await setMeal(tester, today, MealType.lunch, ['rajma']);
    await pumpApp(tester, location: Routes.mealPlan);

    await menu(tester, 'Options for Lunch', 'Clear for this day');
    expect(addTile('lunch'), findsOneWidget);
    // Cleared for today only: tagged, next week keeps it.
    expect(find.text('Changed for today'), findsOneWidget);
    expect(ids(today.addDays(7), MealType.lunch), ['rajma']);
    expect(find.text('Lunch cleared'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Rajma'), findsOneWidget);
    expect(find.text('Changed for today'), findsNothing);
    await finish(tester);

    await menu(tester, 'Options for Lunch', 'Clear every Friday');
    expect(addTile('lunch'), findsOneWidget);
    expect(find.text('Changed for today'), findsNothing);
    expect(ids(today.addDays(7), MealType.lunch), isEmpty);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(ids(today.addDays(7), MealType.lunch), ['rajma']);
    expect(find.text('Rajma'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a whole day clears after asking how, with Undo', (tester) async {
    await setMeal(tester, today, MealType.lunch, ['rajma']);
    await setMeal(tester, today, MealType.dinner, ['dal_tadka']);
    await pumpApp(tester, location: Routes.mealPlan);

    await menu(tester, 'More options', 'Clear day');
    expect(find.text('Clear Friday?'), findsOneWidget);
    await tester.tap(find.text('This date only'));
    await settle(tester);
    expect(plan().dayPlan(today).isEmpty, isTrue);
    expect(ids(today.addDays(7), MealType.dinner), ['dal_tadka']);
    expect(find.text('Friday cleared'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(ids(today, MealType.dinner), ['dal_tadka']);
    await finish(tester);
  });

  testWidgets('past days are read-only', (tester) async {
    await setMeal(tester, today, MealType.lunch, ['rajma']);
    final lastFriday = today.addDays(-7);
    await pumpApp(tester, location: Routes.mealPlanAt(lastFriday));

    expect(find.text("Past days can't be changed."), findsOneWidget);
    for (final meal in ['breakfast', 'lunch', 'snack', 'dinner']) {
      expect(addTile(meal), findsNothing);
    }
    expect(find.text('Nothing planned'), findsNWidgets(3));
    expect(
      find.text('Your plan repeats every week. Tap a meal to change it.'),
      findsNothing,
    );

    // Tapping the planned meal does nothing; its menu only copies.
    await tap(tester, find.text('Rajma'));
    expect(find.byType(AddFoodScreen), findsNothing);
    await tap(tester, find.byTooltip('Options for Lunch'));
    expect(find.text('Copy to other days'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Clear for this day'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    // Nor can the page menu clear it.
    await tap(tester, find.byTooltip('More options'));
    expect(find.text('Clear day'), findsNothing);
  });

  testWidgets('moves between weeks and back to today', (tester) async {
    await pumpApp(tester, location: Routes.mealPlan);
    expect(find.text('WEEK 39 · SEP 21 – SEP 27'), findsOneWidget);
    expect(find.text('Friday, September 25'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);

    await tap(tester, find.byTooltip('Next week'));
    expect(find.text('WEEK 40 · SEP 28 – OCT 4'), findsOneWidget);
    expect(find.text('Friday, October 2'), findsOneWidget);
    expect(find.text('TODAY'), findsNothing);

    await tap(tester, find.byTooltip('Previous week'));
    await tap(tester, find.byTooltip('Previous week'));
    expect(find.text('WEEK 38 · SEP 14 – SEP 20'), findsOneWidget);
    await tap(tester, find.text('16'));
    expect(find.text('Wednesday, September 16'), findsOneWidget);

    await tap(tester, find.text('Today'));
    expect(find.text('Friday, September 25'), findsOneWidget);
    expect(find.text('WEEK 39 · SEP 21 – SEP 27'), findsOneWidget);
  });

  group('copying', () {
    // Monday 28 September 2026: the whole week is ahead.
    final monday = LocalDate(2026, 9, 28);
    setUp(
      () async => app = await AppHarness.create(now: DateTime(2026, 9, 28, 9)),
    );

    testWidgets('a day copies to Tuesday and Wednesday, every week', (
      tester,
    ) async {
      await setMeal(tester, monday, MealType.breakfast, ['poha']);
      await setMeal(tester, monday, MealType.lunch, ['rajma']);
      await pumpApp(tester, location: Routes.mealPlan);

      await tap(tester, find.text('Copy day'));
      expect(inSheet(find.text('Copy Monday')), findsOneWidget);
      expect(inSheet(find.text('2 meals')), findsOneWidget);
      await tester.tap(dayChip('Tue'));
      await tester.tap(dayChip('Wed'));
      await settle(tester);
      await tap(tester, find.text('Copy to 2 days'));

      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Copied to 2 days'), findsOneWidget);
      for (final day in [monday.addDays(1), monday.addDays(2)]) {
        expect(ids(day, MealType.breakfast), ['poha']);
        expect(ids(day, MealType.lunch), ['rajma']);
        // Every week.
        expect(ids(day.addDays(7), MealType.lunch), ['rajma']);
        expect(plan().dayPlan(day).changed, isEmpty);
      }
      expect(plan().dayPlan(monday.addDays(3)).isEmpty, isTrue);
      await finish(tester);
    });

    testWidgets('one meal copies to chosen dates only', (tester) async {
      await setMeal(tester, monday, MealType.breakfast, ['poha']);
      await setMeal(tester, monday, MealType.lunch, ['rajma']);
      await pumpApp(tester, location: Routes.mealPlan);

      await menu(tester, 'Options for Lunch', 'Copy to other days');
      expect(inSheet(find.text('Copy lunch from Monday')), findsOneWidget);
      expect(inSheet(find.text('Rajma')), findsOneWidget);
      await tester.tap(dayChip('Thu'));
      await tester.tap(inSheet(find.text('Only these dates')));
      await settle(tester);
      await tap(tester, find.text('Copy to 1 day'));

      final thursday = monday.addDays(3);
      expect(ids(thursday, MealType.lunch), ['rajma']);
      expect(ids(thursday, MealType.breakfast), isEmpty);
      expect(plan().dayPlan(thursday).changed, {MealType.lunch});
      expect(ids(thursday.addDays(7), MealType.lunch), isEmpty);
      await finish(tester);
    });
  });

  testWidgets('the day being copied and past days cannot be picked', (
    tester,
  ) async {
    await setMeal(tester, today, MealType.lunch, ['rajma']);
    await pumpApp(tester, location: Routes.mealPlan);
    await tap(tester, find.text('Copy day'));

    FilledButton copy() =>
        tester.widget<FilledButton>(inSheet(find.byType(FilledButton)));
    for (final day in ['Mon', 'Thu', 'Fri']) {
      await tester.tap(dayChip(day));
      await settle(tester);
    }
    expect(copy().onPressed, isNull);
    expect(inSheet(find.text('Copy')), findsOneWidget);

    await tester.tap(dayChip('Sun'));
    await settle(tester);
    expect(copy().onPressed, isNotNull);
    expect(inSheet(find.text('Copy to 1 day')), findsOneWidget);
    expect(
      inSheet(find.text("This replaces what's planned on those days.")),
      findsOneWidget,
    );
  });

  testWidgets('an empty day has nothing to copy', (tester) async {
    await setMeal(tester, today.addDays(1), MealType.lunch, ['rajma']);
    await pumpApp(tester, location: Routes.mealPlan);
    final copy = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Copy day'),
        matching: find.byWidgetPredicate((w) => w is OutlinedButton),
      ),
    );
    expect(copy.onPressed, isNull);
  });

  group('templates', () {
    Future<void> openTemplates(WidgetTester tester) =>
        tap(tester, find.text('Templates'));

    testWidgets('save, rename, apply, delete and undo', (tester) async {
      await setMeal(tester, today, MealType.lunch, ['rajma']);
      await setMeal(tester, today, MealType.dinner, ['dal_tadka']);
      await pumpApp(tester, location: Routes.mealPlan);

      await openTemplates(tester);
      expect(
        inSheet(
          find.text('Save a week you like, then apply it again any time.'),
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Save this week as a template'));
      final name = tester.widget<TextField>(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
      );
      expect(name.controller!.text, 'Week of Sep 21');
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(inSheet(find.text('Week of Sep 21')), findsOneWidget);
      expect(inSheet(find.text('2 meals')), findsOneWidget);

      // Rename.
      await menu(tester, 'Options for Week of Sep 21', 'Rename');
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        '  Busy week ',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(inSheet(find.text('Busy week')), findsOneWidget);
      expect(plan().templates.value.single.name, 'Busy week');

      // The plan changes meanwhile: lunch goes, Saturday gets a change.
      await closeSheet(tester);
      await tester.runAsync(() async {
        await plan().clearMeal(today, MealType.lunch, MealPlanScope.everyWeek);
        await plan().setMeal(today.addDays(1), MealType.snack, [
          item('banana'),
        ], MealPlanScope.thisDay);
      });
      await settle(tester);
      expect(ids(today, MealType.lunch), isEmpty);

      // Apply, resetting changed days (the default).
      await openTemplates(tester);
      await tap(tester, inSheet(find.text('Apply')));
      expect(find.text('Apply “Busy week”?'), findsOneWidget);
      expect(
        find.text('It replaces your weekly plan. Past days stay as they were.'),
        findsOneWidget,
      );
      final reset = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(reset.value, isTrue);
      await tap(tester, find.widgetWithText(FilledButton, 'Apply'));
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Applied “Busy week”'), findsOneWidget);
      expect(ids(today, MealType.lunch), ['rajma']);
      expect(plan().dayPlan(today.addDays(1)).isEmpty, isTrue);
      expect(find.text('Rajma'), findsOneWidget);
      await finish(tester);

      // Delete, then Undo.
      await openTemplates(tester);
      await menu(tester, 'Options for Busy week', 'Delete');
      expect(inSheet(find.text('Deleted “Busy week”')), findsOneWidget);
      expect(plan().templates.value, isEmpty);
      await tap(tester, inSheet(find.text('Undo')));
      expect(inSheet(find.text('Busy week')), findsOneWidget);
      expect(plan().templates.value.single.name, 'Busy week');
    });

    testWidgets('applying can keep changed days', (tester) async {
      await setMeal(tester, today, MealType.lunch, ['rajma']);
      await tester.runAsync(
        () => plan().saveWeekAsTemplate('Busy week', IsoWeek.of(today)),
      );
      final saturday = today.addDays(1);
      await setMeal(tester, saturday, MealType.snack, [
        'banana',
      ], scope: MealPlanScope.thisDay);
      await pumpApp(tester, location: Routes.mealPlan);
      await openTemplates(tester);
      await tap(tester, inSheet(find.text('Apply')));
      await tester.tap(find.byType(SwitchListTile));
      await settle(tester);
      await tap(tester, find.widgetWithText(FilledButton, 'Apply'));
      expect(ids(saturday, MealType.snack), ['banana']);
      await finish(tester);
    });

    testWidgets('an empty week or a full shelf cannot be saved', (
      tester,
    ) async {
      await pumpApp(tester, location: Routes.mealPlan);
      await openTemplates(tester);
      expect(
        inSheet(find.text('Plan a few meals this week to save it.')),
        findsOneWidget,
      );
      OutlinedButton save() => tester.widget<OutlinedButton>(
        inSheet(
          find.ancestor(
            of: find.text('Save this week as a template'),
            matching: find.byWidgetPredicate((w) => w is OutlinedButton),
          ),
        ),
      );
      expect(save().onPressed, isNull);
      await closeSheet(tester);

      await setMeal(tester, today, MealType.lunch, ['rajma']);
      await tester.runAsync(() async {
        for (var i = 0; i < MealPlanLimits.maxTemplates; i++) {
          await plan().saveWeekAsTemplate('Week $i', IsoWeek.of(today));
        }
      });
      await settle(tester);
      await openTemplates(tester);
      expect(save().onPressed, isNull);
      expect(
        inSheet(
          find.text(
            'You can keep up to 30 templates. Delete one to save another.',
          ),
        ),
        findsOneWidget,
      );
    });
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';

    testWidgets('fits a small phone in $name', (tester) async {
      await tester.runAsync(() async {
        await plan().setMeal(today, MealType.breakfast, [
          item('masala_dosa'),
          item('coconut_chutney'),
          item('filter_coffee'),
        ], MealPlanScope.everyWeek);
        await plan().setMeal(today, MealType.lunch, [
          item('rajma'),
          item('jeera_rice'),
          item('cucumber'),
        ], MealPlanScope.thisDay);
        await plan().setMeal(today, MealType.dinner, [
          item('roti', qty: 2),
          item('palak_paneer'),
          item('dal_tadka'),
        ], MealPlanScope.everyWeek);
        await plan().saveWeekAsTemplate(
          'A template with a rather long name for a small phone',
          IsoWeek.of(today),
        );
      });
      usePhone(tester);
      await pumpApp(tester, location: Routes.mealPlan, themeMode: mode);

      Future<void> checked() async {
        await settle(tester);
        expect(tester.takeException(), isNull);
        expectTooltips(tester);
      }

      await checked();
      // Days, arrows and the header buttons are real touch targets.
      for (final day in ['21', '25', '27']) {
        final size = tester.getSize(
          find.ancestor(of: find.text(day), matching: find.byType(InkWell)),
        );
        expect(size.width, greaterThanOrEqualTo(44), reason: day);
        expect(size.height, greaterThanOrEqualTo(44), reason: day);
      }
      for (final tooltip in [
        'Previous week',
        'Next week',
        'Grocery list',
        'More options',
        'Back',
      ]) {
        final size = tester.getSize(find.byTooltip(tooltip));
        expect(size.shortestSide, greaterThanOrEqualTo(44), reason: tooltip);
      }
      for (var i = 0; i < 4; i++) {
        await tester.drag(verticalList(), const Offset(0, -300));
        await checked();
      }

      await tap(tester, find.text('Copy day'));
      await checked();
      await tester.drag(
        inSheet(find.byType(Scrollable)).first,
        const Offset(0, -400),
      );
      await checked();
      await closeSheet(tester);
      await checked();

      await tap(tester, find.text('Templates'));
      await checked();
      await closeSheet(tester);
      await checked();

      // A past day, and a whole week ahead.
      await tap(tester, find.text('21'));
      await checked();
      await tap(tester, find.byTooltip('Next week'));
      await checked();
    });

    testWidgets('the empty plan fits a small phone in $name', (tester) async {
      usePhone(tester);
      await pumpApp(tester, location: Routes.mealPlan, themeMode: mode);
      expect(tester.takeException(), isNull);
      expectTooltips(tester);
      for (var i = 0; i < 4; i++) {
        await tester.drag(verticalList(), const Offset(0, -300));
        await settle(tester);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
