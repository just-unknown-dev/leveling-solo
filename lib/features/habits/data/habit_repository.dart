import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import 'habit.dart';
import 'habit_table.dart';

/// Data access for habits and their completions.
class HabitRepository implements SyncableRepository, XpSourceProvider {
  HabitRepository(this._appDb);

  final AppDatabase _appDb;
  final SyncTable<Habit> _habits = SyncTable(
    HabitTable(),
    collection: 'habits',
  );
  final SyncTable<HabitCompletion> _completions = SyncTable(
    HabitCompletionTable(),
    collection: 'habit_completions',
    xpDates: (c) => [c.date],
    indexes: [
      ['habit_uid'],
      ['date'],
    ],
  );

  Future<void> ensureSchema() async {
    await _habits.create(_appDb.db);
    await _completions.create(_appDb.db);
  }

  Future<List<Habit>> activeHabits() =>
      _habits.live(_appDb.db, where: 'archived = FALSE', orderBy: 'created_at');

  Future<Habit?> byUid(String uid) => _habits.byUid(_appDb.db, uid);

  Future<Habit> insert(Habit habit) => _habits.insert(_appDb.db, habit);

  Future<void> update(Habit habit) => _habits.update(_appDb.db, habit);

  /// Completion dates per habit uid for [habitUids].
  Future<Map<String, List<LocalDate>>> completionDates(
    Iterable<String> habitUids,
  ) async {
    final uids = habitUids.toList();
    final result = {for (final uid in uids) uid: <LocalDate>[]};
    if (uids.isEmpty) return result;
    final rows = await _completions.live(
      _appDb.db,
      where: 'habit_uid IN (${uids.map(sqlString).join(', ')})',
    );
    for (final row in rows) {
      result[row.habitUid]?.add(row.date);
    }
    return result;
  }

  /// Records (or revives) the completion of [habit] on [date].
  Future<void> complete({
    required Habit habit,
    required LocalDate date,
    required String ownerUid,
    required String nowIso,
  }) => _completions.upsert(
    _appDb.db,
    HabitCompletion(
      uid: habitCompletionUid(habit.uid, date),
      ownerUid: ownerUid,
      createdAt: nowIso,
      updatedAt: nowIso,
      habitUid: habit.uid,
      date: date,
      levelAtCompletion: habit.level,
    ),
  );

  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async => [
    for (final completion in await _completions.live(
      _appDb.db,
      where: 'date = ${sqlString(date.key)}',
    ))
      completion.toXpSource(),
  ];

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'habits': _habits,
    'habit_completions': _completions,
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
    ...await _habits.pending(_appDb.db),
    ...await _completions.pending(_appDb.db),
  ];
}
