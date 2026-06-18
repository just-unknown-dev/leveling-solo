import 'package:just_database/just_database.dart';

import 'habit.dart';

/// ORM table mapping for [Habit].
class HabitTable extends DbTable<Habit> {
  @override
  String get tableName => 'habits';

  @override
  List<DbColumn> get columns => [
    DbColumn.text('name', notNull: true),
    DbColumn.text('category', notNull: true),
    DbColumn.integer('level', defaultValue: 1),
    DbColumn.text('anchor', defaultValue: ''),
    DbColumn.integer('target_minutes', defaultValue: 2),
    DbColumn.text('if_then', defaultValue: ''),
    DbColumn.integer('reminder_hour', defaultValue: -1),
    DbColumn.integer('reminder_minute', defaultValue: -1),
    DbColumn.integer('current_streak', defaultValue: 0),
    DbColumn.integer('longest_streak', defaultValue: 0),
    DbColumn.integer('level_progress_days', defaultValue: 0),
    DbColumn.text('last_completed_date', defaultValue: ''),
    DbColumn.text('created_at'),
    DbColumn.text('updated_at'),
    DbColumn.boolean('archived', defaultValue: false),
    DbColumn.boolean('synced', defaultValue: false),
  ];

  @override
  Habit fromRow(Map<String, dynamic> row) => Habit.fromRow(row);
}

/// ORM table mapping for [HabitLog].
class HabitLogTable extends DbTable<HabitLog> {
  @override
  String get tableName => 'habit_logs';

  @override
  List<DbColumn> get columns => [
    DbColumn.integer('habit_id', notNull: true),
    DbColumn.text('date', notNull: true),
    DbColumn.boolean('completed', defaultValue: true),
    DbColumn.integer('level_at_completion', defaultValue: 1),
    DbColumn.text('created_at'),
    DbColumn.boolean('synced', defaultValue: false),
  ];

  @override
  HabitLog fromRow(Map<String, dynamic> row) => HabitLog.fromRow(row);
}
