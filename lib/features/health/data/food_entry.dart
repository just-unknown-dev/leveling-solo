import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/health_framework.dart';

/// A logged food item contributing to a day's calorie and macro totals.
class FoodEntry extends SyncRecord {
  const FoodEntry({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.name,
    required this.calories,
    required this.protein,
    this.carbs = 0,
    this.fat = 0,
    this.mealType = MealType.snack,
    required this.date,
  });

  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final MealType mealType;
  final LocalDate date;

  FoodLogSource toXpSource() => FoodLogSource(entryUid: uid, date: date);

  @override
  Map<String, dynamic> get fields => {
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'meal_type': mealType.name,
    'date': date.key,
  };

  @override
  FoodEntry withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => FoodEntry(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    name: name,
    calories: calories,
    protein: protein,
    carbs: carbs,
    fat: fat,
    mealType: mealType,
    date: date,
  );

  static FoodEntry fromRow(Map<String, dynamic> row) => FoodEntry(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    name: row['name'] as String? ?? '',
    calories: (row['calories'] as int?) ?? 0,
    protein: (row['protein'] as int?) ?? 0,
    carbs: (row['carbs'] as int?) ?? 0,
    fat: (row['fat'] as int?) ?? 0,
    mealType: MealType.fromName(row['meal_type'] as String? ?? 'snack'),
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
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
