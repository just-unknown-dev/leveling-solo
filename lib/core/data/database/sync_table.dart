import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart';

import '../sync/syncable.dart';
import 'sync_record.dart';

/// Shared data access for a [SyncRecord] table: live-row queries, upsert by
/// [SyncRecord.uid], soft deletes (and their undo) and the sync outbox.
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

  /// Soft-deleted rows (tombstones), optionally filtered by [where].
  Future<List<T>> deleted(JustDatabase db, {String? where}) => _table.findAll(
    db,
    where: where == null
        ? 'deleted_at IS NOT NULL'
        : '($where) AND deleted_at IS NOT NULL',
  );

  /// Inserts [record], or overwrites the row with the same uid (reviving it
  /// if it was soft-deleted). Returns the stored row.
  Future<T> upsert(JustDatabase db, T record) async {
    final existing = await byUid(db, record.uid, includeDeleted: true);
    if (existing == null) return _table.insert(db, record);
    final merged =
        record.withMeta(
              id: existing.id,
              updatedAt: nextStamp(record.updatedAt, existing.updatedAt),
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
      existing.withMeta(
            updatedAt: nextStamp(nowIso, existing.updatedAt),
            deletedAt: nowIso,
          )
          as T,
    );
  }

  /// Reverses a soft delete (undo): clears `deleted_at`, stamps a newer
  /// `updated_at` and queues the row for upload, so the revival syncs and
  /// wins over the tombstone on other devices.
  ///
  /// With [deletedAt], only a row tombstoned at exactly that instant is
  /// restored (e.g. children deleted together with their parent). Returns
  /// whether a row was restored.
  Future<bool> restore(
    JustDatabase db,
    String uid,
    String nowIso, {
    String? deletedAt,
  }) async => await _revive(db, uid, nowIso, deletedAt: deletedAt) != null;

  /// [restore], returning the days on which the revived row earns XP (empty
  /// when nothing was restored or the table earns no XP).
  Future<Set<LocalDate>> restoreXpDates(
    JustDatabase db,
    String uid,
    String nowIso, {
    String? deletedAt,
  }) async {
    final revived = await _revive(db, uid, nowIso, deletedAt: deletedAt);
    final dates = _xpDates;
    if (revived == null || dates == null) return {};
    return dates(revived).toSet();
  }

  Future<T?> _revive(
    JustDatabase db,
    String uid,
    String nowIso, {
    String? deletedAt,
  }) async {
    final existing = await byUid(db, uid, includeDeleted: true);
    if (existing == null || !existing.isDeleted) return null;
    if (deletedAt != null && existing.deletedAt != deletedAt) return null;
    final revived =
        existing.withMeta(
              updatedAt: nextStamp(nowIso, existing.updatedAt),
              clearDeleted: true,
            )
            as T;
    await _table.update(db, revived);
    return revived;
  }

  /// The `updated_at` for a local write to a row last stamped [previous]:
  /// [nowIso], or 1 ms after [previous] when the clock has not moved past it
  /// (same millisecond, or a clock that went backwards).
  ///
  /// Every local write must be strictly newer than the version it replaces:
  /// otherwise it loses last-writer-wins on other devices, and the
  /// `markSynced` of an in-flight upload of the older version (matched on
  /// `updated_at`) would clear its outbox flag.
  static String nextStamp(String nowIso, String previous) =>
      compareStamps(nowIso, previous) > 0
      ? nowIso
      : utcIsoMillis(
          DateTime.parse(previous).add(const Duration(milliseconds: 1)),
        );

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
