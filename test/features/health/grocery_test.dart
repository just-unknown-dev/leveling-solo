import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/health/data/grocery_item.dart';
import 'package:leveling_solo/features/health/data/saved_meal.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/grocery.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/domain/meal_plan.dart';

// Foods as the library defines them (base unit last).
const banana = FoodDef(
  id: 'banana',
  name: 'Banana',
  per100: Nutrients(kcal: 89, protein: 1.1, carbs: 23, fat: 0.3, fiber: 2.6),
  category: FoodCategory.fruitsVeg,
  units: [
    FoodUnit(FoodUnitKind.small, 100),
    FoodUnit(FoodUnitKind.medium, 120),
    FoodUnit(FoodUnitKind.large, 140),
    FoodUnit.gram,
  ],
  defaultUnit: FoodUnitKind.medium,
  defaultQty: 1,
  diet: FoodDiet.veg,
  buy: FoodBuy(),
);

const milk = FoodDef(
  id: 'milk',
  name: 'Milk',
  per100: Nutrients(kcal: 62, protein: 3.2, carbs: 4.8, fat: 3.3),
  category: FoodCategory.drinks,
  units: [
    FoodUnit(FoodUnitKind.glass, 250),
    FoodUnit(FoodUnitKind.cup, 200),
    FoodUnit.ml,
  ],
  defaultUnit: FoodUnitKind.ml,
  diet: FoodDiet.veg,
  buy: FoodBuy(),
);

const curd = FoodDef(
  id: 'curd',
  name: 'Curd',
  per100: Nutrients(kcal: 60, protein: 3.1, carbs: 4.7, fat: 3.2),
  category: FoodCategory.protein,
  units: [
    FoodUnit(FoodUnitKind.katori, 150),
    FoodUnit(FoodUnitKind.tbsp, 15),
    FoodUnit.gram,
  ],
  diet: FoodDiet.veg,
  buy: FoodBuy(),
);

const almonds = FoodDef(
  id: 'almonds',
  name: 'Almonds',
  per100: Nutrients(kcal: 579, protein: 21, carbs: 22, fat: 50, fiber: 12),
  category: FoodCategory.protein,
  units: [
    FoodUnit(FoodUnitKind.piece, 1.2),
    FoodUnit(FoodUnitKind.katori, 40),
    FoodUnit.gram,
  ],
  diet: FoodDiet.veg,
  buy: FoodBuy(),
);

const bread = FoodDef(
  id: 'white_bread',
  name: 'White bread',
  per100: Nutrients(kcal: 265, protein: 9, carbs: 49, fat: 3.2, fiber: 2.7),
  category: FoodCategory.breadsRice,
  units: [FoodUnit(FoodUnitKind.slice, 25), FoodUnit.gram],
  defaultUnit: FoodUnitKind.slice,
  defaultQty: 1,
  diet: FoodDiet.veg,
  buy: FoodBuy(),
);

const boiledEgg = FoodDef(
  id: 'boiled_egg',
  name: 'Boiled egg',
  per100: Nutrients(kcal: 155, protein: 13, carbs: 1.1, fat: 11),
  category: FoodCategory.protein,
  units: [
    FoodUnit(FoodUnitKind.small, 40),
    FoodUnit(FoodUnitKind.medium, 50),
    FoodUnit(FoodUnitKind.large, 60),
    FoodUnit.gram,
  ],
  defaultUnit: FoodUnitKind.medium,
  defaultQty: 1,
  diet: FoodDiet.egg,
  buy: FoodBuy(as: 'Eggs'),
);

const omelette = FoodDef(
  id: 'omelette',
  name: 'Omelette',
  per100: Nutrients(kcal: 154, protein: 11, carbs: 0.6, fat: 12),
  category: FoodCategory.protein,
  units: [FoodUnit(FoodUnitKind.piece, 120), FoodUnit.gram],
  defaultUnit: FoodUnitKind.piece,
  defaultQty: 1,
  diet: FoodDiet.egg,
  buy: FoodBuy(as: 'Eggs', each: 2),
);

/// Measured by the katori (default 100 g): 2 eggs a katori.
const eggBhurji = FoodDef(
  id: 'egg_bhurji',
  name: 'Egg bhurji',
  per100: Nutrients(kcal: 200, protein: 13, carbs: 3, fat: 15),
  category: FoodCategory.protein,
  units: [FoodUnit(FoodUnitKind.katori, 100), FoodUnit.gram],
  diet: FoodDiet.egg,
  buy: FoodBuy(as: 'Eggs', each: 2),
);

const rajma = FoodDef(
  id: 'rajma',
  name: 'Rajma',
  per100: Nutrients(kcal: 140, protein: 7, carbs: 20, fat: 3, fiber: 6),
  category: FoodCategory.dals,
  units: [FoodUnit(FoodUnitKind.katori, 150), FoodUnit.gram],
  diet: FoodDiet.veg,
);

const jeeraRice = FoodDef(
  id: 'jeera_rice',
  name: 'Jeera rice',
  per100: Nutrients(kcal: 180, protein: 3.5, carbs: 32, fat: 4),
  category: FoodCategory.breadsRice,
  units: [FoodUnit(FoodUnitKind.katori, 150), FoodUnit.gram],
  diet: FoodDiet.veg,
);

const chilla = FoodDef(
  id: 'custom:c-1',
  name: 'Moong chilla',
  per100: Nutrients(kcal: 180, protein: 11),
  units: [FoodUnit.gram, FoodUnit(FoodUnitKind.piece, 70)],
  defaultUnit: FoodUnitKind.piece,
  defaultQty: 1,
  source: FoodSource.custom,
);

const foods = [
  banana,
  milk,
  curd,
  almonds,
  bread,
  boiledEgg,
  omelette,
  eggBhurji,
  rajma,
  jeeraRice,
  chilla,
];

FoodDef? lookup(String id) {
  for (final food in foods) {
    if (food.id == id) return food;
  }
  return null;
}

/// [qty] of [food]'s [kind] (its default measure when null), as planned.
SavedMealItem planned(FoodDef food, double qty, [FoodUnitKind? kind]) =>
    SavedMealItem.fromPlate(
      PlateItem.of(
        food,
        unit: kind == null ? food.defaultMeasure : food.unit(kind),
        qty: qty,
      ),
    );

SavedMealItem quick(String name) => SavedMealItem.fromPlate(
  PlateItem.quick(name: name, nutrients: const Nutrients(kcal: 90)),
);

void main() {
  final week = IsoWeek(2026, 40);
  final monday = week.monday;

  /// Day plans from Monday: each entry is one day's meals.
  List<DayPlan> days(List<Map<MealType, List<SavedMealItem>>> meals) => [
    for (var i = 0; i < meals.length; i++)
      resolveDayPlan(monday.addDays(i), weekly: meals[i]),
  ];

  List<DayPlan> everyDay(int count, Map<MealType, List<SavedMealItem>> meals) =>
      days(List.filled(count, meals));

  GroceryList build(
    List<DayPlan> plans, {
    LocalDate? from,
    List<GroceryItem> stored = const [],
  }) => Grocery.build(
    week: week,
    from: from ?? monday,
    days: plans,
    lookup: lookup,
    stored: stored,
  );

  GroceryLine line(GroceryList list, String key) =>
      [...list.buy, ...list.cook, ...list.mine].firstWhere((l) => l.key == key);

  group('buy', () {
    test('bananas planned as 1 medium on 6 days: 6 medium', () {
      final list = build(
        everyDay(6, {
          MealType.breakfast: [planned(banana, 1)],
        }),
      );
      final bananas = list.buy.single;
      expect(bananas.key, 'f:banana');
      expect(bananas.name, 'Banana');
      expect(bananas.foodId, 'banana');
      expect(bananas.section, GrocerySection.buy);
      expect(bananas.amount!.isCount, isTrue);
      expect(bananas.amount!.qty, 6);
      expect(bananas.amount!.unit, FoodUnitKind.medium);
      expect(bananas.amount!.key, 'n:6.0:medium');
      expect(list.cook, isEmpty);
    });

    test('counted foods add up pieces whatever their size, and weights '
        'convert into the default measure (rounded up)', () {
      final list = build(
        days([
          {
            MealType.breakfast: [planned(banana, 1, FoodUnitKind.small)],
            MealType.snack: [planned(banana, 1, FoodUnitKind.large)],
          },
          {
            // 150 g is 1.25 medium bananas.
            MealType.breakfast: [planned(banana, 150, FoodUnitKind.gram)],
          },
        ]),
      );
      expect(list.buy.single.amount!.key, 'n:4.0:medium');
    });

    test('milk, 1 glass on 6 days: 1500 ml', () {
      final list = build(
        everyDay(6, {
          MealType.breakfast: [planned(milk, 1, FoodUnitKind.glass)],
        }),
      );
      final amount = list.buy.single.amount!;
      expect(amount.isCount, isFalse);
      expect(amount.liquid, isTrue);
      expect(amount.grams, 1500);
      expect(amount.key, 'ml:1500');
    });

    test('curd, 1 katori on 5 days: 750 g', () {
      final list = build(
        everyDay(5, {
          MealType.lunch: [planned(curd, 1, FoodUnitKind.katori)],
        }),
      );
      final amount = list.buy.single.amount!;
      expect(amount.liquid, isFalse);
      expect(amount.grams, 750);
      expect(amount.key, 'g:750');
    });

    test('almonds (weighed by default) are bought by weight', () {
      final list = build(
        everyDay(3, {
          // 10 almonds = 12 g a day, 36 g in all.
          MealType.snack: [planned(almonds, 10, FoodUnitKind.piece)],
        }),
      );
      final amount = list.buy.single.amount!;
      expect(amount.isCount, isFalse);
      expect(amount.grams, 40, reason: '36 g rounded up to the next 10 g');
    });

    test('bread by slices', () {
      final list = build(
        everyDay(6, {
          MealType.breakfast: [planned(bread, 2)],
        }),
      );
      expect(list.buy.single.amount!.key, 'n:12.0:slice');
      expect(list.buy.single.name, 'White bread');
    });

    test('boiled eggs and omelettes are bought as eggs', () {
      final list = build(
        days([
          {
            MealType.breakfast: [planned(boiledEgg, 1)],
          },
          {
            MealType.breakfast: [planned(boiledEgg, 1)],
          },
          {
            MealType.breakfast: [planned(boiledEgg, 1)],
          },
          {
            MealType.breakfast: [planned(omelette, 1)],
          },
          {
            MealType.dinner: [planned(omelette, 1)],
          },
        ]),
      );
      final eggs = list.buy.single;
      expect(eggs.key, 'b:eggs');
      expect(eggs.name, 'Eggs');
      expect(eggs.foodId, isNull);
      expect(eggs.amount!.qty, 7, reason: '3 × 1 + 2 × 2');
      expect(eggs.amount!.unit, FoodUnitKind.piece);
    });

    test('eggs follow the dish measure when it is not counted', () {
      final list = build(
        days([
          {
            MealType.breakfast: [planned(eggBhurji, 2, FoodUnitKind.katori)],
          },
          {
            MealType.breakfast: [planned(eggBhurji, 150, FoodUnitKind.gram)],
          },
          {
            MealType.breakfast: [planned(boiledEgg, 1, FoodUnitKind.large)],
          },
        ]),
      );
      final eggs = list.buy.single;
      expect(
        eggs.amount!.qty,
        8,
        reason: '2 katoris × 2 + 150 g (1.5 katoris) × 2 + 1 large egg',
      );
    });

    test('lines are sorted by name', () {
      final list = build(
        everyDay(1, {
          MealType.breakfast: [
            planned(milk, 1, FoodUnitKind.glass),
            planned(banana, 1),
            planned(curd, 1, FoodUnitKind.katori),
          ],
        }),
      );
      expect(list.buy.map((l) => l.name), ['Banana', 'Curd', 'Milk']);
    });
  });

  group('cook', () {
    test('dishes count the planned meals that include them', () {
      final list = build(
        days([
          {
            MealType.lunch: [planned(rajma, 1, FoodUnitKind.katori)],
            MealType.dinner: [
              planned(rajma, 1, FoodUnitKind.katori),
              planned(jeeraRice, 1, FoodUnitKind.katori),
            ],
          },
          {
            // Twice in one meal is still one meal.
            MealType.lunch: [
              planned(rajma, 1, FoodUnitKind.katori),
              planned(rajma, 50, FoodUnitKind.gram),
            ],
          },
        ]),
      );
      expect(list.buy, isEmpty);
      expect(list.cook.map((l) => (l.name, l.times)), [
        ('Rajma', 3),
        ('Jeera rice', 1),
      ]);
      expect(list.cook.first.key, 'f:rajma');
      expect(list.cook.first.amount, isNull);
    });

    test('quick items, custom foods and foods no longer in the library '
        'are to cook', () {
      final gone = SavedMealItem(
        foodId: 'retired_dish',
        name: 'Retired dish',
        unit: FoodUnitKind.piece,
        qty: 1,
        grams: 100,
      );
      final list = build(
        everyDay(2, {
          MealType.snack: [quick('Masala  Chai'), quick('masala chai')],
          MealType.breakfast: [planned(chilla, 2), gone],
        }),
      );
      expect(line(list, 'q:masala chai').times, 2);
      expect(line(list, 'q:masala chai').name, 'Masala  Chai');
      expect(line(list, 'q:masala chai').foodId, isNull);
      expect(line(list, 'f:custom:c-1').name, 'Moong chilla');
      expect(line(list, 'f:custom:c-1').times, 2);
      expect(line(list, 'f:retired_dish').name, 'Retired dish');
      expect(list.cook.every((l) => l.section == GrocerySection.cook), isTrue);
    });
  });

  group('keys and rounding', () {
    test('names in keys are normalised and safe as document ids', () {
      expect(Grocery.quickKey('  Masala / Chai  '), 'q:masala chai');
      expect(Grocery.buyAsKey('Eggs'), 'b:eggs');
      expect(Grocery.foodKey('custom:abc'), 'f:custom:abc');
      expect(Grocery.userKey('0192'), 'c:0192');
      final long = Grocery.quickKey('x' * 100);
      expect(long.length, 2 + Grocery.maxKeyNameLength);
    });

    test('amounts round up', () {
      expect(Grocery.roundUpWeight(0), 0);
      expect(Grocery.roundUpWeight(12), 20);
      expect(Grocery.roundUpWeight(100), 100);
      expect(Grocery.roundUpWeight(101), 150);
      expect(Grocery.roundUpWeight(750.0000001), 750);
      expect(Grocery.roundUpWeight(1480), 1500);
      expect(Grocery.roundUpCount(0), 0);
      expect(Grocery.roundUpCount(0.2), 1);
      expect(Grocery.roundUpCount(6.0000000001), 6);
      expect(Grocery.roundUpCount(6.1), 7);
    });
  });

  group('the week and ticks', () {
    GroceryItem stored(
      String lineKey, {
      String? amount,
      String? name,
      bool checked = true,
      String createdAt = '2026-09-28T09:00:00.000Z',
    }) => GroceryItem(
      uid: GroceryItem.uidFor(week.key, lineKey),
      ownerUid: 'u',
      createdAt: createdAt,
      updatedAt: createdAt,
      week: week.key,
      lineKey: lineKey,
      name: name,
      amount: amount,
      checked: checked,
    );

    final bananaWeek = everyDay(7, {
      MealType.breakfast: [planned(banana, 1)],
      MealType.lunch: [planned(rajma, 1, FoodUnitKind.katori)],
    });

    test('only days from [from] to Sunday count', () {
      final list = build(bananaWeek, from: monday.addDays(2));
      expect(list.from, monday.addDays(2));
      expect(list.to, week.sunday);
      expect(list.buy.single.amount!.qty, 5, reason: 'Wednesday to Sunday');
      expect(list.cook.single.times, 5);
    });

    test('a tick holds while the amount is the same', () {
      final list = build(
        bananaWeek,
        stored: [
          stored('f:banana', amount: 'n:7.0:medium'),
          stored('f:rajma'),
        ],
      );
      expect(line(list, 'f:banana').checked, isTrue);
      expect(
        line(list, 'f:banana').uid,
        GroceryItem.uidFor(week.key, 'f:banana'),
      );
      expect(line(list, 'f:rajma').checked, isTrue);
    });

    test('a changed amount shows the line unticked', () {
      final list = build(
        bananaWeek,
        stored: [stored('f:banana', amount: 'n:6.0:medium')],
      );
      expect(line(list, 'f:banana').checked, isFalse);
      expect(line(list, 'f:banana').uid, isNotNull);
      final unticked = build(
        bananaWeek,
        stored: [stored('f:banana', amount: 'n:7.0:medium', checked: false)],
      );
      expect(line(unticked, 'f:banana').checked, isFalse);
    });

    test("the user's own lines, in the order they were added", () {
      final list = build(
        const [],
        stored: [
          stored(
            'c:2',
            name: 'Dish soap',
            amount: '2 packs',
            checked: false,
            createdAt: '2026-09-28T10:00:00.000Z',
          ),
          stored('c:1', name: 'Atta', createdAt: '2026-09-28T09:00:00.000Z'),
          // A tick on a line no longer planned is ignored.
          stored('f:milk', amount: 'ml:1500'),
        ],
      );
      expect(list.buy, isEmpty);
      expect(list.mine.map((l) => l.name), ['Atta', 'Dish soap']);
      expect(list.mine.first.checked, isTrue);
      expect(list.mine.last.note, '2 packs');
      expect(list.mine.last.section, GrocerySection.mine);
      expect(list.mine.last.uid, GroceryItem.uidFor(week.key, 'c:2'));
      expect(list.isEmpty, isFalse);
    });
  });
}
