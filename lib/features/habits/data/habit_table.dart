import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import 'habit.dart';

/// ORM table mapping for [Habit].
class HabitTable extends DbTable<Habit> {
  @override
  String get tableName => 'habits';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('name', notNull: true),
    DbColumn.text('category', notNull: true),
    DbColumn.text('schedule', defaultValue: 'daily'),
    DbColumn.integer('level', defaultValue: 1),
    DbColumn.text('created_on', notNull: true),
    DbColumn.text('level_started_on', notNull: true),
    DbColumn.text('anchor', defaultValue: ''),
    DbColumn.integer('target_minutes', defaultValue: 2),
    DbColumn.text('if_then', defaultValue: ''),
    // Nullable: no reminder. (Avoids negative DEFAULT sentinels.)
    DbColumn.integer('reminder_minutes'),
    DbColumn.boolean('archived', defaultValue: false),
  ];

  @override
  Habit fromRow(Map<String, dynamic> row) => Habit.fromRow(row);
}

/// ORM table mapping for [HabitCompletion].
class HabitCompletionTable extends DbTable<HabitCompletion> {
  @override
  String get tableName => 'habit_completions';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('habit_uid', notNull: true),
    DbColumn.text('date', notNull: true),
    DbColumn.integer('level_at_completion', defaultValue: 1),
  ];

  @override
  HabitCompletion fromRow(Map<String, dynamic> row) =>
      HabitCompletion.fromRow(row);
}
