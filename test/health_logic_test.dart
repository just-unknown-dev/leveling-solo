import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/health/data/custom_food.dart';
import 'package:leveling_solo/features/health/data/food_entry.dart';
import 'package:leveling_solo/features/health/data/meal_group.dart';
import 'package:leveling_solo/features/health/data/saved_meal.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';

FoodEntry food(
  String name,
  int calories,
  int protein,
  int carbs,
  int fat, {
  int fiber = 0,
  String? mealId,
  String createdAt = '2026-09-25T00:00:00.000Z',
}) => FoodEntry(
  uid: name,
  ownerUid: 'u',
  createdAt: createdAt,
  updatedAt: createdAt,
  name: name,
  calories: calories,
  protein: protein,
  carbs: carbs,
  fat: fat,
  fiber: fiber,
  date: LocalDate(2026, 9, 25),
  mealId: mealId,
);

void main() {
  group('sumNutrition', () {
    test('returns zero totals for an empty list', () {
      final totals = sumNutrition(const []);
      expect(totals.calories, 0);
      expect(totals.protein, 0);
      expect(totals.carbs, 0);
      expect(totals.fat, 0);
    });

    test('sums calories and macros across entries', () {
      final totals = sumNutrition([
        food('Eggs', 156, 12, 2, 10),
        food('Oats', 150, 5, 27, 3, fiber: 4),
        food('Whey', 120, 24, 3, 2, fiber: 1),
      ]);
      expect(totals.calories, 426);
      expect(totals.protein, 41);
      expect(totals.carbs, 32);
      expect(totals.fat, 15);
      expect(totals.fiber, 5);
    });
  });

  test('food entries round-trip through a database row', () {
    final entry = food('Dal', 230, 12, 30, 6);
    final row = {...entry.toMap(), 'id': 7};
    final back = FoodEntry.fromRow(row);
    expect(back.id, 7);
    expect(back.uid, 'Dal');
    expect(back.date, LocalDate(2026, 9, 25));
    expect(back.toMap(), entry.toMap());
    expect(entry.toSyncMap().containsKey('synced'), isFalse);
  });

  test('amounts and meals round-trip; old rows get the defaults', () {
    final entry = FoodEntry(
      uid: 'b',
      ownerUid: 'u',
      createdAt: '2026-09-25T00:00:00.000Z',
      updatedAt: '2026-09-25T00:00:00.000Z',
      name: 'Banana',
      calories: 105,
      protein: 1,
      fiber: 3,
      mealType: MealType.snack,
      date: LocalDate(2026, 9, 25),
      grams: 118,
      foodId: 'banana',
      unit: 'medium',
      qty: 1.5,
      mealId: 'a',
    );
    final back = FoodEntry.fromRow({...entry.toMap(), 'id': 1});
    expect(back.toMap(), entry.toMap());
    expect(back.mealId, 'a');
    expect(back.unitKind, FoodUnitKind.medium);
    expect(back.qty, 1.5);

    // Cloud numbers may arrive as int or double.
    final fromCloud = FoodEntry.fromRow({
      ...entry.toSyncMap(),
      'qty': 2,
      'grams': 236.0,
      'fiber': 3.0,
    });
    expect(fromCloud.qty, 2.0);
    expect(fromCloud.grams, 236);
    expect(fromCloud.fiber, 3);

    const added = ['fiber', 'grams', 'food_id', 'unit', 'qty', 'meal_id'];
    final old = FoodEntry.fromRow({
      for (final MapEntry(:key, :value) in entry.toSyncMap().entries)
        if (!added.contains(key)) key: value,
    });
    expect(old.fiber, 0);
    expect(old.grams, isNull);
    expect(old.foodId, isNull);
    expect(old.unit, isNull);
    expect(old.qty, isNull);
    expect(old.mealId, 'b', reason: 'a meal of its own');
    expect(old.isQuick, isTrue);
  });

  test('a plate item becomes rounded stored values', () {
    const roti = FoodDef(
      id: 'roti',
      name: 'Roti',
      per100: Nutrients(
        kcal: 297,
        protein: 9.6,
        carbs: 55,
        fat: 3.7,
        fiber: 9.7,
      ),
      units: [FoodUnit.gram, FoodUnit(FoodUnitKind.piece, 40)],
    );
    final v = foodValues(
      PlateItem.of(roti, unit: roti.unit(FoodUnitKind.piece), qty: 2.5),
    );
    expect(v.name, 'Roti');
    expect(v.grams, 100);
    expect(v.calories, 297);
    expect(v.protein, 10);
    expect(v.fiber, 10);
    expect(v.foodId, 'roti');
    expect(v.unit, 'piece');
    expect(v.qty, 2.5);

    final quick = foodValues(
      PlateItem.quick(name: ' Chai ', nutrients: const Nutrients(kcal: 79.6)),
    );
    expect(quick.name, 'Chai');
    expect(quick.calories, 80);
    expect(quick.grams, 0);
    expect(quick.foodId, isNull);
    expect(quick.unit, isNull);
    expect(quick.qty, isNull);
  });

  test('groupMeals keeps logging order within and across meals', () {
    const eight = '2026-09-25T08:00:00.000Z';
    final meals = groupMeals([
      food('tea', 40, 1, 5, 1, createdAt: '2026-09-25T10:00:00.000Z'),
      food('m2', 100, 3, 20, 1, mealId: 'm1', createdAt: eight),
      food('m1', 200, 5, 30, 2, mealId: 'm1', createdAt: eight),
      food('m3', 50, 1, 10, 0, fiber: 2, mealId: 'm1', createdAt: eight),
    ]);
    expect(meals.map((m) => m.mealId), ['m1', 'tea']);
    expect(meals.first.entries.map((e) => e.uid), ['m1', 'm2', 'm3']);
    expect(
      meals.first.totals,
      const Nutrients(kcal: 350, protein: 9, carbs: 60, fat: 3, fiber: 2),
    );
    expect(meals.first.loggedAt, DateTime.utc(2026, 9, 25, 8).toLocal());
    expect(meals.last.isSingle, isTrue);
  });

  group('custom foods', () {
    CustomFood custom({List<FoodUnit> units = const []}) => CustomFood(
      uid: 'c1',
      ownerUid: 'u',
      createdAt: '2026-09-25T00:00:00.000Z',
      updatedAt: '2026-09-25T00:00:00.000Z',
      name: 'Chikki',
      per100: const Nutrients(kcal: 520, protein: 15, carbs: 55, fat: 27),
      units: units,
      defaultUnit: FoodUnitKind.piece,
      defaultQty: 2,
    );

    test('become library foods with a custom id and grams', () {
      final def = custom(
        units: const [FoodUnit(FoodUnitKind.piece, 25)],
      ).toFoodDef();
      expect(def.id, 'custom:c1');
      expect(CustomFood.uidOf(def.id), 'c1');
      expect(CustomFood.uidOf('poha'), isNull);
      expect(def.source, FoodSource.custom);
      expect(def.category, FoodCategory.global);
      expect(def.units, const [
        FoodUnit.gram,
        FoodUnit(FoodUnitKind.piece, 25),
      ]);
      expect(def.defaultMeasure.grams, 25);

      final drink = custom(units: const [FoodUnit.ml]).toFoodDef();
      expect(drink.units, const [FoodUnit.ml], reason: 'already weighed');
    });

    test('round-trip through a row, ignoring bad units', () {
      final food = custom(units: const [FoodUnit(FoodUnitKind.katori, 150)]);
      final back = CustomFood.fromRow({...food.toMap(), 'id': 3});
      expect(back.toMap(), food.toMap());
      expect(back.units, food.units);

      const stored =
          '[{"kind":"piece","grams":30},{"kind":"spoonful","grams":5},'
          '{"kind":"cup","grams":0},{"kind":"bowl"}]';
      expect(CustomFood.decodeUnits(stored), const [
        FoodUnit(FoodUnitKind.piece, 30),
      ]);
      expect(CustomFood.decodeUnits('not json'), isEmpty);
      expect(CustomFood.decodeUnits(null), isEmpty);
    });
  });

  group('saved meals', () {
    test('items keep a compact snapshot of their values', () {
      const dal = FoodDef(
        id: 'dal',
        name: 'Dal',
        per100: Nutrients(kcal: 116, protein: 7, carbs: 16, fat: 3, fiber: 4),
        units: [FoodUnit.gram, FoodUnit(FoodUnitKind.katori, 150)],
      );
      final item = SavedMealItem.fromPlate(
        PlateItem.of(dal, unit: dal.unit(FoodUnitKind.katori), qty: 1),
      );
      expect(item.toJson(), {
        'food_id': 'dal',
        'name': 'Dal',
        'unit': 'katori',
        'qty': 1,
        'grams': 150,
        'kcal': 174,
        'protein': 10.5,
        'carbs': 24,
        'fat': 4.5,
        'fiber': 6,
      });

      final meal = SavedMeal(
        uid: 's1',
        ownerUid: 'u',
        createdAt: '2026-09-25T00:00:00.000Z',
        updatedAt: '2026-09-25T00:00:00.000Z',
        name: 'Dal chawal',
        mealType: MealType.lunch,
        items: [
          item,
          SavedMealItem.fromPlate(
            PlateItem.quick(
              name: 'Rice',
              nutrients: const Nutrients(kcal: 200),
            ),
          ),
        ],
      );
      final back = SavedMeal.fromRow({...meal.toMap(), 'id': 1});
      expect(back.toMap(), meal.toMap());
      expect(back.items.last.foodId, isNull);
      expect(back.items.last.unit, isNull);

      // Rebuilt from the food when it exists, from the snapshot otherwise.
      expect(back.items.first.toPlate(dal).food, dal);
      expect(back.items.first.toPlate(dal).grams, 150);
      final quick = back.items.first.toPlate(null);
      expect(quick.isQuick, isTrue);
      expect(quick.nutrients.kcal, 174);

      final untyped = SavedMeal.fromRow({
        ...meal.toMap(),
        'meal_type': null,
        'items': '[{"name":"Only a name"},{"qty":1}]',
      });
      expect(untyped.mealType, isNull);
      expect(untyped.items.single.name, 'Only a name');
    });
  });

  group('HealthActivityFramework', () {
    test('exposes a fixed 4-level path', () {
      expect(HealthActivityFramework.maxLevel, 4);
      expect(HealthActivityFramework.levels.length, 4);
      expect(HealthActivityFramework.forLevel(1).level, 1);
      expect(HealthActivityFramework.forLevel(4).level, 4);
    });

    test('clamps out-of-range levels', () {
      expect(HealthActivityFramework.forLevel(0).level, 1);
      expect(HealthActivityFramework.forLevel(99).level, 4);
    });

    test('requires increasing qualifying days per level', () {
      expect(HealthActivityFramework.daysRequiredForLevel(1), 7);
      expect(HealthActivityFramework.daysRequiredForLevel(2), 14);
      expect(HealthActivityFramework.daysRequiredForLevel(3), 20);
      // The max level has nothing left to earn.
      expect(HealthActivityFramework.daysRequiredForLevel(4), 0);
    });

    test('canLevelUp only when threshold met and below max level', () {
      expect(HealthActivityFramework.canLevelUp(1, 6), isFalse);
      expect(HealthActivityFramework.canLevelUp(1, 7), isTrue);
      // Max level can never level up further.
      expect(HealthActivityFramework.canLevelUp(4, 999), isFalse);
    });

    test('only sessions of 10+ minutes qualify', () {
      expect(HealthActivityFramework.isQualifyingSession(9), isFalse);
      expect(HealthActivityFramework.isQualifyingSession(10), isTrue);
      expect(HealthActivityFramework.isQualifyingSession(45), isTrue);
    });
  });
}
