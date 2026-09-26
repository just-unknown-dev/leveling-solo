import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import 'activity_log.dart';
import 'food_entry.dart';
import 'health_table.dart';

/// Data access for nutrition (food entries) and physical-activity logs.
class HealthRepository implements SyncableRepository, XpSourceProvider {
  HealthRepository(this._appDb);

  final AppDatabase _appDb;
  final SyncTable<FoodEntry> _food = SyncTable(
    FoodEntryTable(),
    collection: 'food_entries',
    xpDates: (f) => [f.date],
    indexes: [
      ['date'],
    ],
  );
  final SyncTable<ActivityLog> _activities = SyncTable(
    ActivityLogTable(),
    collection: 'activity_logs',
    xpDates: (a) => [a.date],
    indexes: [
      ['date'],
    ],
  );

  Future<void> ensureSchema() async {
    await _food.create(_appDb.db);
    await _activities.create(_appDb.db);
  }

  // --- Food ---

  Future<FoodEntry> addFood(FoodEntry entry) => _food.insert(_appDb.db, entry);

  Future<void> deleteFood(String uid, String nowIso) =>
      _food.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteFood]. Returns the days whose XP must be re-derived
  /// (empty when there was nothing to restore).
  Future<Set<LocalDate>> restoreFood(String uid, String nowIso) =>
      _food.restoreXpDates(_appDb.db, uid, nowIso);

  Future<List<FoodEntry>> foodForDate(LocalDate date) => _food.live(
    _appDb.db,
    where: 'date = ${sqlString(date.key)}',
    orderBy: 'created_at',
  );

  /// Foods logged on or after [since], newest first, keeping only the latest
  /// entry per name (case-insensitive); at most [limit] of them.
  Future<List<FoodEntry>> recentFoods(LocalDate since, {int limit = 8}) async {
    final entries = await _food.live(
      _appDb.db,
      where: 'date >= ${sqlString(since.key)}',
      orderBy: 'created_at',
      descending: true,
    );
    final seen = <String>{};
    final distinct = <FoodEntry>[];
    for (final entry in entries) {
      final key = entry.name.trim().toLowerCase();
      if (key.isEmpty || !seen.add(key)) continue;
      distinct.add(entry);
      if (distinct.length == limit) break;
    }
    return distinct;
  }

  // --- Activity ---

  Future<ActivityLog> addActivity(ActivityLog log) =>
      _activities.insert(_appDb.db, log);

  Future<void> deleteActivity(String uid, String nowIso) =>
      _activities.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteActivity]. Returns the days whose XP must be re-derived
  /// (empty when there was nothing to restore).
  Future<Set<LocalDate>> restoreActivity(String uid, String nowIso) =>
      _activities.restoreXpDates(_appDb.db, uid, nowIso);

  Future<List<ActivityLog>> activitiesForDate(LocalDate date) =>
      _activities.live(
        _appDb.db,
        where: 'date = ${sqlString(date.key)}',
        orderBy: 'created_at',
        descending: true,
      );

  Future<List<ActivityLog>> recentActivities({int limit = 50}) => _activities
      .live(_appDb.db, orderBy: 'created_at', descending: true, limit: limit);

  /// Sessions dated on or after [start].
  Future<List<ActivityLog>> activitiesSince(LocalDate start) =>
      _activities.live(_appDb.db, where: 'date >= ${sqlString(start.key)}');

  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async => [
    for (final entry in await foodForDate(date)) entry.toXpSource(),
    for (final log in await activitiesForDate(date)) log.toXpSource(),
  ];

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'food_entries': _food,
    'activity_logs': _activities,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) => _syncTables[collection]?.applyRemote(_appDb.db, data) ?? Future.value();

  @override
  Future<List<SyncPush>> collectPending() async => [
    ...await _food.pending(_appDb.db),
    ...await _activities.pending(_appDb.db),
  ];
}
