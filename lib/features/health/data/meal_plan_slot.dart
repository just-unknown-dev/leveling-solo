import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/health_framework.dart';
import 'saved_meal.dart';

/// One meal of the meal plan: a meal of the repeating weekly plan (key
/// `w1`..`w7`, the ISO weekday) or a one-day change for a date (key
/// `d<yyyy-mm-dd>`). Syncs across the user's devices.
///
/// The uid is deterministic (`plan:<key>:<meal>`), so every slot exists once
/// across devices and concurrent edits merge last-writer-wins. Clearing a
/// weekly meal tombstones its slot; planning it again revives it. A one-day
/// change with no items clears that meal for the day; a deleted one-day
/// change lets the day follow the weekly plan again.
class MealPlanSlot extends SyncRecord {
  const MealPlanSlot({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.key,
    required this.mealType,
    this.items = const [],
  });

  /// `w1`..`w7` (weekly plan, ISO weekday) or `d<yyyy-mm-dd>` (one day).
  final String key;
  final MealType mealType;

  /// What is planned, as snapshots; empty only for a one-day change that
  /// clears the meal.
  final List<SavedMealItem> items;

  /// Valid [key]s (the same pattern as firestore.rules).
  static final RegExp keyPattern = RegExp(
    r'^(w[1-7]|d[0-9]{4}-[0-9]{2}-[0-9]{2})$',
  );

  /// The weekly plan's key for ISO [weekday] (1 = Monday).
  static String weeklyKey(int weekday) => 'w$weekday';

  /// The key of [date]'s one-day changes.
  static String dayKey(LocalDate date) => 'd${date.key}';

  /// The deterministic uid of [meal] under [key].
  static String uidFor(String key, MealType meal) => 'plan:$key:${meal.name}';

  bool get isWeekly => key.startsWith('w');

  /// The ISO weekday of a weekly slot; null for a one-day change.
  int? get weekday => isWeekly ? int.tryParse(key.substring(1)) : null;

  /// The date of a one-day change; null for a weekly slot.
  LocalDate? get date => isWeekly ? null : LocalDate.tryParse(key.substring(1));

  @override
  Map<String, dynamic> get fields => {
    'key': key,
    'meal_type': mealType.name,
    'items': SavedMeal.encodeItems(items),
  };

  @override
  MealPlanSlot withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => MealPlanSlot(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    key: key,
    mealType: mealType,
    items: items,
  );

  static MealPlanSlot fromRow(Map<String, dynamic> row) => MealPlanSlot(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    key: row['key'] as String? ?? '',
    mealType: MealType.fromName(row['meal_type'] as String? ?? ''),
    items: SavedMeal.decodeItems(row['items'] as String?),
  );
}

/// ORM table mapping for [MealPlanSlot].
class MealPlanSlotTable extends DbTable<MealPlanSlot> {
  @override
  String get tableName => 'meal_plan_slots';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('key', notNull: true),
    DbColumn.text('meal_type', notNull: true),
    DbColumn.text('items', defaultValue: '[]'),
  ];

  @override
  MealPlanSlot fromRow(Map<String, dynamic> row) => MealPlanSlot.fromRow(row);
}
