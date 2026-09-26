import 'package:leveling_core/leveling_core.dart';

import '../../leveling/xp_engine.dart';
import '../database/app_database.dart';
import '../database/sync_record.dart';
import '../database/sync_table.dart';
import '../sync/sync_service.dart';
import 'level_event.dart';

/// Stores level-up events for every progression (habits, quests, activity,
/// finance) and exposes them as XP sources.
class LevelEventRepository implements SyncableRepository, XpSourceProvider {
  LevelEventRepository(this._appDb, {required String Function() ownerUid})
    : _ownerUid = ownerUid;

  final AppDatabase _appDb;
  final String Function() _ownerUid;
  final SyncTable<LevelEvent> _events = SyncTable(
    LevelEventTable(),
    collection: 'level_events',
    xpDates: (e) => [e.date],
    indexes: [
      ['domain', 'subject_uid'],
      ['date'],
    ],
  );

  Future<void> ensureSchema() => _events.create(_appDb.db);

  /// Records reaching [level] on [date]. Idempotent: re-recording the same
  /// level keeps the original date (and XP).
  Future<LevelEvent> record({
    required LevelDomain domain,
    String subjectUid = '',
    required int level,
    required LocalDate date,
    required String nowIso,
  }) async {
    final uid = levelEventUid(domain, subjectUid, level);
    final existing = await _events.byUid(_appDb.db, uid);
    if (existing != null) return existing;
    return _events.upsert(
      _appDb.db,
      LevelEvent(
        uid: uid,
        ownerUid: _ownerUid(),
        createdAt: nowIso,
        updatedAt: nowIso,
        domain: domain,
        subjectUid: subjectUid,
        level: level,
        date: date,
      ),
    );
  }

  /// Events for one progression, oldest level first.
  Future<List<LevelEvent>> forSubject(
    LevelDomain domain, [
    String subjectUid = '',
  ]) => _events.live(
    _appDb.db,
    where:
        'domain = ${sqlString(domain.name)} AND '
        'subject_uid = ${sqlString(subjectUid)}',
    orderBy: 'level',
  );

  /// Tombstones every event of a deleted subject (e.g. a quest) and returns
  /// the dates whose XP must be re-derived.
  Future<Set<LocalDate>> deleteForSubject(
    LevelDomain domain,
    String subjectUid, {
    required String nowIso,
  }) async {
    final events = await forSubject(domain, subjectUid);
    for (final event in events) {
      await _events.softDelete(_appDb.db, event.uid, nowIso);
    }
    return {for (final event in events) event.date};
  }

  /// Undoes [deleteForSubject]: revives the subject's tombstoned events (only
  /// those deleted at exactly [deletedAt] when given) and returns the dates
  /// whose XP must be re-derived.
  Future<Set<LocalDate>> restoreForSubject(
    LevelDomain domain,
    String subjectUid, {
    String? deletedAt,
    required String nowIso,
  }) async {
    final tombstones = await _events.deleted(
      _appDb.db,
      where: [
        'domain = ${sqlString(domain.name)}',
        'subject_uid = ${sqlString(subjectUid)}',
        if (deletedAt != null) 'deleted_at = ${sqlString(deletedAt)}',
      ].join(' AND '),
    );
    return {
      for (final event in tombstones)
        ...await _events.restoreXpDates(_appDb.db, event.uid, nowIso),
    };
  }

  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async => [
    for (final event in await _events.live(
      _appDb.db,
      where: 'date = ${sqlString(date.key)}',
    ))
      event.toXpSource(),
  ];

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'level_events': _events,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) => _syncTables[collection]?.applyRemote(_appDb.db, data) ?? Future.value();

  @override
  Future<List<SyncPush>> collectPending() => _events.pending(_appDb.db);
}
