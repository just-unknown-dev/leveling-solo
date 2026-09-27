import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart' show LocalDate;

import '../../../core/data/database/sync_record.dart';

/// One finished mini-game play. A day has a fixed number of play slots; the
/// uid is `play:<date>:<slot>`, so a slot played on two devices is a single
/// record. Sessions pay motes, never XP.
class GameSession extends SyncRecord {
  const GameSession({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.game,
    required this.date,
    required this.slot,
    required this.score,
    required this.motes,
    required this.durationSeconds,
  });

  /// Game ids ([game] values).
  static const String hop = 'hop';
  static const String breathe = 'breathe';
  static const String firefly = 'firefly';
  static const String glide = 'glide';
  static const String lantern = 'lantern';
  static const List<String> games = [hop, breathe, firefly, glide, lantern];

  /// Deterministic uid of play [slot] (1-based) on [date].
  static String uidFor(LocalDate date, int slot) => 'play:${date.key}:$slot';

  /// One of [games].
  final String game;
  final LocalDate date;

  /// 1-based play slot of the day.
  final int slot;
  final int score;

  /// Motes the play paid out.
  final int motes;
  final int durationSeconds;

  @override
  Map<String, dynamic> get fields => {
    'game': game,
    'date': date.key,
    'slot': slot,
    'score': score,
    'motes': motes,
    'duration_s': durationSeconds,
  };

  @override
  GameSession withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => GameSession(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    game: game,
    date: date,
    slot: slot,
    score: score,
    motes: motes,
    durationSeconds: durationSeconds,
  );

  static GameSession fromRow(Map<String, dynamic> row) => GameSession(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    game: row['game'] as String? ?? hop,
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
    slot: (row['slot'] as int?) ?? 1,
    score: (row['score'] as int?) ?? 0,
    motes: (row['motes'] as int?) ?? 0,
    durationSeconds: (row['duration_s'] as int?) ?? 0,
  );
}

/// ORM table mapping for [GameSession].
class GameSessionTable extends DbTable<GameSession> {
  @override
  String get tableName => 'game_sessions';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('game', notNull: true),
    DbColumn.text('date', notNull: true),
    DbColumn.integer('slot', notNull: true),
    DbColumn.integer('score', defaultValue: 0),
    DbColumn.integer('motes', defaultValue: 0),
    DbColumn.integer('duration_s', defaultValue: 0),
  ];

  @override
  GameSession fromRow(Map<String, dynamic> row) => GameSession.fromRow(row);
}
