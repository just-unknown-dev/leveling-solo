import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import 'activity_log.dart';
import 'food_entry.dart';
import 'health_table.dart';
import 'meal_group.dart';

/// Data access for nutrition (food entries) and physical-activity logs.
///
/// Food entries logged together form a meal ([FoodEntry.mealId]); a meal is
/// one food log for XP (see [xpSourcesOn]).
///
/// Food writes are validated against the cloud rules' bounds (the `max*`
/// constants) and throw [ArgumentError] when out of range, because a record
/// the server rejects would stay stuck in the upload queue.
class HealthRepository implements SyncableRepository, XpSourceProvider {
  HealthRepository(this._appDb);

  /// Cloud-rule bounds for food entries.
  static const int maxNameLength = 200;
  static const int maxGrams = 5000;

  /// Most of a counted unit (pieces, katoris, …) in one entry.
  static const double maxUnitQty = 100;

  /// Most grams or millilitres in one entry, as a quantity.
  static const double maxWeightQty = 5000;
  static const int maxUnitLength = 20;
  static const int maxFoodIdLength = 100;
  static const int maxMealIdLength = 64;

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
    // Tables from before meals, amounts and fibre gain those columns.
    await _food.ensureColumns(_appDb.db);
    await _activities.create(_appDb.db);
  }

  // --- Food ---

  Future<FoodEntry> addFood(FoodEntry entry) {
    checkFood(entry);
    return _food.insert(_appDb.db, entry);
  }

  /// Stores the items of one meal (they share its meal id), in order.
  Future<List<FoodEntry>> addFoods(List<FoodEntry> entries) async {
    entries.forEach(checkFood);
    return [for (final entry in entries) await _food.insert(_appDb.db, entry)];
  }

  /// Writes [entry] over its live row (an edit). Returns false when the
  /// entry no longer exists or was deleted.
  Future<bool> updateFood(FoodEntry entry, String nowIso) async {
    checkFood(entry);
    final existing = await _food.byUid(_appDb.db, entry.uid);
    if (existing == null) return false;
    await _food.update(
      _appDb.db,
      entry.withMeta(
        id: existing.id,
        updatedAt: SyncTable.nextStamp(nowIso, existing.updatedAt),
      ),
    );
    return true;
  }

  Future<FoodEntry?> foodByUid(String uid) => _food.byUid(_appDb.db, uid);

  Future<void> deleteFood(String uid, String nowIso) =>
      _food.softDelete(_appDb.db, uid, nowIso);

  /// The live items of meal [mealId], in logging order.
  Future<List<FoodEntry>> mealEntries(String mealId) async {
    final id = sqlString(mealId);
    final entries = await _food.live(
      _appDb.db,
      where: 'meal_id = $id OR (meal_id IS NULL AND uid = $id)',
    );
    return entries..sort(compareLoggingOrder);
  }

  /// Deletes every live item of meal [mealId] at the same instant. Returns
  /// the items as they were, for undo.
  Future<List<FoodEntry>> deleteMeal(String mealId, String nowIso) async {
    final entries = await mealEntries(mealId);
    for (final entry in entries) {
      await _food.softDelete(_appDb.db, entry.uid, nowIso);
    }
    return entries;
  }

  /// Undoes [deleteFood]. Returns the days whose XP must be re-derived
  /// (empty when there was nothing to restore).
  Future<Set<LocalDate>> restoreFood(String uid, String nowIso) =>
      _food.restoreXpDates(_appDb.db, uid, nowIso);

  /// The day's live entries in logging order.
  Future<List<FoodEntry>> foodForDate(LocalDate date) async =>
      (await _food.live(_appDb.db, where: 'date = ${sqlString(date.key)}'))
        ..sort(compareLoggingOrder);

  /// Foods logged on or after [since], newest first, keeping only the latest
  /// entry per name (case-insensitive); at most [limit] of them. Each entry
  /// carries what re-logging it needs: its food id, unit and quantity (or,
  /// for a quick entry, its values).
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

  /// One food-log source per meal (so a meal earns once, and keeps its XP
  /// while any of its items is live) plus one source per session.
  @override
  Future<List<XpSource>> xpSourcesOn(LocalDate date) async => [
    ...foodLogSources([
      for (final entry in await foodForDate(date)) entry.toXpItem(),
    ]),
    for (final log in await activitiesForDate(date)) log.toXpSource(),
  ];

  // --- Validation (mirrors firestore.rules) ---

  /// Throws [ArgumentError] when [entry] is outside the cloud rules' bounds.
  static void checkFood(FoodEntry entry) {
    void require(bool ok, String message) {
      if (!ok) throw ArgumentError('Invalid food entry: $message');
    }

    require(entry.name.length <= maxNameLength, 'name too long');
    for (final (label, value) in [
      ('calories', entry.calories),
      ('protein', entry.protein),
      ('carbs', entry.carbs),
      ('fat', entry.fat),
      ('fiber', entry.fiber),
    ]) {
      require(value >= 0, '$label $value');
    }
    final grams = entry.grams;
    require(grams == null || (grams >= 0 && grams <= maxGrams), 'grams');
    final qty = entry.qty;
    final weighed = entry.unitKind?.isWeight ?? false;
    require(
      qty == null || (qty >= 0 && qty <= (weighed ? maxWeightQty : maxUnitQty)),
      'qty $qty',
    );
    require((entry.unit?.length ?? 0) <= maxUnitLength, 'unit too long');
    require((entry.foodId?.length ?? 0) <= maxFoodIdLength, 'food id');
    require(entry.mealId.length <= maxMealIdLength, 'meal id too long');
  }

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
