import 'package:just_database/just_database.dart';

import '../../../core/util/date_keys.dart';
import '../domain/health_framework.dart';

/// A logged food item contributing to a day's calorie and protein totals.
class FoodEntry extends DbRecord {
  FoodEntry({
    super.id,
    required this.name,
    required this.calories,
    required this.protein,
    this.carbs = 0,
    this.fat = 0,
    this.mealType = MealType.snack,
    String? date,
    String? createdAt,
    this.synced = false,
  }) : date = date ?? todayKey(),
       createdAt = createdAt ?? DateTime.now().toIso8601String();

  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final MealType mealType;
  final String date; // yyyy-MM-dd
  final String createdAt;
  final bool synced;

  @override
  Map<String, dynamic> toMap() => {
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'meal_type': mealType.name,
    'date': date,
    'created_at': createdAt,
    'synced': synced,
  };

  FoodEntry copyWith({
    int? id,
    String? name,
    int? calories,
    int? protein,
    int? carbs,
    int? fat,
    MealType? mealType,
    String? date,
    String? createdAt,
    bool? synced,
  }) => FoodEntry(
    id: id ?? this.id,
    name: name ?? this.name,
    calories: calories ?? this.calories,
    protein: protein ?? this.protein,
    carbs: carbs ?? this.carbs,
    fat: fat ?? this.fat,
    mealType: mealType ?? this.mealType,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );

  static FoodEntry fromRow(Map<String, dynamic> row) => FoodEntry(
    id: row['id'] as int?,
    name: row['name'] as String? ?? '',
    calories: (row['calories'] as int?) ?? 0,
    protein: (row['protein'] as int?) ?? 0,
    carbs: (row['carbs'] as int?) ?? 0,
    fat: (row['fat'] as int?) ?? 0,
    mealType: MealType.fromName(row['meal_type'] as String? ?? 'snack'),
    date: row['date'] as String?,
    createdAt: row['created_at'] as String?,
    synced: asDbBool(row['synced']),
  );
}

/// Summed macros for a collection of food entries.
typedef NutritionTotals = ({int calories, int protein, int carbs, int fat});

/// Pure aggregation of a list of [FoodEntry] into daily macro totals.
NutritionTotals sumNutrition(Iterable<FoodEntry> entries) {
  var calories = 0, protein = 0, carbs = 0, fat = 0;
  for (final e in entries) {
    calories += e.calories;
    protein += e.protein;
    carbs += e.carbs;
    fat += e.fat;
  }
  return (calories: calories, protein: protein, carbs: carbs, fat: fat);
}

/// Coerces just_database's loosely-typed boolean values to a [bool].
bool asDbBool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';
