import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';

/// A plate saved under a name ("My usual breakfast") to log again in one
/// tap. Syncs across the user's devices.
class SavedMeal extends SyncRecord {
  const SavedMeal({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.name,
    this.mealType,
    required this.items,
  });

  final String name;

  /// The meal it is usually eaten as, if the user chose one.
  final MealType? mealType;

  /// Its items, each with a snapshot of its values.
  final List<SavedMealItem> items;

  /// [items] as stored: a JSON list.
  static String encodeItems(List<SavedMealItem> items) =>
      jsonEncode([for (final item in items) item.toJson()]);

  /// Reads [encodeItems]' output, skipping malformed items.
  static List<SavedMealItem> decodeItems(String? json) {
    if (json == null || json.isEmpty) return const [];
    try {
      final list = jsonDecode(json);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) ?SavedMealItem.tryFromJson(item),
      ];
    } on FormatException {
      return const [];
    }
  }

  @override
  Map<String, dynamic> get fields => {
    'name': name,
    'meal_type': mealType?.name,
    'items': encodeItems(items),
  };

  @override
  SavedMeal withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => SavedMeal(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    name: name,
    mealType: mealType,
    items: items,
  );

  static SavedMeal fromRow(Map<String, dynamic> row) {
    final mealType = row['meal_type'] as String?;
    return SavedMeal(
      id: row['id'] as int?,
      uid: row['uid'] as String,
      ownerUid: row['owner_uid'] as String? ?? '',
      createdAt: row['created_at'] as String,
      updatedAt: row['updated_at'] as String,
      deletedAt: row['deleted_at'] as String?,
      synced: dbBool(row['synced']),
      name: row['name'] as String? ?? '',
      mealType: mealType == null || mealType.isEmpty
          ? null
          : MealType.fromName(mealType),
      items: decodeItems(row['items'] as String?),
    );
  }
}

/// One item of a [SavedMeal]: the food it came from (if any), its amount and
/// a snapshot of its values, so the meal still logs when that food is gone.
@immutable
class SavedMealItem {
  const SavedMealItem({
    this.foodId,
    required this.name,
    this.unit,
    this.qty = 0,
    this.grams = 0,
    this.nutrients = Nutrients.zero,
  });

  /// The item as it is on the plate.
  factory SavedMealItem.fromPlate(PlateItem item) => SavedMealItem(
    foodId: item.food?.id,
    name: item.name.trim(),
    unit: item.isQuick ? null : item.unit.kind,
    qty: item.isQuick ? 0 : item.qty,
    grams: item.grams,
    nutrients: item.nutrients,
  );

  static SavedMealItem? tryFromJson(Map<String, dynamic> json) {
    final name = json['name'];
    if (name is! String) return null;
    double read(String key) => (json[key] as num?)?.toDouble() ?? 0;
    return SavedMealItem(
      foodId: json['food_id'] as String?,
      name: name,
      unit: FoodUnitKind.fromId(json['unit'] as String?),
      qty: read('qty'),
      grams: read('grams'),
      nutrients: Nutrients(
        kcal: read('kcal'),
        protein: read('protein'),
        carbs: read('carbs'),
        fat: read('fat'),
        fiber: read('fiber'),
      ),
    );
  }

  /// The library or custom food's id; null for a quick item.
  final String? foodId;
  final String name;

  /// The measure it was saved with; null for a quick item.
  final FoodUnitKind? unit;
  final double qty;
  final double grams;

  /// Values of the saved amount (not per 100 g).
  final Nutrients nutrients;

  /// The item on a plate: from [food] (its current values) when given,
  /// otherwise as a quick item with the saved values.
  PlateItem toPlate(FoodDef? food) {
    if (food == null) return PlateItem.quick(name: name, nutrients: nutrients);
    final kind = unit;
    final measure = kind == null ? null : food.unit(kind);
    if (measure != null && qty > 0) {
      return PlateItem.of(food, unit: measure, qty: qty);
    }
    // The food no longer offers that measure: keep the weight.
    if (grams > 0) return PlateItem.of(food, unit: FoodUnit.gram, qty: grams);
    return PlateItem.of(food);
  }

  Map<String, Object?> toJson() => {
    if (foodId != null) 'food_id': foodId,
    'name': name,
    if (unit != null) 'unit': unit!.id,
    'qty': _round(qty),
    'grams': _round(grams),
    'kcal': _round(nutrients.kcal),
    'protein': _round(nutrients.protein),
    'carbs': _round(nutrients.carbs),
    'fat': _round(nutrients.fat),
    'fiber': _round(nutrients.fiber),
  };

  /// One decimal keeps the stored list short.
  static num _round(double value) {
    final r = (value * 10).round() / 10;
    return r == r.roundToDouble() ? r.round() : r;
  }
}

/// ORM table mapping for [SavedMeal].
class SavedMealTable extends DbTable<SavedMeal> {
  @override
  String get tableName => 'saved_meals';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('name', notNull: true),
    DbColumn.text('meal_type'),
    DbColumn.text('items', defaultValue: '[]'),
  ];

  @override
  SavedMeal fromRow(Map<String, dynamic> row) => SavedMeal.fromRow(row);
}
