import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';

/// A logged food item contributing to a day's calorie and macro totals.
///
/// Items logged together form a meal: they share [mealId], the uid of the
/// meal's first item (an item logged on its own is a meal of one). A meal is
/// one food log for XP, quests, the boss and achievements.
///
/// Values are stored rounded to whole units (kcal and grams), as eaten: they
/// are already scaled to the amount.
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
    this.fiber = 0,
    this.mealType = MealType.snack,
    required this.date,
    this.grams,
    this.foodId,
    this.unit,
    this.qty,
    String? mealId,
  }) : _mealId = mealId;

  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;

  /// Dietary fibre in grams (0 for entries logged before it was tracked).
  final int fiber;
  final MealType mealType;
  final LocalDate date;

  /// Total weight eaten, in grams (or ml); 0 for a quick entry and null for
  /// entries logged before amounts were stored.
  final int? grams;

  /// The library food's id (`poha`) or a custom food's (`custom:<uid>`);
  /// null for a quick entry with typed-in values.
  final String? foodId;

  /// The measure's [FoodUnitKind] id (`gram`, `medium`, `katori`, …); null
  /// for a quick entry.
  final String? unit;

  /// How many [unit]s were eaten (grams for `gram`/`ml`).
  final double? qty;

  final String? _mealId;

  /// The meal this item belongs to. Entries logged before meals existed are
  /// a meal of their own (their own uid).
  String get mealId => _mealId ?? uid;

  FoodUnitKind? get unitKind => FoodUnitKind.fromId(unit);

  /// Logged with typed-in values rather than from a food.
  bool get isQuick => foodId == null;

  Nutrients get nutrients => Nutrients(
    kcal: calories.toDouble(),
    protein: protein.toDouble(),
    carbs: carbs.toDouble(),
    fat: fat.toDouble(),
    fiber: fiber.toDouble(),
  );

  /// This item for XP: `foodLogSources` turns a day's items into one food
  /// log per meal.
  FoodLogItem toXpItem() => (uid: uid, mealId: mealId, date: date);

  /// A copy showing [item] (its name, amount and values) and/or [mealType],
  /// keeping identity, day and meal.
  FoodEntry edited({
    PlateItem? item,
    MealType? mealType,
    required String updatedAt,
  }) {
    final values = item == null ? null : foodValues(item);
    return FoodEntry(
      id: id,
      uid: uid,
      ownerUid: ownerUid,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      name: values?.name ?? name,
      calories: values?.calories ?? calories,
      protein: values?.protein ?? protein,
      carbs: values?.carbs ?? carbs,
      fat: values?.fat ?? fat,
      fiber: values?.fiber ?? fiber,
      mealType: mealType ?? this.mealType,
      date: date,
      grams: values == null ? grams : values.grams,
      foodId: values == null ? foodId : values.foodId,
      unit: values == null ? unit : values.unit,
      qty: values == null ? qty : values.qty,
      mealId: mealId,
    );
  }

  @override
  Map<String, dynamic> get fields => {
    'name': name,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'fiber': fiber,
    'meal_type': mealType.name,
    'date': date.key,
    'grams': grams,
    'food_id': foodId,
    'unit': unit,
    'qty': qty,
    'meal_id': mealId,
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
    fiber: fiber,
    mealType: mealType,
    date: date,
    grams: grams,
    foodId: foodId,
    unit: unit,
    qty: qty,
    mealId: _mealId,
  );

  /// Reads a local row or a synced document. Rows and documents written
  /// before amounts, fibre and meals existed lack those fields.
  static FoodEntry fromRow(Map<String, dynamic> row) => FoodEntry(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    name: row['name'] as String? ?? '',
    calories: _int(row['calories']) ?? 0,
    protein: _int(row['protein']) ?? 0,
    carbs: _int(row['carbs']) ?? 0,
    fat: _int(row['fat']) ?? 0,
    fiber: _int(row['fiber']) ?? 0,
    mealType: MealType.fromName(row['meal_type'] as String? ?? 'snack'),
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
    grams: _int(row['grams']),
    foodId: _text(row['food_id']),
    unit: _text(row['unit']),
    qty: (row['qty'] as num?)?.toDouble(),
    mealId: _text(row['meal_id']),
  );

  /// Numbers may come back from the cloud as int or double.
  static int? _int(Object? value) => (value as num?)?.round();

  static String? _text(Object? value) {
    final text = value as String?;
    return text == null || text.isEmpty ? null : text;
  }
}

/// What a food entry stores for a [PlateItem]: its name, rounded values and
/// amount. A quick item has grams 0 and no food, unit or quantity.
typedef FoodValues = ({
  String name,
  int calories,
  int protein,
  int carbs,
  int fat,
  int fiber,
  int grams,
  String? foodId,
  String? unit,
  double? qty,
});

/// The [FoodValues] a food entry stores for [item].
FoodValues foodValues(PlateItem item) {
  final n = item.nutrients;
  return (
    name: item.name.trim(),
    calories: n.kcal.round(),
    protein: n.protein.round(),
    carbs: n.carbs.round(),
    fat: n.fat.round(),
    fiber: n.fiber.round(),
    grams: item.isQuick ? 0 : item.grams.round(),
    foodId: item.food?.id,
    unit: item.isQuick ? null : item.unit.kind.id,
    qty: item.isQuick ? null : item.qty,
  );
}

/// Summed macros for a collection of food entries.
typedef NutritionTotals = ({
  int calories,
  int protein,
  int carbs,
  int fat,
  int fiber,
});

/// Pure aggregation of a list of [FoodEntry] into daily macro totals.
NutritionTotals sumNutrition(Iterable<FoodEntry> entries) {
  var calories = 0, protein = 0, carbs = 0, fat = 0, fiber = 0;
  for (final e in entries) {
    calories += e.calories;
    protein += e.protein;
    carbs += e.carbs;
    fat += e.fat;
    fiber += e.fiber;
  }
  return (
    calories: calories,
    protein: protein,
    carbs: carbs,
    fat: fat,
    fiber: fiber,
  );
}
