import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';
import 'quest.dart';
import 'quest_milestone.dart';

/// ORM table mapping for [Quest].
class QuestTable extends DbTable<Quest> {
  @override
  String get tableName => 'quests';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('title', notNull: true),
    DbColumn.text('description', defaultValue: ''),
    DbColumn.integer('level', defaultValue: 1),
    DbColumn.boolean('archived', defaultValue: false),
    DbColumn.text('completed_on'),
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
    ...syncColumns(),
    DbColumn.text('quest_uid', notNull: true),
    DbColumn.integer('level', defaultValue: 1),
    DbColumn.text('title', notNull: true),
    DbColumn.text('completed_on'),
  ];

  @override
  QuestMilestone fromRow(Map<String, dynamic> row) =>
      QuestMilestone.fromRow(row);
}
