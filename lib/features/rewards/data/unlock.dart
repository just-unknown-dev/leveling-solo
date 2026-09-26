import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart' show LocalDate;

import '../../../core/data/database/sync_record.dart';

/// Something earned once: an achievement, or a weekly boss defeat.
///
/// The uid is deterministic (`ach:<achievement>` or `boss:<week key>`), so
/// earning it on two devices is a single record and it pays motes once.
class Unlock extends SyncRecord {
  const Unlock({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.kind,
    required this.ref,
    this.bossId,
    required this.date,
    required this.motes,
  });

  /// An achievement ([ref] is its `AchievementId` name).
  factory Unlock.achievement({
    required String ref,
    required int motes,
    required LocalDate date,
    required String ownerUid,
    required String nowIso,
  }) => Unlock(
    uid: achievementUid(ref),
    ownerUid: ownerUid,
    createdAt: nowIso,
    updatedAt: nowIso,
    kind: kindAchievement,
    ref: ref,
    date: date,
    motes: motes,
  );

  /// The boss of ISO week [ref] (e.g. `2026-W39`) was defeated on [date].
  factory Unlock.boss({
    required String ref,
    required String bossId,
    required int motes,
    required LocalDate date,
    required String ownerUid,
    required String nowIso,
  }) => Unlock(
    uid: bossUid(ref),
    ownerUid: ownerUid,
    createdAt: nowIso,
    updatedAt: nowIso,
    kind: kindBoss,
    ref: ref,
    bossId: bossId,
    date: date,
    motes: motes,
  );

  /// [kind] values.
  static const String kindAchievement = 'achievement';
  static const String kindBoss = 'boss';

  /// Deterministic uid of an achievement unlock (by achievement id).
  static String achievementUid(String achievementId) => 'ach:$achievementId';

  /// Deterministic uid of a boss defeat (by ISO week key, e.g. `2026-W39`).
  static String bossUid(String weekKey) => 'boss:$weekKey';

  /// Uid for [kind] and [ref].
  static String uidFor(String kind, String ref) =>
      kind == kindBoss ? bossUid(ref) : achievementUid(ref);

  /// [kindAchievement] or [kindBoss].
  final String kind;

  /// Achievement id, or the ISO week key of a boss defeat.
  final String ref;

  /// Which boss was defeated (boss unlocks only).
  final String? bossId;
  final LocalDate date;

  /// Motes the unlock paid out.
  final int motes;

  bool get isAchievement => kind == kindAchievement;
  bool get isBoss => kind == kindBoss;

  @override
  Map<String, dynamic> get fields => {
    'kind': kind,
    'ref': ref,
    'boss_id': bossId,
    'date': date.key,
    'motes': motes,
  };

  @override
  Unlock withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => Unlock(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    kind: kind,
    ref: ref,
    bossId: bossId,
    date: date,
    motes: motes,
  );

  static Unlock fromRow(Map<String, dynamic> row) => Unlock(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    kind: row['kind'] as String? ?? kindAchievement,
    ref: row['ref'] as String? ?? '',
    bossId: row['boss_id'] as String?,
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
    motes: (row['motes'] as int?) ?? 0,
  );
}

/// ORM table mapping for [Unlock].
class UnlockTable extends DbTable<Unlock> {
  @override
  String get tableName => 'unlocks';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('kind', notNull: true),
    DbColumn.text('ref', notNull: true),
    DbColumn.text('boss_id'),
    DbColumn.text('date', notNull: true),
    DbColumn.integer('motes', defaultValue: 0),
  ];

  @override
  Unlock fromRow(Map<String, dynamic> row) => Unlock.fromRow(row);
}
