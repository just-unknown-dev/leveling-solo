import '../../../core/data/database/app_database.dart';
import '../../../core/data/sync/sync_service.dart';
import 'finance_table.dart';
import 'money_transaction.dart';

/// Data-access layer for money transactions.
///
/// just_database is the single source of truth; this class hides the SQL/ORM
/// details and exposes the unsynced rows for Firestore mirroring.
class FinanceRepository implements SyncableRepository {
  FinanceRepository(this._appDb);

  final AppDatabase _appDb;
  final MoneyTransactionTable _tx = MoneyTransactionTable();

  /// Creates tables if they do not exist. Called once during bootstrap.
  Future<void> ensureSchema() async {
    await _tx.createTable(_appDb.db);
    await _ensureColumnExists(
      'subcategory',
      "ALTER TABLE transactions ADD COLUMN subcategory TEXT DEFAULT ''",
    );
    await _ensureColumnExists(
      'tags_json',
      "ALTER TABLE transactions ADD COLUMN tags_json TEXT DEFAULT '[]'",
    );
  }

  Future<void> _ensureColumnExists(String column, String alterSql) async {
    final schema = await _appDb.db.query(
      "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'transactions' LIMIT 1",
    );
    final sql =
        (schema.rows.isEmpty ? '' : (schema.rows.first['sql'] as String? ?? ''))
            .toLowerCase();
    if (sql.contains(column.toLowerCase())) return;
    await _appDb.db.execute(alterSql);
  }

  Future<MoneyTransaction> add(MoneyTransaction t) => _tx.insert(_appDb.db, t);

  Future<void> delete(int id) => _tx.deleteById(_appDb.db, id);

  /// All transactions in the inclusive [start]..[end] date range (yyyy-MM-dd).
  Future<List<MoneyTransaction>> transactionsInRange(
    String start,
    String end,
  ) => _tx.findAll(
    _appDb.db,
    where: "date >= '$start' AND date <= '$end'",
    orderBy: 'date',
    descending: true,
  );

  Future<List<MoneyTransaction>> recentTransactions({int limit = 50}) =>
      _tx.findAll(
        _appDb.db,
        orderBy: 'created_at',
        descending: true,
        limit: limit,
      );

  // --- Sync helpers ---

  Future<List<MoneyTransaction>> unsynced() =>
      _tx.findAll(_appDb.db, where: 'synced = FALSE');

  Future<void> markSynced(int id) =>
      _tx.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  @override
  Future<List<SyncPush>> collectPending() async {
    final pushes = <SyncPush>[];
    for (final t in await unsynced()) {
      if (t.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'transactions',
          docId: t.id!.toString(),
          data: t.toMap(),
          markSynced: () => markSynced(t.id!),
        ),
      );
    }
    return pushes;
  }
}
