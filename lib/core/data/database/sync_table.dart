import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart';

import '../sync/syncable.dart';
import 'sync_record.dart';

/// Shared data access for a [SyncRecord] table: live-row queries, upsert by
/// [SyncRecord.uid], soft deletes and the sync outbox.
class SyncTable<T extends SyncRecord> {
  SyncTable(
    this._table, {
    required this.collection,
    this.indexes = const [],
    Iterable<LocalDate> Function(T record)? xpDates,
  }) : _xpDates = xpDates;

  final DbTable<T> _table;

  /// Firestore collection the rows mirror to.
  final String collection;

  /// Column lists to index, e.g. `['habit_uid']` or `['date']`.
  final List<List<String>> indexes;

  /// Days on which a row earns XP (to re-derive after remote changes).
  final Iterable<LocalDate> Function(T record)? _xpDates;

  String get tableName => _table.tableName;

  Future<void> create(JustDatabase db) async {
    await _table.createTable(db);
    for (final columns in indexes) {
      final name = 'idx_${tableName}_${columns.join('_')}';
      final result = await db.execute(
        'CREATE INDEX IF NOT EXISTS $name ON $tableName (${columns.join(', ')})',
      );
      if (!result.success) {
        throw StateError('Index $name failed: ${result.errorMessage}');
      }
    }
  }

  /// Rows that are not soft-deleted, optionally filtered by [where].
  Future<List<T>> live(
    JustDatabase db, {
    String? where,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) => _table.findAll(
    db,
    where: where == null
        ? 'deleted_at IS NULL'
        : '($where) AND deleted_at IS NULL',
    orderBy: orderBy,
    descending: descending,
    limit: limit,
  );

  Future<T?> byUid(
    JustDatabase db,
    String uid, {
    bool includeDeleted = false,
  }) => _table.findFirst(
    db,
    where: includeDeleted
        ? 'uid = ${sqlString(uid)}'
        : 'uid = ${sqlString(uid)} AND deleted_at IS NULL',
  );

  Future<T> insert(JustDatabase db, T record) => _table.insert(db, record);

  /// Inserts [record], or overwrites the row with the same uid (reviving it
  /// if it was soft-deleted). Returns the stored row.
  Future<T> upsert(JustDatabase db, T record) async {
    final existing = await byUid(db, record.uid, includeDeleted: true);
    if (existing == null) return _table.insert(db, record);
    final merged =
        record.withMeta(
              id: existing.id,
              updatedAt: record.updatedAt,
              deletedAt: record.deletedAt,
              clearDeleted: record.deletedAt == null,
            )
            as T;
    await _table.update(db, merged);
    return merged;
  }

  /// Writes [record] over its existing row (matched by local id).
  Future<void> update(JustDatabase db, T record) => _table.update(db, record);

  /// Tombstones the row so the delete syncs to other devices.
  Future<void> softDelete(JustDatabase db, String uid, String nowIso) async {
    final existing = await byUid(db, uid);
    if (existing == null) return;
    await _table.update(
      db,
      existing.withMeta(updatedAt: nowIso, deletedAt: nowIso) as T,
    );
  }

  /// Merges a document downloaded from the cloud.
  ///
  /// Last writer wins on `updated_at`: a local row that is as new or newer is
  /// kept (it will upload itself). Returns the days whose XP may have changed
  /// (from both the old and the new version of the row), or `null` when the
  /// document was ignored.
  Future<Set<LocalDate>?> applyRemote(
    JustDatabase db,
    Map<String, dynamic> data,
  ) async {
    final remote = _table.fromRow({...data, 'id': null, 'synced': true});
    final local = await byUid(db, remote.uid, includeDeleted: true);
    if (local != null &&
        compareStamps(local.updatedAt, remote.updatedAt) >= 0) {
      return null;
    }
    final merged =
        remote.withMeta(
              id: local?.id,
              updatedAt: remote.updatedAt,
              deletedAt: remote.deletedAt,
              clearDeleted: remote.deletedAt == null,
              synced: true,
            )
            as T;
    if (local == null) {
      await _table.insert(db, merged);
    } else {
      await _table.update(db, merged);
    }
    final dates = _xpDates;
    if (dates == null) return const {};
    return {...dates(merged), if (local != null) ...dates(local)};
  }

  /// Unsynced rows (including tombstones) ready for upload.
  ///
  /// `markSynced` only clears the flag if the row still has the same
  /// `updated_at`, so an edit made during the upload is not lost.
  Future<List<SyncPush>> pending(JustDatabase db) async {
    final rows = await _table.findAll(db, where: 'synced = FALSE');
    return [
      for (final row in rows)
        SyncPush(
          collection: collection,
          docId: row.uid,
          data: row.toSyncMap(),
          markSynced: () => _table.updateWhere(
            db,
            {'synced': true},
            'uid = ${sqlString(row.uid)} AND '
            'updated_at = ${sqlString(row.updatedAt)}',
          ),
        ),
    ];
  }
}
