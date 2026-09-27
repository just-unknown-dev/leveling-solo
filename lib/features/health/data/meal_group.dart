import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';
import 'food_entry.dart';

/// Food entries logged together ([FoodEntry.mealId]), shown as one meal.
@immutable
class MealGroup {
  const MealGroup({
    required this.mealId,
    required this.mealType,
    required this.entries,
    required this.totals,
    required this.loggedAt,
  });

  final String mealId;

  /// The meal type of its first item (items of a meal normally share it).
  final MealType mealType;

  /// Its live items, in the order they were logged. Never empty.
  final List<FoodEntry> entries;

  /// Summed values of [entries] (as stored: whole kcal and grams).
  final Nutrients totals;

  /// When the meal's first item was logged, in local time.
  final DateTime loggedAt;

  LocalDate get date => entries.first.date;

  /// A single item logged on its own.
  bool get isSingle => entries.length == 1;
}

/// Groups [entries] into meals, in logging order (by the first item of each
/// meal); the items of each meal are in logging order too.
List<MealGroup> groupMeals(Iterable<FoodEntry> entries) {
  final sorted = entries.toList()..sort(compareLoggingOrder);
  final byMeal = <String, List<FoodEntry>>{};
  for (final entry in sorted) {
    byMeal.putIfAbsent(entry.mealId, () => []).add(entry);
  }
  return [
    for (final MapEntry(key: mealId, value: items) in byMeal.entries)
      MealGroup(
        mealId: mealId,
        mealType: items.first.mealType,
        entries: List.unmodifiable(items),
        totals: Nutrients.sum(items.map((e) => e.nutrients)),
        loggedAt: (DateTime.tryParse(items.first.createdAt) ?? DateTime(1970))
            .toLocal(),
      ),
  ];
}

/// Orders entries by when they were logged (uids are time-ordered UUID v7s,
/// breaking ties between the items of one meal).
int compareLoggingOrder(FoodEntry a, FoodEntry b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  return byTime != 0 ? byTime : a.uid.compareTo(b.uid);
}
