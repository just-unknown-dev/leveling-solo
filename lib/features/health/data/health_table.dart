import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import 'activity_log.dart';
import 'food_entry.dart';

/// ORM table mapping for [FoodEntry].
class FoodEntryTable extends DbTable<FoodEntry> {
  @override
  String get tableName => 'food_entries';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('name', notNull: true),
    DbColumn.integer('calories', defaultValue: 0),
    DbColumn.integer('protein', defaultValue: 0),
    DbColumn.integer('carbs', defaultValue: 0),
    DbColumn.integer('fat', defaultValue: 0),
    DbColumn.text('meal_type', defaultValue: 'snack'),
    DbColumn.text('date', notNull: true),
    // Added with meals and amounts; existing tables gain them through
    // SyncTable.ensureColumns, so they must stay nullable or defaulted.
    DbColumn.integer('fiber', defaultValue: 0),
    DbColumn.integer('grams'),
    DbColumn.text('food_id'),
    DbColumn.text('unit'),
    DbColumn.real('qty'),
    DbColumn.text('meal_id'),
  ];

  @override
  FoodEntry fromRow(Map<String, dynamic> row) => FoodEntry.fromRow(row);
}

/// ORM table mapping for [ActivityLog].
class ActivityLogTable extends DbTable<ActivityLog> {
  @override
  String get tableName => 'activity_logs';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('type', notNull: true),
    DbColumn.text('title', defaultValue: ''),
    DbColumn.integer('duration_minutes', defaultValue: 0),
    DbColumn.text('intensity', defaultValue: 'moderate'),
    DbColumn.integer('level_at_log', defaultValue: 1),
    DbColumn.text('notes', defaultValue: ''),
    DbColumn.text('date', notNull: true),
  ];

  @override
  ActivityLog fromRow(Map<String, dynamic> row) => ActivityLog.fromRow(row);
}
