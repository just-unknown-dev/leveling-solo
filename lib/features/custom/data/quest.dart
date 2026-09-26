import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';

/// A user-defined quest that levels up through per-level milestone sets
/// (see [QuestRules]).
class Quest extends SyncRecord {
  const Quest({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.title,
    this.description = '',
    this.level = 1,
    this.archived = false,
    this.completedOn,
  });

  final String title;
  final String description;
  final int level;
  final bool archived;

  /// Day the quest was finished at the max level; `null` while in progress.
  final LocalDate? completedOn;

  bool get isCompleted => completedOn != null;

  @override
  Map<String, dynamic> get fields => {
    'title': title,
    'description': description,
    'level': level,
    'archived': archived,
    'completed_on': completedOn?.key,
  };

  Quest copyWith({
    String? title,
    String? description,
    int? level,
    bool? archived,
    LocalDate? completedOn,
    bool clearCompleted = false,
  }) => Quest(
    id: id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
    synced: synced,
    title: title ?? this.title,
    description: description ?? this.description,
    level: level ?? this.level,
    archived: archived ?? this.archived,
    completedOn: clearCompleted ? null : (completedOn ?? this.completedOn),
  );

  @override
  Quest withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => Quest(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    title: title,
    description: description,
    level: level,
    archived: archived,
    completedOn: completedOn,
  );

  static Quest fromRow(Map<String, dynamic> row) => Quest(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    title: row['title'] as String? ?? '',
    description: row['description'] as String? ?? '',
    level: (row['level'] as int?) ?? 1,
    archived: dbBool(row['archived']),
    completedOn: LocalDate.tryParse(row['completed_on'] as String?),
  );
}
