import '../../../core/data/database/app_database.dart';
import '../../../core/data/sync/sync_service.dart';
import 'activity_log.dart';
import 'food_entry.dart';
import 'health_table.dart';

/// Data-access layer for nutrition (food entries) and physical-activity logs.
///
/// just_database is the single source of truth; this class hides the SQL/ORM
/// details and exposes the unsynced rows for Firestore mirroring.
class HealthRepository implements SyncableRepository {
  HealthRepository(this._appDb);

  final AppDatabase _appDb;
  final FoodEntryTable _food = FoodEntryTable();
  final ActivityLogTable _activities = ActivityLogTable();

  /// Creates tables if they do not exist. Called once during bootstrap.
  Future<void> ensureSchema() async {
    await _food.createTable(_appDb.db);
    await _activities.createTable(_appDb.db);
  }

  // --- Food ---

  Future<FoodEntry> addFood(FoodEntry entry) => _food.insert(_appDb.db, entry);

  Future<void> deleteFood(int id) => _food.deleteById(_appDb.db, id);

  Future<List<FoodEntry>> foodForDate(String date) =>
      _food.findAll(_appDb.db, where: "date = '$date'", orderBy: 'created_at');

  // --- Activity ---

  Future<ActivityLog> logActivity(ActivityLog log) =>
      _activities.insert(_appDb.db, log);

  Future<void> deleteActivity(int id) => _activities.deleteById(_appDb.db, id);

  Future<List<ActivityLog>> activitiesForDate(String date) =>
      _activities.findAll(
        _appDb.db,
        where: "date = '$date'",
        orderBy: 'created_at',
        descending: true,
      );

  Future<List<ActivityLog>> recentActivities({int limit = 50}) => _activities
      .findAll(_appDb.db, orderBy: 'date', descending: true, limit: limit);

  /// Distinct dates on which at least one qualifying session was logged within
  /// the inclusive [start]..[end] range.
  Future<List<ActivityLog>> activitiesInRange(String start, String end) =>
      _activities.findAll(
        _appDb.db,
        where: "date >= '$start' AND date <= '$end'",
        orderBy: 'date',
        descending: true,
      );

  // --- Sync helpers ---

  Future<List<FoodEntry>> unsyncedFood() =>
      _food.findAll(_appDb.db, where: 'synced = FALSE');

  Future<List<ActivityLog>> unsyncedActivities() =>
      _activities.findAll(_appDb.db, where: 'synced = FALSE');

  Future<void> markFoodSynced(int id) =>
      _food.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  Future<void> markActivitySynced(int id) =>
      _activities.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  @override
  Future<List<SyncPush>> collectPending() async {
    final pushes = <SyncPush>[];
    for (final entry in await unsyncedFood()) {
      if (entry.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'food_entries',
          docId: entry.id!.toString(),
          data: entry.toMap(),
          markSynced: () => markFoodSynced(entry.id!),
        ),
      );
    }
    for (final log in await unsyncedActivities()) {
      if (log.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'activity_logs',
          docId: log.id!.toString(),
          data: log.toMap(),
          markSynced: () => markActivitySynced(log.id!),
        ),
      );
    }
    return pushes;
  }
}
