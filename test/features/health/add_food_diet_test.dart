import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/health/domain/food/food_catalog.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/food/add_food_screen.dart';
import 'package:leveling_solo/features/health/ui/food/food_widgets.dart';
import 'package:leveling_solo/features/health/ui/food/plate_review_screen.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';

import '../../support/app_harness.dart';

void main() {
  late AppHarness app;

  // 09:00 on a Friday: breakfast time, nothing logged yet.
  setUp(() async => app = await AppHarness.create());
  tearDown(AppHarness.reset);

  FoodCatalog catalog() => app.core.foods.catalog.value;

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

  /// The diet marks inside [within].
  List<FoodDiet> marks(WidgetTester tester, Finder within) => [
    for (final dot in tester.widgetList<DietDot>(
      find.descendant(of: within, matching: find.byType(DietDot)),
    ))
      dot.diet,
  ];

  /// The list row showing [name].
  Finder row(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(GameTile)).first;

  Future<void> saveCustomFood(WidgetTester tester, String name) =>
      tester.runAsync(
        () => app.core.health.saveCustomFood(
          name: name,
          per100: const Nutrients(kcal: 200, protein: 20),
        ),
      );

  group('marks', () {
    testWidgets('library rows show their diet; my foods show none', (
      tester,
    ) async {
      await saveCustomFood(tester, 'Chicken roll homemade');
      await pumpApp(tester, location: Routes.foodNew);

      await search(tester, 'curry');
      expect(marks(tester, row('Chicken curry')), [FoodDiet.nonveg]);
      expect(marks(tester, row('Egg curry')), [FoodDiet.egg]);
      await search(tester, 'rajma');
      expect(marks(tester, row('Rajma')), [FoodDiet.veg]);
      expect(find.bySemanticsLabel(RegExp('Vegetarian')), findsWidgets);

      await search(tester, 'chicken roll');
      expect(find.text('Chicken roll homemade'), findsOneWidget);
      expect(marks(tester, row('Chicken roll homemade')), isEmpty);
      expect(marks(tester, row('Chicken kathi roll')), [FoodDiet.nonveg]);
    });

    testWidgets('the amount sheet, recent foods and the review show them', (
      tester,
    ) async {
      await tester.runAsync(
        () => app.core.health.logPlate([
          PlateItem.of(catalog().byId('omelette')!),
        ], mealType: MealType.breakfast),
      );
      await pumpApp(tester, location: Routes.foodNew);
      expect(find.text('RECENT'), findsOneWidget);
      expect(marks(tester, row('Omelette')), [FoodDiet.egg]);

      await search(tester, 'rajma');
      await tester.tap(find.text('Rajma').first);
      await settle(tester);
      expect(marks(tester, find.byType(BottomSheet)), [FoodDiet.veg]);
      await tester.tap(find.text('Add to plate'));
      await settle(tester);

      await tester.tap(find.text('Quick add'));
      await settle(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Food name'),
        'Street momos',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Calories (kcal)'),
        '300',
      );
      await tester.tap(find.text('Add to plate'));
      await settle(tester);

      await tester.tap(find.text('Review'));
      await settle(tester);
      // Rajma has its mark; the quick item has none.
      expect(marks(tester, find.byType(PlateReviewScreen)), [FoodDiet.veg]);
      expect(find.text('Street momos'), findsOneWidget);
    });
  });

  group('diet preference', () {
    testWidgets('hides what does not fit, with Show all for this visit', (
      tester,
    ) async {
      app.core.mealPlan.diet.value = FoodDiet.veg;
      final veg = FoodCatalog.dietFilter(FoodDiet.veg);
      expect(catalog().find('korma', where: veg).hidden, 1);
      await pumpApp(tester, location: Routes.foodNew);

      await search(tester, 'korma');
      expect(find.text('Navratan korma'), findsOneWidget);
      expect(find.text('Chicken korma'), findsNothing);
      expect(find.text('1 hidden by your diet'), findsOneWidget);

      await tester.tap(find.text('Show all'));
      await settle(tester);
      expect(find.text('Chicken korma'), findsOneWidget);
      expect(find.text('1 hidden by your diet'), findsNothing);
      expect(find.text('Showing all foods'), findsOneWidget);

      // Show all holds for the rest of the visit, whatever is searched.
      await search(tester, 'chicken curry');
      expect(find.text('Chicken curry'), findsOneWidget);

      await tester.tap(find.text('Hide again'));
      await settle(tester);
      expect(find.text('Chicken curry'), findsNothing);

      // Nothing is saved: the next visit hides them again.
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'korma');
      expect(find.text('Chicken korma'), findsNothing);
      expect(app.core.mealPlan.diet.value, FoodDiet.veg);
    });

    testWidgets('when every match is hidden, Show all comes first', (
      tester,
    ) async {
      app.core.mealPlan.diet.value = FoodDiet.veg;
      final hidden = catalog()
          .find('chicken curry', where: FoodCatalog.dietFilter(FoodDiet.veg))
          .hidden;
      await pumpApp(tester, location: Routes.foodNew);

      await search(tester, 'chicken curry');
      expect(find.text('Chicken curry'), findsNothing);
      expect(find.text('Nothing here fits your diet'), findsOneWidget);
      expect(
        find.text('$hidden foods match “chicken curry” but not your diet.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Show all'), findsOneWidget);
      expect(find.text('Create a food'), findsOneWidget);

      await tester.tap(find.text('Show all'));
      await settle(tester);
      expect(find.text('Chicken curry'), findsOneWidget);
      expect(marks(tester, row('Chicken curry')), [FoodDiet.nonveg]);
    });

    testWidgets('egg eaters see egg dishes, not meat', (tester) async {
      app.core.mealPlan.diet.value = FoodDiet.egg;
      await pumpApp(tester, location: Routes.foodNew);
      await search(tester, 'curry');
      expect(find.text('Egg curry'), findsOneWidget);
      expect(find.text('Chicken curry'), findsNothing);
      expect(find.textContaining('hidden by your diet'), findsOneWidget);
    });

    testWidgets('the library list and its shelves are filtered too', (
      tester,
    ) async {
      app.core.mealPlan.diet.value = FoodDiet.veg;
      final all = catalog().all;
      final vegCount = all.where((f) => f.diet == FoodDiet.veg).length;
      await pumpApp(tester, location: Routes.foodNew);
      expect(find.text('LIBRARY · $vegCount FOODS'), findsOneWidget);
      expect(
        find.text('${all.length - vegCount} hidden by your diet'),
        findsOneWidget,
      );

      await tester.tap(find.text('Curries'));
      await settle(tester);
      final curries = catalog().inCategory(FoodCategory.curries);
      final vegCurries = curries.where((f) => f.diet == FoodDiet.veg).length;
      expect(find.text('LIBRARY · $vegCurries FOODS'), findsOneWidget);
      expect(
        find.text('${curries.length - vegCurries} hidden by your diet'),
        findsOneWidget,
      );
    });

    testWidgets('my foods, saved meals and recent foods are never hidden', (
      tester,
    ) async {
      final chicken = catalog().byId('chicken_curry')!;
      await saveCustomFood(tester, 'Chicken roll homemade');
      await tester.runAsync(() async {
        await app.core.health.logPlate([
          PlateItem.of(chicken),
        ], mealType: MealType.lunch);
        await app.core.health.saveMeal('Sunday lunch', [PlateItem.of(chicken)]);
      });
      app.core.mealPlan.diet.value = FoodDiet.veg;
      await pumpApp(tester, location: Routes.foodNew);

      // The start page still offers the recent chicken curry and the meal.
      expect(find.text('Sunday lunch'), findsOneWidget);
      expect(find.text('RECENT'), findsOneWidget);
      expect(find.byTooltip('Add Chicken curry'), findsOneWidget);

      await search(tester, 'chicken');
      expect(find.text('Chicken roll homemade'), findsOneWidget);
      expect(find.text('Chicken kathi roll'), findsNothing);
      expect(find.textContaining('hidden by your diet'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.tap(find.text('My foods'));
      await settle(tester);
      expect(find.text('Chicken roll homemade'), findsOneWidget);
      expect(find.textContaining('hidden by your diet'), findsNothing);
    });
  });
}
