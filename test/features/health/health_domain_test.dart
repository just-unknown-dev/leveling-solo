import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/domain/food_library.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/widgets/health_widgets.dart';

void main() {
  group('MealType.forTime', () {
    MealType at(int hour, [int minute = 0]) =>
        MealType.forTime(DateTime(2026, 9, 26, hour, minute));

    test('follows the time of day', () {
      expect(at(0), MealType.breakfast);
      expect(at(7), MealType.breakfast);
      expect(at(10, 59), MealType.breakfast);
      expect(at(11), MealType.lunch);
      expect(at(15, 59), MealType.lunch);
      expect(at(16), MealType.snack);
      expect(at(17, 59), MealType.snack);
      expect(at(18), MealType.dinner);
      expect(at(22, 59), MealType.dinner);
      expect(at(23), MealType.snack);
      expect(at(23, 59), MealType.snack);
    });
  });

  group('FoodPortion', () {
    test('scales a serving and rounds to whole numbers', () {
      expect(FoodPortion.one.apply(105), 105);
      expect(FoodPortion.two.apply(105), 210);
      expect(FoodPortion.half.apply(105), 53);
      expect(FoodPortion.half.apply(27), 14);
      expect(FoodPortion.half.apply(0), 0);
      expect(FoodPortion.half.apply(1), 1);
    });

    test('has a short label for each choice', () {
      expect(FoodPortion.values.map((p) => p.label), ['×½', '×1', '×2']);
    });
  });

  group('FoodLibrary region order', () {
    test('puts the language\'s own cuisine first', () {
      expect(FoodLibrary.regionOrder('hi'), [
        FoodRegion.southAsian,
        FoodRegion.global,
        FoodRegion.eastAsian,
        FoodRegion.mediterranean,
      ]);
      for (final language in ['zh', 'ja', 'ko']) {
        expect(FoodLibrary.regionOrder(language), [
          FoodRegion.eastAsian,
          FoodRegion.global,
          FoodRegion.southAsian,
          FoodRegion.mediterranean,
        ], reason: language);
      }
      expect(FoodLibrary.regionOrder('de'), FoodRegion.values);
      expect(FoodLibrary.regionOrder('en'), FoodRegion.values);
    });

    test('browse groups every item by that order', () {
      final hindi = FoodLibrary.browse(languageCode: 'hi');
      expect(hindi, hasLength(FoodLibrary.items.length));
      expect(hindi.first.region, FoodRegion.southAsian);

      final japanese = FoodLibrary.browse(languageCode: 'ja');
      expect(japanese.first.region, FoodRegion.eastAsian);

      final english = FoodLibrary.browse();
      expect(english.first.region, FoodRegion.global);
    });

    test('browse filters by query and region', () {
      final rice = FoodLibrary.browse(query: 'RICE');
      expect(rice.map((f) => f.name), ['Brown rice', 'Steamed white rice']);

      final eastRice = FoodLibrary.browse(
        query: 'rice',
        region: FoodRegion.eastAsian,
      );
      expect(eastRice.map((f) => f.name), ['Steamed white rice']);
    });
  });

  group('TargetStepper steps', () {
    int up(int v) => TargetStepper.stepUp(v, min: 1200, max: 4000, step: 50);
    int down(int v) =>
        TargetStepper.stepDown(v, min: 1200, max: 4000, step: 50);

    test('move one step along the grid and stay in range', () {
      expect(up(2000), 2050);
      expect(down(2000), 1950);
      expect(up(2025), 2050, reason: 'snaps to the grid');
      expect(down(2025), 2000, reason: 'snaps to the grid');
      expect(up(4000), 4000);
      expect(down(1200), 1200);
      expect(up(3990), 4000);
    });
  });
}
