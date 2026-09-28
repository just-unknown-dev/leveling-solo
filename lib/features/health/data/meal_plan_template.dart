import 'dart:convert';

import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/health_framework.dart';
import 'saved_meal.dart';

/// Planned meals of a week template, by ISO weekday (1 = Monday) and meal.
typedef TemplateSlots = Map<int, Map<MealType, List<SavedMealItem>>>;

/// A week of meals saved under a name, to apply to the weekly plan later.
/// Syncs across the user's devices.
class MealPlanTemplate extends SyncRecord {
  const MealPlanTemplate({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.name,
    this.slots = const {},
  });

  final String name;

  /// The week's planned meals; weekdays and meals with nothing planned are
  /// absent.
  final TemplateSlots slots;

  /// Planned meals in the week.
  int get mealCount => slots.values.fold(
    0,
    (sum, meals) => sum + meals.values.where((i) => i.isNotEmpty).length,
  );

  /// [slots] as stored: `{"1": {"lunch": [item, ...]}, ...}`.
  static String encodeSlots(TemplateSlots slots) {
    final days = slots.keys.toList()..sort();
    return jsonEncode({
      for (final day in days)
        if (slots[day]!.values.any((i) => i.isNotEmpty))
          '$day': {
            for (final meal in MealType.values)
              if (slots[day]![meal] case final items? when items.isNotEmpty)
                meal.name: [for (final item in items) item.toJson()],
          },
    });
  }

  /// Reads [encodeSlots]' output, skipping malformed days, meals and items.
  static TemplateSlots decodeSlots(String? json) {
    if (json == null || json.isEmpty) return const {};
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map<String, dynamic>) return const {};
      final result = <int, Map<MealType, List<SavedMealItem>>>{};
      for (final MapEntry(key: dayKey, value: meals) in decoded.entries) {
        final day = int.tryParse(dayKey);
        if (day == null || day < 1 || day > 7 || meals is! Map) continue;
        final byMeal = <MealType, List<SavedMealItem>>{};
        for (final meal in MealType.values) {
          final list = meals[meal.name];
          if (list is! List) continue;
          final items = [
            for (final item in list)
              if (item is Map<String, dynamic>)
                ?SavedMealItem.tryFromJson(item),
          ];
          if (items.isNotEmpty) byMeal[meal] = items;
        }
        if (byMeal.isNotEmpty) result[day] = byMeal;
      }
      return result;
    } on FormatException {
      return const {};
    }
  }

  @override
  Map<String, dynamic> get fields => {
    'name': name,
    'slots': encodeSlots(slots),
  };

  @override
  MealPlanTemplate withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => MealPlanTemplate(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    name: name,
    slots: slots,
  );

  /// A copy with another [name] (same metadata).
  MealPlanTemplate renamed(String name, {required String updatedAt}) =>
      MealPlanTemplate(
        id: id,
        uid: uid,
        ownerUid: ownerUid,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deletedAt: deletedAt,
        name: name,
        slots: slots,
      );

  static MealPlanTemplate fromRow(Map<String, dynamic> row) => MealPlanTemplate(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    name: row['name'] as String? ?? '',
    slots: decodeSlots(row['slots'] as String?),
  );
}

/// ORM table mapping for [MealPlanTemplate].
class MealPlanTemplateTable extends DbTable<MealPlanTemplate> {
  @override
  String get tableName => 'meal_plan_templates';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('name', notNull: true),
    DbColumn.text('slots', defaultValue: '{}'),
  ];

  @override
  MealPlanTemplate fromRow(Map<String, dynamic> row) =>
      MealPlanTemplate.fromRow(row);
}
