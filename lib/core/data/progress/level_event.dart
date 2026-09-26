import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart';

import '../database/sync_record.dart';

/// "Reached [level] in [domain]" — an append-only progression event.
///
/// Its uid is deterministic ([levelEventUid]), so reaching the same level
/// again (after dropping a level, or on another device) never pays XP twice.
class LevelEvent extends SyncRecord {
  const LevelEvent({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.domain,
    required this.subjectUid,
    required this.level,
    required this.date,
  });

  final LevelDomain domain;

  /// Habit / quest uid; empty for per-user progressions (finance, activity).
  final String subjectUid;
  final int level;
  final LocalDate date;

  @override
  Map<String, dynamic> get fields => {
    'domain': domain.name,
    'subject_uid': subjectUid,
    'level': level,
    'date': date.key,
  };

  LevelUpSource toXpSource() => LevelUpSource(
    domain: domain,
    subjectUid: subjectUid,
    level: level,
    date: date,
  );

  @override
  LevelEvent withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => LevelEvent(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    domain: domain,
    subjectUid: subjectUid,
    level: level,
    date: date,
  );

  static LevelEvent fromRow(Map<String, dynamic> row) => LevelEvent(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    domain: LevelDomain.tryParse(row['domain'] as String?) ?? LevelDomain.habit,
    subjectUid: row['subject_uid'] as String? ?? '',
    level: (row['level'] as int?) ?? 1,
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
  );
}

class LevelEventTable extends DbTable<LevelEvent> {
  @override
  String get tableName => 'level_events';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('domain', notNull: true),
    DbColumn.text('subject_uid', defaultValue: ''),
    DbColumn.integer('level', notNull: true),
    DbColumn.text('date', notNull: true),
  ];

  @override
  LevelEvent fromRow(Map<String, dynamic> row) => LevelEvent.fromRow(row);
}
