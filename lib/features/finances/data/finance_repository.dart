import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import 'finance_table.dart';
import 'money_transaction.dart';

/// Data access for money transactions.
class FinanceRepository implements SyncableRepository, XpSourceProvider {
  FinanceRepository(this._appDb);

  final AppDatabase _appDb;
  final SyncTable<MoneyTransaction> _transactions = SyncTable(
    MoneyTransactionTable(),
    collection: 'transactions',
    xpDates: (t) => [t.date],
    indexes: [
      ['date'],
    ],
  );

  Future<void> ensureSchema() => _transactions.create(_appDb.db);

  Future<MoneyTransaction> add(MoneyTransaction t) =>
      _transactions.insert(_appDb.db, t);

  Future<void> delete(String uid, String nowIso) =>
      _transactions.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [delete]. Returns the days whose XP must be re-derived (empty
  /// when there was nothing to restore).
  Future<Set<LocalDate>> restoreTransaction(String uid, String nowIso) =>
      _transactions.restoreXpDates(_appDb.db, uid, nowIso);

  /// Transactions dated within [start]..[end] (inclusive), newest first.
  Future<List<MoneyTransaction>> inRange(LocalDate start, LocalDate end) =>
      _transactions.live(
        _appDb.db,
        where:
            'date >= ${sqlString(start.key)} AND date <= ${sqlString(end.key)}',
        orderBy: 'date',
        descending: true,
      );

  Future<List<MoneyTransaction>> recent({int limit = 50}) => _transactions.live(
    _appDb.db,
    orderBy: 'created_at',
    descending: true,
    limit: limit,
  );

  Future<List<MoneyTransaction>> onDate(LocalDate date) =>
      _transactions.live(_appDb.db, where: 'date = ${sqlString(date.key)}');

  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async => [
    for (final t in await onDate(date)) t.toXpSource(),
  ];

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'transactions': _transactions,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) => _syncTables[collection]?.applyRemote(_appDb.db, data) ?? Future.value();

  @override
  Future<List<SyncPush>> collectPending() => _transactions.pending(_appDb.db);
}
