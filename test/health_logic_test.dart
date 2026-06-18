import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/data/food_entry.dart';
import 'package:leveling_solo/features/health/domain/food_library.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';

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
        FoodEntry(name: 'Eggs', calories: 156, protein: 12, carbs: 2, fat: 10),
        FoodEntry(name: 'Oats', calories: 150, protein: 5, carbs: 27, fat: 3),
        FoodEntry(name: 'Whey', calories: 120, protein: 24, carbs: 3, fat: 2),
      ]);
      expect(totals.calories, 426);
      expect(totals.protein, 41);
      expect(totals.carbs, 32);
      expect(totals.fat, 15);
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
      expect(HealthActivityFramework.daysRequiredForLevel(4), 30);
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

  group('FoodLibrary', () {
    test('search is case-insensitive and matches substrings', () {
      final results = FoodLibrary.search('CHICKEN');
      expect(results, isNotEmpty);
      expect(
        results.every((f) => f.name.toLowerCase().contains('chicken')),
        isTrue,
      );
    });

    test('empty query returns the full catalog', () {
      expect(FoodLibrary.search('   ').length, FoodLibrary.items.length);
    });

    test('byRegion filters to a single cuisine', () {
      final southAsian = FoodLibrary.byRegion(FoodRegion.southAsian);
      expect(southAsian, isNotEmpty);
      expect(
        southAsian.every((f) => f.region == FoodRegion.southAsian),
        isTrue,
      );
    });
  });
}
