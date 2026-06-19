import 'package:just_database/just_database.dart';

import 'quest.dart' show asDbBool;

/// One actionable milestone inside a custom quest.
class QuestMilestone extends DbRecord {
  QuestMilestone({
    super.id,
    required this.questId,
    required this.title,
    this.completed = false,
    String? createdAt,
    this.synced = false,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  final int questId;
  final String title;
  final bool completed;
  final String createdAt;
  final bool synced;

  @override
  Map<String, dynamic> toMap() => {
    'quest_id': questId,
    'title': title,
    'completed': completed,
    'created_at': createdAt,
    'synced': synced,
  };

  QuestMilestone copyWith({
    int? id,
    int? questId,
    String? title,
    bool? completed,
    String? createdAt,
    bool? synced,
  }) => QuestMilestone(
    id: id ?? this.id,
    questId: questId ?? this.questId,
    title: title ?? this.title,
    completed: completed ?? this.completed,
    createdAt: createdAt ?? this.createdAt,
    synced: synced ?? this.synced,
  );

  static QuestMilestone fromRow(Map<String, dynamic> row) => QuestMilestone(
    id: row['id'] as int?,
    questId: (row['quest_id'] as int?) ?? 0,
    title: row['title'] as String? ?? '',
    completed: asDbBool(row['completed']),
    createdAt: row['created_at'] as String?,
    synced: asDbBool(row['synced']),
  );
}
