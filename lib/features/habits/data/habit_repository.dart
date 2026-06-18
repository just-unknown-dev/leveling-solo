import '../../../core/data/database/app_database.dart';
import '../../../core/data/sync/sync_service.dart';
import 'habit.dart';
import 'habit_table.dart';

/// Data-access layer for habits and their completion logs.
///
/// just_database is the single source of truth on every platform; this class
/// hides the SQL/ORM details from the rest of the app.
class HabitRepository implements SyncableRepository {
  HabitRepository(this._appDb);

  final AppDatabase _appDb;
  final HabitTable _habits = HabitTable();
  final HabitLogTable _logs = HabitLogTable();

  /// Creates tables if they do not exist. Called once during bootstrap.
  Future<void> ensureSchema() async {
    await _habits.createTable(_appDb.db);
    await _logs.createTable(_appDb.db);
  }

  Future<List<Habit>> getHabits() => _habits.findAll(
    _appDb.db,
    where: 'archived = FALSE',
    orderBy: 'created_at',
  );

  Future<Habit?> getById(int id) => _habits.findById(_appDb.db, id);

  Future<Habit> create(Habit habit) => _habits.insert(_appDb.db, habit);

  Future<void> update(Habit habit) => _habits.update(_appDb.db, habit);

  Future<void> archive(int id) =>
      _habits.updateWhere(_appDb.db, {'archived': true}, 'id = $id');

  Future<void> delete(int id) => _habits.deleteById(_appDb.db, id);

  // --- Logs ---

  Future<HabitLog> addLog(HabitLog log) => _logs.insert(_appDb.db, log);

  Future<List<HabitLog>> logsForHabit(int habitId) => _logs.findAll(
    _appDb.db,
    where: 'habit_id = $habitId',
    orderBy: 'date',
    descending: true,
  );

  Future<HabitLog?> logForDate(int habitId, String date) => _logs.findFirst(
    _appDb.db,
    where: "habit_id = $habitId AND date = '$date'",
  );

  // --- Sync helpers ---

  Future<List<Habit>> unsyncedHabits() =>
      _habits.findAll(_appDb.db, where: 'synced = FALSE');

  Future<List<HabitLog>> unsyncedLogs() =>
      _logs.findAll(_appDb.db, where: 'synced = FALSE');

  Future<void> markHabitSynced(int id) =>
      _habits.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  Future<void> markLogSynced(int id) =>
      _logs.updateWhere(_appDb.db, {'synced': true}, 'id = $id');

  @override
  Future<List<SyncPush>> collectPending() async {
    final pushes = <SyncPush>[];
    for (final habit in await unsyncedHabits()) {
      if (habit.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'habits',
          docId: habit.id!.toString(),
          data: habit.toMap(),
          markSynced: () => markHabitSynced(habit.id!),
        ),
      );
    }
    for (final log in await unsyncedLogs()) {
      if (log.id == null) continue;
      pushes.add(
        SyncPush(
          collection: 'habit_logs',
          docId: log.id!.toString(),
          data: log.toMap(),
          markSynced: () => markLogSynced(log.id!),
        ),
      );
    }
    return pushes;
  }
}
