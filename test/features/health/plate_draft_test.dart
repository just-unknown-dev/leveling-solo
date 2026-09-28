import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/state/plate_draft.dart';
import 'package:leveling_solo/features/health/ui/food/food_format.dart';
import 'package:leveling_solo/l10n/l10n.dart';

const roti = FoodDef(
  id: 'roti',
  name: 'Roti',
  per100: Nutrients(kcal: 258, protein: 9, carbs: 50, fat: 4, fiber: 7),
  category: FoodCategory.breadsRice,
  units: [
    FoodUnit(FoodUnitKind.small, 30),
    FoodUnit(FoodUnitKind.medium, 40),
    FoodUnit(FoodUnitKind.large, 50),
    FoodUnit.gram,
  ],
  defaultUnit: FoodUnitKind.medium,
  defaultQty: 1,
);

const dal = FoodDef(
  id: 'dal',
  name: 'Dal',
  per100: Nutrients(kcal: 116, protein: 7, carbs: 16, fat: 3, fiber: 4),
  category: FoodCategory.dals,
  units: [FoodUnit(FoodUnitKind.bowl, 250), FoodUnit.gram],
);

const lassi = FoodDef(
  id: 'lassi',
  name: 'Lassi',
  per100: Nutrients(kcal: 90, protein: 3, carbs: 14, fat: 2.5),
  category: FoodCategory.drinks,
  units: [FoodUnit(FoodUnitKind.glass, 250), FoodUnit.ml],
  defaultUnit: FoodUnitKind.ml,
);

void main() {
  group('PlateDraft', () {
    test('the same food in the same measure joins one item', () {
      final plate = PlateDraft(mealType: MealType.lunch)
        ..add(PlateItem.of(roti))
        ..add(PlateItem.of(roti))
        ..add(PlateItem.of(dal));
      expect(plate.length, 2);
      expect(plate.items.value.first.qty, 2);
      expect(plate.items.value.first.grams, 80);

      // Another measure is another row.
      plate.add(PlateItem.of(roti, unit: FoodUnit.gram, qty: 30));
      expect(plate.length, 3);
      expect(plate.totals.kcal, closeTo(258 * 1.1 + 116, 0.001));
    });

    test('quick items never merge', () {
      final plate = PlateDraft(mealType: MealType.snack);
      final pickle = PlateItem.quick(
        name: 'Pickle',
        nutrients: const Nutrients(kcal: 20),
      );
      plate
        ..add(pickle)
        ..add(PlateItem.quick(name: 'Pickle', nutrients: pickle.nutrients));
      expect(plate.length, 2);
    });

    test('replaces and removes items by identity', () {
      final plate = PlateDraft(mealType: MealType.lunch)
        ..add(PlateItem.of(roti))
        ..add(PlateItem.of(dal));
      final first = plate.items.value.first;
      plate.replace(first, first.withAmount(roti.unit(FoodUnitKind.large)!, 1));
      expect(plate.items.value.first.grams, 50);
      plate.remove(plate.items.value.last);
      expect(plate.items.value.map((i) => i.name), ['Roti']);
      plate.clear();
      expect(plate.isEmpty, isTrue);
    });

    group('pristine', () {
      PlateDraft prefilled() => PlateDraft(mealType: MealType.lunch)
        ..prefill([PlateItem.of(roti), PlateItem.of(roti), PlateItem.of(dal)]);

      test('only after a prefill, which keeps the items as they are', () {
        final plate = PlateDraft(mealType: MealType.lunch);
        expect(plate.pristine, isFalse);
        plate.add(PlateItem.of(roti));
        expect(plate.pristine, isFalse);

        final start = prefilled();
        expect(start.pristine, isTrue);
        expect(start.length, 3, reason: 'a prefill never merges');
        expect(start.items.value.map((i) => i.food!.id), [
          'roti',
          'roti',
          'dal',
        ]);
      });

      test('any change clears it', () {
        final changes = <String, void Function(PlateDraft plate)>{
          'add': (p) => p.add(PlateItem.of(dal)),
          'addAll': (p) => p.addAll([PlateItem.of(roti)]),
          'replace': (p) => p.replace(
            p.items.value.first,
            p.items.value.first.withAmount(roti.unit(FoodUnitKind.large)!, 1),
          ),
          'remove': (p) => p.remove(p.items.value.last),
          'clear': (p) => p.clear(),
          'meal': (p) => p.mealType.value = MealType.dinner,
          'items': (p) => p.items.value = [...p.items.value],
        };
        for (final MapEntry(key: name, value: change) in changes.entries) {
          final plate = prefilled();
          change(plate);
          expect(plate.pristine, isFalse, reason: name);
        }

        // Changing back by hand still counts as a change.
        final plate = prefilled()..mealType.value = MealType.dinner;
        plate.mealType.value = MealType.lunch;
        expect(plate.pristine, isFalse, reason: 'meal changed and back');
        final other = prefilled();
        final item = other.items.value.last;
        other
          ..remove(item)
          ..add(item);
        expect(other.pristine, isFalse, reason: 'item removed and back');

        // Setting the same meal is no change.
        final same = prefilled()..mealType.value = MealType.lunch;
        expect(same.pristine, isTrue);
      });

      test('a replace of an item not on the plate changes nothing', () {
        final plate = prefilled()
          ..replace(PlateItem.of(dal), PlateItem.of(roti));
        expect(plate.pristine, isTrue);
      });

      test('a new prefill starts over', () {
        final plate = prefilled()..add(PlateItem.of(dal));
        expect(plate.pristine, isFalse);
        plate.prefill([PlateItem.of(lassi)]);
        expect(plate.pristine, isTrue);
        expect(plate.items.value.single.food!.id, 'lassi');
      });
    });
  });

  group('FoodAmounts', () {
    const medium = FoodUnit(FoodUnitKind.medium, 40);
    const bowl = FoodUnit(FoodUnitKind.bowl, 250);

    test('counted measures step in halves, from ½', () {
      expect(FoodAmounts.stepUp(medium, 1), 1.5);
      expect(FoodAmounts.stepDown(medium, 1.5), 1);
      expect(FoodAmounts.stepDown(medium, 0.5), 0.5);
      expect(FoodAmounts.canStepDown(medium, 0.5), isFalse);
      expect(FoodAmounts.clamp(medium, 1.3), 1.5);
    });

    test('grams step in tens and snap to the grid', () {
      expect(FoodAmounts.stepUp(FoodUnit.gram, 100), 110);
      expect(FoodAmounts.stepUp(FoodUnit.gram, 105), 110);
      expect(FoodAmounts.stepDown(FoodUnit.gram, 105), 100);
      expect(FoodAmounts.canStepDown(FoodUnit.gram, 10), isFalse);
      expect(FoodAmounts.clamp(FoodUnit.gram, 9000), 5000);
    });

    test('an item never weighs more than a food entry may store', () {
      expect(FoodAmounts.max(medium), 100, reason: '100 × 40 g = 4 kg');
      expect(FoodAmounts.max(bowl), 20, reason: '20 × 250 g = 5 kg');
      expect(FoodAmounts.canStepUp(bowl, 20), isFalse);
      expect(FoodAmounts.max(FoodUnit.ml), 5000);
    });
  });

  group('food words', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    test('amounts use halves and pick the plural from the whole amount', () {
      expect(l10n.foodAmountOf(FoodUnitKind.katori, 0.5), '½ katori');
      expect(l10n.foodAmountOf(FoodUnitKind.katori, 1), '1 katori');
      expect(l10n.foodAmountOf(FoodUnitKind.katori, 1.5), '1½ katoris');
      expect(l10n.foodAmountOf(FoodUnitKind.piece, 3), '3 pieces');
      expect(l10n.foodAmountOf(FoodUnitKind.medium, 2), '2 medium');
      expect(l10n.foodAmountOf(FoodUnitKind.gram, 120.4), '120 g');
      expect(l10n.foodAmountOf(FoodUnitKind.tbsp, 2), '2 tbsp');
    });

    test('rows show the usual amount with its weight and values', () {
      expect(
        l10n.foodItemSummary(PlateItem.of(roti)),
        '1 medium (40 g) · 103 kcal · 3.6 g protein · 2.8 g fibre',
      );
      expect(
        l10n.foodItemSummary(PlateItem.of(lassi)),
        '100 ml · 90 kcal · 3 g protein',
      );
      expect(
        l10n.foodItemAmountWithWeight(
          PlateItem.of(lassi, unit: lassi.unit(FoodUnitKind.glass), qty: 1),
        ),
        '1 glass (250 ml)',
      );
      expect(l10n.foodPer100(lassi), startsWith('Per 100 ml: 90 kcal'));
      expect(l10n.foodGrams(0.64), '0.6');
      expect(l10n.foodGrams(12.4), '12');
    });

    test('shelves have names', () {
      expect(l10n.foodCategory(FoodCategory.protein), 'Dairy, eggs & nuts');
      expect(l10n.foodCategory(FoodCategory.breadsRice), 'Rice & breads');
    });
  });
}
