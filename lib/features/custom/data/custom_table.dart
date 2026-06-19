import 'package:just_database/just_database.dart';

import 'quest.dart';
import 'quest_milestone.dart';

/// ORM table mapping for [Quest].
class QuestTable extends DbTable<Quest> {
  @override
  String get tableName => 'quests';

  @override
  List<DbColumn> get columns => [
    DbColumn.text('title', notNull: true),
    DbColumn.text('description', defaultValue: ''),
    DbColumn.integer('level', defaultValue: 1),
    DbColumn.boolean('archived', defaultValue: false),
    DbColumn.text('created_at'),
    DbColumn.boolean('synced', defaultValue: false),
  ];

  @override
  Quest fromRow(Map<String, dynamic> row) => Quest.fromRow(row);
}

/// ORM table mapping for [QuestMilestone].
class QuestMilestoneTable extends DbTable<QuestMilestone> {
  @override
  String get tableName => 'quest_milestones';

  @override
  List<DbColumn> get columns => [
    DbColumn.integer('quest_id', notNull: true),
    DbColumn.text('title', notNull: true),
    DbColumn.boolean('completed', defaultValue: false),
    DbColumn.text('created_at'),
    DbColumn.boolean('synced', defaultValue: false),
  ];

  @override
  QuestMilestone fromRow(Map<String, dynamic> row) =>
      QuestMilestone.fromRow(row);
}
