import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';

import '../../support/harness.dart';

const banana = FoodDef(
  id: 'banana',
  name: 'Banana',
  per100: Nutrients(kcal: 89, protein: 1.1, carbs: 23, fat: 0.3, fiber: 2.6),
  category: FoodCategory.fruitsVeg,
  units: [FoodUnit.gram, FoodUnit(FoodUnitKind.medium, 118)],
  defaultUnit: FoodUnitKind.medium,
  defaultQty: 1,
);

const roti = FoodDef(
  id: 'roti',
  name: 'Roti',
  per100: Nutrients(kcal: 297, protein: 9.6, carbs: 55, fat: 3.7, fiber: 9.7),
  category: FoodCategory.breadsRice,
  units: [FoodUnit.gram, FoodUnit(FoodUnitKind.piece, 40)],
  defaultUnit: FoodUnitKind.piece,
  defaultQty: 1,
);

const dal = FoodDef(
  id: 'dal',
  name: 'Dal',
  per100: Nutrients(kcal: 116, protein: 7, carbs: 16, fat: 3, fiber: 4),
  category: FoodCategory.dals,
  units: [FoodUnit.gram, FoodUnit(FoodUnitKind.katori, 150)],
  defaultUnit: FoodUnitKind.katori,
  defaultQty: 1,
);

const library = {'banana': banana, 'roti': roti, 'dal': dal};

FoodDef? lookup(String id) => library[id];

PlateItem piece(FoodDef food, double qty) =>
    PlateItem.of(food, unit: food.units.last, qty: qty);

List<PlateItem> thali() => [piece(roti, 2), piece(dal, 1), piece(banana, 1)];

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());

  List<String> foodLedger() => [
    for (final e in h.xp.allEntries)
      if (e.id.startsWith('food:')) e.id,
  ];

  group('logging a plate', () {
    test('stores every item with its amount under one meal', () async {
      final mealId = await h.health.logPlate([
        ...thali(),
        PlateItem.quick(
          name: 'Pickle',
          nutrients: const Nutrients(kcal: 20.4, fat: 1.6),
        ),
      ], mealType: MealType.lunch);

      final entries = h.health.todayFood.value;
      expect(entries.map((e) => e.name), ['Roti', 'Dal', 'Banana', 'Pickle']);
      expect(entries.first.uid, mealId, reason: 'the first item names it');
      expect(entries.map((e) => e.mealId).toSet(), {mealId});
      expect(entries.map((e) => e.mealType).toSet(), {MealType.lunch});

      final rotis = entries.first;
      expect(rotis.foodId, 'roti');
      expect(rotis.unit, 'piece');
      expect(rotis.unitKind, FoodUnitKind.piece);
      expect(rotis.qty, 2);
      expect(rotis.grams, 80);
      expect(rotis.calories, 238, reason: '297 kcal/100 g × 80 g, rounded');
      expect(rotis.protein, 8);
      expect(rotis.fiber, 8);

      final pickle = entries.last;
      expect(pickle.isQuick, isTrue);
      expect(pickle.foodId, isNull);
      expect(pickle.unit, isNull);
      expect(pickle.qty, isNull);
      expect(pickle.grams, 0);
      expect(pickle.calories, 20);
      expect(pickle.fat, 2);

      expect(h.health.fiberToday, 8 + 6 + 3 + 0);
      expect(h.health.mealsToday, 1);
    });

    test('a meal can be logged on another day', () async {
      final yesterday = h.clock.today().addDays(-1);
      final mealId = await h.health.logPlate(
        thali(),
        mealType: MealType.dinner,
        date: yesterday,
      );
      expect(h.health.todayFood.value, isEmpty);
      final meals = await h.health.mealsFor(yesterday);
      expect(meals.single.mealId, mealId);
      expect(meals.single.entries, hasLength(3));
      expect(h.totalXp, 5);
    });

    test('rejects an empty plate and out-of-range amounts', () async {
      await expectLater(
        h.health.logPlate(const [], mealType: MealType.snack),
        throwsArgumentError,
      );
      await expectLater(
        h.health.logPlate([
          piece(roti, 1),
          piece(roti, 101),
        ], mealType: MealType.snack),
        throwsArgumentError,
      );
      expect(h.health.todayFood.value, isEmpty, reason: 'nothing half-logged');

      // Up to 5 kg by weight is fine.
      await h.health.logPlate([
        PlateItem.of(dal, unit: FoodUnit.gram, qty: 450),
      ], mealType: MealType.snack);
      expect(h.health.todayFood.value.single.qty, 450);
    });
  });

  group('XP: one meal is one food log', () {
    test('a three-item meal earns one ledger entry', () async {
      final mealId = await h.health.logPlate(thali(), mealType: MealType.lunch);
      expect(foodLedger(), ['food:$mealId']);
      expect(h.totalXp, 5);
    });

    test('two meals earn two', () async {
      final a = await h.health.logPlate(thali(), mealType: MealType.lunch);
      final b = await h.health.logPlate([
        piece(banana, 2),
      ], mealType: MealType.snack);
      expect(foodLedger()..sort(), ['food:$a', 'food:$b']..sort());
      expect(h.totalXp, 10);
    });

    test('single items logged the old way still earn per entry', () async {
      await h.health.addFood(name: 'Tea', calories: 40, protein: 1);
      await h.health.addFood(name: 'Biscuit', calories: 60, protein: 1);
      final uids = h.health.todayFood.value.map((e) => e.uid);
      expect(foodLedger()..sort(), [for (final u in uids) 'food:$u']..sort());
      expect(h.totalXp, 10);
    });

    test('the daily cap applies per meal', () async {
      for (var i = 0; i < 8; i++) {
        await h.health.logPlate(thali(), mealType: MealType.snack);
      }
      expect(h.health.todayFood.value, hasLength(24));
      expect(h.health.mealsToday, 8);
      expect(foodLedger(), hasLength(6));
      expect(h.totalXp, 6 * 5);
    });

    test(
      'deleting some items keeps the meal; the last one revokes it',
      () async {
        final mealId = await h.health.logPlate(
          thali(),
          mealType: MealType.lunch,
        );
        final entries = h.health.todayFood.value;

        await h.health.deleteFood(entries.first); // the item named by mealId
        await h.health.deleteFood(entries[1]);
        expect(foodLedger(), ['food:$mealId']);
        expect(h.totalXp, 5);
        expect(h.health.todayMeals.value.single.entries.single.name, 'Banana');

        await h.health.deleteFood(entries.last);
        expect(foodLedger(), isEmpty);
        expect(h.totalXp, 0);

        await h.health.restoreFood(entries[1]);
        expect(foodLedger(), ['food:$mealId'], reason: 'the meal is back');
      },
    );

    test('deleting a meal removes all of it; undo brings it back', () async {
      final mealId = await h.health.logPlate(thali(), mealType: MealType.lunch);
      await h.health.addFood(name: 'Tea', calories: 40, protein: 1);

      final deleted = await h.health.deleteMeal(mealId);
      expect(deleted, hasLength(3));
      expect(h.health.todayFood.value.single.name, 'Tea');
      expect(h.totalXp, 5);

      await h.health.restoreMeal(deleted);
      expect(h.health.todayFood.value, hasLength(4));
      expect(foodLedger(), contains('food:$mealId'));
      expect(h.totalXp, 10);

      // A single legacy item is a meal of its own.
      final tea = h.health.todayFood.value.firstWhere((e) => e.name == 'Tea');
      expect(await h.health.deleteMeal(tea.uid), hasLength(1));
      expect(h.totalXp, 5);
    });

    test('the boss and achievements count meals, not items', () async {
      // Monday of 2026-W39.
      h = await Harness.create(now: DateTime(2026, 9, 21, 9));
      await h.health.logPlate(thali(), mealType: MealType.breakfast);
      await h.settle();
      await h.achievements.evaluate();
      await h.boss.load();

      expect(h.boss.state.value.hits, hasLength(1));
      expect(h.boss.state.value.hp, 100 - 4);
      expect(h.achievements.facts.value.meals, 1);

      await h.health.logPlate([
        piece(banana, 1),
        piece(roti, 1),
      ], mealType: MealType.snack);
      await h.settle();
      await h.achievements.evaluate();
      await h.boss.load();
      expect(h.boss.state.value.hits, hasLength(2));
      expect(h.achievements.facts.value.meals, 2);
    });
  });

  group('editing', () {
    test(
      'changes the amount, values and meal type, keeping the meal',
      () async {
        final mealId = await h.health.logPlate(
          thali(),
          mealType: MealType.lunch,
        );
        final rotis = h.health.todayFood.value.first;

        h.advanceMinutes(5);
        await h.health.updateEntry(
          rotis,
          item: piece(roti, 3),
          mealType: MealType.dinner,
        );
        final edited = h.health.todayFood.value.firstWhere(
          (e) => e.uid == rotis.uid,
        );
        expect(edited.qty, 3);
        expect(edited.grams, 120);
        expect(edited.calories, 356);
        expect(edited.mealType, MealType.dinner);
        expect(edited.mealId, mealId);
        expect(edited.createdAt, rotis.createdAt);
        expect(edited.updatedAt, isNot(rotis.updatedAt));
        expect(edited.synced, isFalse);
        expect(h.health.todayFood.value, hasLength(3));
        expect(foodLedger(), ['food:$mealId']);
        expect(h.totalXp, 5);

        // Another food, or typed values, replace the item's food.
        await h.health.updateEntry(
          edited,
          item: PlateItem.quick(
            name: 'Paratha',
            nutrients: const Nutrients(kcal: 300, protein: 6),
          ),
        );
        final quick = h.health.todayFood.value.first;
        expect(quick.name, 'Paratha');
        expect(quick.foodId, isNull);
        expect(quick.unit, isNull);
        expect(quick.grams, 0);
        expect(quick.mealType, MealType.dinner, reason: 'unchanged');
      },
    );

    test('moves a whole meal to another meal type', () async {
      final mealId = await h.health.logPlate(thali(), mealType: MealType.lunch);
      await h.health.setMealType(mealId, MealType.dinner);
      expect(h.health.todayMeals.value.single.mealType, MealType.dinner);
      expect(h.health.todayFood.value.map((e) => e.mealType).toSet(), {
        MealType.dinner,
      });
    });

    test('a deleted entry is not revived by an edit', () async {
      await h.health.logPlate([piece(banana, 1)], mealType: MealType.snack);
      final entry = h.health.todayFood.value.single;
      await h.health.deleteFood(entry);
      await h.health.updateEntry(entry, mealType: MealType.lunch);
      expect(h.health.todayFood.value, isEmpty);
    });
  });

  group('meal groups', () {
    test('group today by meal, in logging order, with totals', () async {
      final lunch = await h.health.logPlate(thali(), mealType: MealType.lunch);
      h.advanceMinutes(90);
      await h.health.addFood(name: 'Tea', calories: 40, protein: 1, fiber: 0);

      final meals = h.health.todayMeals.value;
      expect(meals, hasLength(2));
      expect(meals.first.mealId, lunch);
      expect(meals.first.mealType, MealType.lunch);
      expect(meals.first.entries.map((e) => e.name), ['Roti', 'Dal', 'Banana']);
      expect(meals.first.isSingle, isFalse);
      expect(
        meals.first.totals.kcal,
        meals.first.entries.fold<int>(0, (sum, e) => sum + e.calories),
      );
      expect(
        meals.first.loggedAt,
        h.clock.now().subtract(const Duration(minutes: 90)),
      );
      expect(meals.last.isSingle, isTrue);
      expect(meals.last.entries.single.name, 'Tea');
      expect(meals.last.mealId, meals.last.entries.single.uid);
    });
  });

  group('fibre', () {
    test('has a synced daily target, 30 g by default', () async {
      expect(h.health.fiberTarget.value, 30);
      expect(
        StorageKeys.syncedSettings,
        contains(StorageKeys.dailyFiberTarget),
      );

      await h.health.setFiberTarget(35);
      expect(h.health.fiberTarget.value, 35);
      expect(await h.kv.readInt(StorageKeys.dailyFiberTarget), 35);

      await h.health.setTargets(calories: 1800, protein: 100, fiber: 28);
      await h.health.load();
      expect(h.health.fiberTarget.value, 28);
      expect(h.health.calorieTarget.value, 1800);

      await h.health.logPlate([piece(dal, 1)], mealType: MealType.lunch);
      expect(h.health.fiberToday, 6);
      expect(h.health.fiberFraction, closeTo(6 / 28, 1e-9));
    });
  });

  group('recent foods', () {
    test('carry the last unit and amount, and log again', () async {
      await h.health.logPlate([piece(roti, 2)], mealType: MealType.lunch);
      h.advanceMinutes(1);
      await h.health.logPlate([piece(roti, 3)], mealType: MealType.dinner);
      h.advanceMinutes(1);
      await h.health.addFood(name: 'Lassi', calories: 180, protein: 6);

      final recent = await h.health.recentFoods();
      expect(recent.map((e) => e.name), ['Lassi', 'Roti']);
      final rotis = recent.last;
      expect(rotis.foodId, 'roti');
      expect(rotis.unit, 'piece');
      expect(rotis.qty, 3, reason: 'the latest amount');

      final again = h.health.plateFor(rotis, lookup);
      expect(again.food, roti);
      expect(again.unit.kind, FoodUnitKind.piece);
      expect(again.qty, 3);

      final lassi = h.health.plateFor(recent.first, lookup);
      expect(lassi.isQuick, isTrue);
      expect(lassi.nutrients.kcal, 180);
      expect(lassi.nutrients.protein, 6);

      // A food that is no longer in the library logs its stored values.
      final gone = h.health.plateFor(rotis, (_) => null);
      expect(gone.isQuick, isTrue);
      expect(gone.name, 'Roti');
      expect(gone.nutrients.kcal, rotis.calories);
    });
  });

  group('custom foods', () {
    Future<FoodDef> chikki() => h.health.saveCustomFood(
      name: '  Peanut chikki ',
      per100: const Nutrients(
        kcal: 520,
        protein: 15,
        carbs: 55,
        fat: 27,
        fiber: 5,
      ),
      units: const [FoodUnit(FoodUnitKind.piece, 25)],
      defaultUnit: FoodUnitKind.piece,
      defaultQty: 2,
    );

    test('join the library as custom foods', () async {
      final food = await chikki();
      expect(food.id, startsWith('custom:'));
      expect(food.name, 'Peanut chikki');
      expect(food.source, FoodSource.custom);
      expect(food.category, FoodCategory.global);
      expect(food.units.map((u) => u.kind), [
        FoodUnitKind.gram,
        FoodUnitKind.piece,
      ]);
      expect(food.defaultMeasure, const FoodUnit(FoodUnitKind.piece, 25));
      expect(food.defaultQty, 2);
      expect(h.health.customFoods.value, [isA<FoodDef>()]);
      expect(h.health.customFood(food.id)?.name, 'Peanut chikki');

      final item = PlateItem.of(food);
      expect(item.grams, 50);
      await h.health.logPlate([item], mealType: MealType.snack);
      expect(h.health.todayFood.value.single.foodId, food.id);
      expect(h.health.todayFood.value.single.calories, 260);
    });

    test('can be edited, deleted and restored', () async {
      final food = await chikki();
      final edited = await h.health.saveCustomFood(
        id: food.id,
        name: 'Til chikki',
        per100: const Nutrients(kcal: 500, protein: 12),
      );
      expect(edited.id, food.id);
      expect(h.health.customFoods.value.single.name, 'Til chikki');
      expect(h.health.customFoods.value.single.units, [FoodUnit.gram]);

      await h.health.deleteCustomFood(food.id);
      expect(h.health.customFoods.value, isEmpty);
      await h.health.restoreCustomFood(food.id);
      expect(h.health.customFoods.value.single.id, food.id);
    });

    test('reject values outside the cloud bounds', () async {
      Future<FoodDef> save(Nutrients per100, {String name = 'X'}) =>
          h.health.saveCustomFood(name: name, per100: per100);
      await expectLater(save(const Nutrients(kcal: 901)), throwsArgumentError);
      await expectLater(
        save(const Nutrients(kcal: 100, protein: 101)),
        throwsArgumentError,
      );
      await expectLater(
        save(const Nutrients(kcal: 100, fiber: -1)),
        throwsArgumentError,
      );
      await expectLater(
        save(const Nutrients(kcal: 100), name: 'x' * 81),
        throwsArgumentError,
      );
      await expectLater(
        save(const Nutrients(), name: ' '),
        throwsArgumentError,
      );
      expect(h.health.customFoods.value, isEmpty);
    });
  });

  group('saved meals', () {
    test('log again in one tap', () async {
      final meal = await h.health.saveMeal(' My usual breakfast ', [
        piece(roti, 2),
        PlateItem.quick(
          name: 'Chai',
          nutrients: const Nutrients(kcal: 80, protein: 2),
        ),
      ], mealType: MealType.breakfast);
      expect(meal.name, 'My usual breakfast');
      expect(h.health.savedMeals.value.single.uid, meal.uid);
      expect(meal.items.first.foodId, 'roti');
      expect(meal.items.first.unit, FoodUnitKind.piece);
      expect(meal.items.first.qty, 2);

      final mealId = await h.health.logSavedMeal(meal, lookup);
      final entries = h.health.todayFood.value;
      expect(entries.map((e) => e.name), ['Roti', 'Chai']);
      expect(entries.map((e) => e.mealType).toSet(), {MealType.breakfast});
      expect(entries.first.qty, 2);
      expect(foodLedger(), ['food:$mealId']);
    });

    test('rebuild from current foods, or from the snapshot', () async {
      final custom = await h.health.saveCustomFood(
        name: 'Sprouts salad',
        per100: const Nutrients(kcal: 120, protein: 9, fiber: 5),
        units: const [FoodUnit(FoodUnitKind.bowl, 150)],
      );
      final meal = await h.health.saveMeal('Lunch box', [
        PlateItem.of(custom, unit: custom.unit(FoodUnitKind.bowl), qty: 1),
        piece(dal, 1),
      ]);
      FoodDef? both(String id) => h.health.customFood(id) ?? lookup(id);

      final plates = h.health.platesFor(meal, both);
      expect(plates.map((p) => p.isQuick), [false, false]);
      expect(plates.first.food?.id, custom.id);
      expect(plates.first.grams, 150);

      // The custom food is deleted: its item logs from the snapshot.
      await h.health.deleteCustomFood(custom.id);
      final after = h.health.platesFor(meal, both);
      expect(after.first.isQuick, isTrue);
      expect(after.first.name, 'Sprouts salad');
      expect(after.first.nutrients.kcal, 180);
      expect(after.first.nutrients.fiber, closeTo(7.5, 0.05));
      expect(after.last.food, dal);

      final mealId = await h.health.logSavedMeal(
        meal,
        both,
        mealType: MealType.lunch,
      );
      expect(h.health.todayMeals.value.single.mealId, mealId);
      expect(h.health.todayFood.value.first.calories, 180);
    });

    test('can be renamed, deleted and restored', () async {
      final meal = await h.health.saveMeal('Snack', [piece(banana, 1)]);
      await h.health.saveMeal('Fruit', [piece(banana, 2)], uid: meal.uid);
      final renamed = h.health.savedMeals.value.single;
      expect(renamed.uid, meal.uid);
      expect(renamed.name, 'Fruit');
      expect(renamed.items.single.qty, 2);
      expect(renamed.mealType, isNull);

      await h.health.deleteSavedMeal(meal.uid);
      expect(h.health.savedMeals.value, isEmpty);
      await h.health.restoreSavedMeal(meal.uid);
      expect(h.health.savedMeals.value.single.uid, meal.uid);

      await expectLater(
        h.health.saveMeal('Empty', const []),
        throwsArgumentError,
      );
    });
  });
}
