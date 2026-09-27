import 'dart:convert';

import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/food/food_model.dart';

/// A food the user created: values per 100 g and the ways to measure it.
/// Custom foods join the user's library (as [FoodDef]s with the id
/// `custom:<uid>`) and sync across their devices.
class CustomFood extends SyncRecord {
  const CustomFood({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.name,
    required this.per100,
    this.units = const [],
    this.defaultUnit = FoodUnitKind.gram,
    this.defaultQty = 100,
  });

  /// Prefix of a custom food's [FoodDef.id].
  static const String idPrefix = 'custom:';

  /// The [FoodDef.id] of the custom food with [uid].
  static String foodIdFor(String uid) => '$idPrefix$uid';

  /// The uid inside a custom food id, or null for other ids.
  static String? uidOf(String foodId) =>
      foodId.startsWith(idPrefix) ? foodId.substring(idPrefix.length) : null;

  final String name;

  /// Values for 100 g (or 100 ml).
  final Nutrients per100;

  /// Measures besides grams (e.g. 1 piece = 40 g). Grams are always offered.
  final List<FoodUnit> units;
  final FoodUnitKind defaultUnit;
  final double defaultQty;

  String get foodId => foodIdFor(uid);

  /// The food as the library shows and logs it.
  FoodDef toFoodDef() => FoodDef(
    id: foodId,
    name: name,
    per100: per100,
    category: FoodCategory.global,
    units: [if (!units.any((u) => u.kind.isWeight)) FoodUnit.gram, ...units],
    defaultUnit: defaultUnit,
    defaultQty: defaultQty,
    source: FoodSource.custom,
  );

  /// [units] as stored: a JSON list of `{kind, grams}`.
  static String encodeUnits(List<FoodUnit> units) => jsonEncode([
    for (final u in units) {'kind': u.kind.id, 'grams': u.grams},
  ]);

  /// Reads [encodeUnits]' output, skipping unknown kinds and bad weights.
  static List<FoodUnit> decodeUnits(String? json) {
    if (json == null || json.isEmpty) return const [];
    try {
      final list = jsonDecode(json);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (item is Map)
            if ((FoodUnitKind.fromId(item['kind'] as String?), item['grams'])
                case (final FoodUnitKind kind, final num grams) when grams > 0)
              FoodUnit(kind, grams.toDouble()),
      ];
    } on FormatException {
      return const [];
    }
  }

  @override
  Map<String, dynamic> get fields => {
    'name': name,
    'kcal': per100.kcal,
    'protein': per100.protein,
    'carbs': per100.carbs,
    'fat': per100.fat,
    'fiber': per100.fiber,
    'units': encodeUnits(units),
    'default_unit': defaultUnit.id,
    'default_qty': defaultQty,
  };

  @override
  CustomFood withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => CustomFood(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    name: name,
    per100: per100,
    units: units,
    defaultUnit: defaultUnit,
    defaultQty: defaultQty,
  );

  static CustomFood fromRow(Map<String, dynamic> row) => CustomFood(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    name: row['name'] as String? ?? '',
    per100: Nutrients(
      kcal: _num(row['kcal']),
      protein: _num(row['protein']),
      carbs: _num(row['carbs']),
      fat: _num(row['fat']),
      fiber: _num(row['fiber']),
    ),
    units: decodeUnits(row['units'] as String?),
    defaultUnit:
        FoodUnitKind.fromId(row['default_unit'] as String?) ??
        FoodUnitKind.gram,
    defaultQty: (row['default_qty'] as num?)?.toDouble() ?? 100,
  );

  static double _num(Object? value) => (value as num?)?.toDouble() ?? 0;
}

/// ORM table mapping for [CustomFood].
class CustomFoodTable extends DbTable<CustomFood> {
  @override
  String get tableName => 'custom_foods';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('name', notNull: true),
    DbColumn.real('kcal', defaultValue: 0),
    DbColumn.real('protein', defaultValue: 0),
    DbColumn.real('carbs', defaultValue: 0),
    DbColumn.real('fat', defaultValue: 0),
    DbColumn.real('fiber', defaultValue: 0),
    DbColumn.text('units', defaultValue: '[]'),
    DbColumn.text('default_unit', defaultValue: 'gram'),
    DbColumn.real('default_qty', defaultValue: 100),
  ];

  @override
  CustomFood fromRow(Map<String, dynamic> row) => CustomFood.fromRow(row);
}
