import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/ui/plan/grocery_screen.dart';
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

void main() {
  late AppHarness app;

  // 09:00 on Friday 25 September 2026: the list runs Friday to Sunday.
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  final today = LocalDate(2026, 9, 25);

  MealPlanController plan() => app.core.mealPlan;
  FoodDef food(String id) => app.core.foods.catalog.value.byId(id)!;
  PlateItem item(String id, {FoodUnitKind? unit, double? qty}) {
    final f = food(id);
    return PlateItem.of(f, unit: unit == null ? null : f.unit(unit), qty: qty);
  }

  /// Friday to Sunday, for these dates only (next week stays empty).
  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    for (var i = 0; i < 3; i++) {
      final day = today.addDays(i);
      await plan().setMeal(day, MealType.breakfast, [
        item('banana', qty: 2),
        item('milk', unit: FoodUnitKind.glass, qty: 2),
        item('brown_bread', qty: 4),
        item('boiled_egg', qty: 2),
      ], MealPlanScope.thisDay);
      await plan().setMeal(day, MealType.lunch, [
        item('rajma'),
        item('curd', unit: FoodUnitKind.gram, qty: 250),
        item('paneer', unit: FoodUnitKind.gram, qty: 400),
      ], MealPlanScope.thisDay);
    }
  });

  Finder list() => find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 120, scrollable: list());
    await settle(tester);
  }

  /// The right-hand text of the row showing [name].
  void expectRow(String name, String right) {
    final row = find.ancestor(
      of: find.text(name),
      matching: find.byType(InkWell),
    );
    expect(
      find.descendant(of: row.first, matching: find.text(right)),
      findsOneWidget,
      reason: '$name: $right',
    );
  }

  Checkbox checkbox(WidgetTester tester, String name) => tester.widget(
    find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(InkWell)),
      matching: find.byType(Checkbox),
    ),
  );

  /// Lets snack bars time out so no timer outlives the test.
  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
  }

  testWidgets('sums what to buy and counts what to cook', (tester) async {
    await seed(tester);
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, location: Routes.grocery());

    expect(find.text('SEP 21 – SEP 27'), findsOneWidget);
    expect(find.text('TO BUY'), findsOneWidget);
    expect(find.text('0 of 6 ticked'), findsOneWidget);
    expectRow('Banana', '× 6');
    expectRow('Milk', '1.5 L');
    expectRow('Brown bread', '12 slices');
    expectRow('Eggs', '× 6');
    expectRow('Curd', '750 g');
    expectRow('Paneer', '1.2 kg');
    expect(find.text('TO COOK'), findsOneWidget);
    expectRow('Rajma', '3 meals');
    expect(find.text('MY ITEMS'), findsOneWidget);
    expect(
      find.text(
        'From your meal plan, today to Sunday. Amounts are rounded up.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('ticks stay ticked', (tester) async {
    await seed(tester);
    await pumpApp(tester, location: Routes.grocery());
    expect(checkbox(tester, 'Banana').value, isFalse);
    await tester.tap(find.text('Banana'));
    await settle(tester);
    expect(checkbox(tester, 'Banana').value, isTrue);
    expect(find.text('1 of 6 ticked'), findsOneWidget);

    // Still ticked on the next visit.
    await pumpApp(tester, location: Routes.grocery());
    expect(checkbox(tester, 'Banana').value, isTrue);
    final list = await tester.runAsync(
      () => plan().groceryFor(IsoWeek.of(today)),
    );
    expect(list!.buy.firstWhere((l) => l.name == 'Banana').checked, isTrue);

    // Unticks too.
    await tester.tap(find.text('Banana'));
    await settle(tester);
    expect(checkbox(tester, 'Banana').value, isFalse);
  });

  testWidgets('own items are added and removed with Undo', (tester) async {
    await seed(tester);
    await pumpApp(tester, location: Routes.grocery());
    final name = find.widgetWithText(TextField, 'Add an item');
    await scrollTo(tester, name);
    final add = find.byTooltip('Add to list');
    IconButton addButton() => tester.widget<IconButton>(
      find.ancestor(of: add, matching: find.byType(IconButton)),
    );
    expect(addButton().onPressed, isNull);

    await tester.enterText(name, 'Atta');
    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '5 kg');
    await settle(tester);
    await tester.tap(add);
    await settle(tester);
    expectRow('Atta', '5 kg');
    // To cook (rajma) and my items: one line each.
    expect(find.text('0 of 1 ticked'), findsNWidgets(2));

    // Ticks like any line.
    await tester.tap(find.text('Atta'));
    await settle(tester);
    expect(checkbox(tester, 'Atta').value, isTrue);

    await tester.tap(find.byTooltip('Remove Atta'));
    await settle(tester);
    expect(find.text('Atta'), findsNothing);
    expect(find.text('Removed Atta'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Atta'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('next week has its own (empty) list', (tester) async {
    await seed(tester);
    await pumpApp(tester, location: Routes.grocery());
    await tester.tap(find.text('Next week'));
    await settle(tester);
    expect(find.text('SEP 28 – OCT 4'), findsOneWidget);
    expect(find.text('Nothing planned for this week yet.'), findsOneWidget);
    expect(find.text('TO BUY'), findsNothing);
    expect(find.text('MY ITEMS'), findsOneWidget);

    // A weekly meal fills it from Monday.
    await tester.runAsync(
      () => plan().setMeal(today, MealType.snack, [
        item('banana'),
      ], MealPlanScope.everyWeek),
    );
    await settle(tester);
    expectRow('Banana', '× 1');
    expect(
      find.text(
        'From your meal plan, Monday to Sunday. Amounts are rounded up.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('This week'));
    await settle(tester);
    expect(find.text('SEP 21 – SEP 27'), findsOneWidget);
    expectRow('Banana', '× 7');
  });

  testWidgets('empty: offers the meal plan', (tester) async {
    await pumpApp(tester, location: Routes.grocery());
    expect(find.text('Nothing planned for this week yet.'), findsOneWidget);
    await tester.tap(find.text('Open meal plan'));
    await settle(tester);
    expect(find.byType(MealPlanScreen), findsOneWidget);
  });

  testWidgets('at the weekend it opens on next week', (tester) async {
    await tester.runAsync(
      () async => app = await AppHarness.create(now: DateTime(2026, 9, 26, 10)),
    );
    await pumpApp(tester, location: Routes.grocery());
    expect(find.text('SEP 28 – OCT 4'), findsOneWidget);
  });

  testWidgets('copies the list as plain text', (tester) async {
    await seed(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.runAsync(
      () => plan().addGroceryItem(IsoWeek.of(today), 'Atta', amount: '5 kg'),
    );
    await pumpApp(tester, location: Routes.grocery());
    await tester.tap(find.text('Banana'));
    await settle(tester);
    await tester.tap(find.text('Copy'));
    await settle(tester);

    expect(find.text('Grocery list copied'), findsOneWidget);
    expect(copied, isNotNull);
    final lines = copied!.split('\n');
    expect(lines.first, 'Grocery list · Sep 21 – Sep 27');
    expect(lines, containsAll(['To buy', 'To cook', 'My items']));
    expect(lines, contains('✓ Banana × 6'));
    expect(lines, contains('- Milk 1.5 L'));
    expect(lines, contains('- Brown bread 12 slices'));
    expect(lines, contains('- Rajma (3 meals)'));
    expect(lines, contains('- Atta 5 kg'));
  });

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    final name = mode == ThemeMode.dark ? 'Night' : 'Day';
    testWidgets('fits a small phone in $name', (tester) async {
      await seed(tester);
      await tester.runAsync(
        () => plan().addGroceryItem(
          IsoWeek.of(today),
          'Atta from the shop at the corner of the street',
          amount: 'two big packs of five',
        ),
      );
      usePhone(tester);
      await pumpApp(tester, location: Routes.grocery(), themeMode: mode);
      expect(find.byType(GroceryScreen), findsOneWidget);
      for (var i = 0; i < 6; i++) {
        await tester.drag(list(), const Offset(0, -300));
        await settle(tester);
        expect(tester.takeException(), isNull);
        for (final b in tester.widgetList<IconButton>(
          find.byType(IconButton),
        )) {
          expect(b.tooltip, isNotEmpty);
        }
      }
      await tester.tap(find.text('Next week'));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
