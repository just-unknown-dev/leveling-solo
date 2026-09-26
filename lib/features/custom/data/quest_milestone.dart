import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';

/// One milestone of a quest level. Milestones of past levels are kept as the
/// quest's history and can no longer be changed.
class QuestMilestone extends SyncRecord {
  const QuestMilestone({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.questUid,
    required this.level,
    required this.title,
    this.completedOn,
  });

  final String questUid;

  /// Quest level this milestone belongs to.
  final int level;
  final String title;

  /// Day it was checked off; `null` while open.
  final LocalDate? completedOn;

  bool get completed => completedOn != null;

  @override
  Map<String, dynamic> get fields => {
    'quest_uid': questUid,
    'level': level,
    'title': title,
    'completed_on': completedOn?.key,
  };

  QuestMilestone copyWith({
    String? title,
    LocalDate? completedOn,
    bool clearCompleted = false,
  }) => QuestMilestone(
    id: id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    synced: synced,
    questUid: questUid,
    level: level,
    title: title ?? this.title,
    completedOn: clearCompleted ? null : (completedOn ?? this.completedOn),
  );

  @override
  QuestMilestone withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => QuestMilestone(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    questUid: questUid,
    level: level,
    title: title,
    completedOn: completedOn,
  );

  static QuestMilestone fromRow(Map<String, dynamic> row) => QuestMilestone(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    questUid: row['quest_uid'] as String? ?? '',
    level: (row['level'] as int?) ?? 1,
    title: row['title'] as String? ?? '',
    completedOn: LocalDate.tryParse(row['completed_on'] as String?),
  );
}
