import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import 'custom_food.dart';
import 'saved_meal.dart';

/// The user's own food library: custom foods and saved meals. Both sync;
/// neither earns XP (logging them does, through food entries).
///
/// Writes are validated against the cloud rules' bounds (the `max*`
/// constants) and throw [ArgumentError] when out of range, because a record
/// the server rejects would stay stuck in the upload queue.
class UserFoodsRepository implements SyncableRepository {
  UserFoodsRepository(this._appDb);

  /// Cloud-rule bounds.
  static const int maxNameLength = 80;
  static const double maxKcalPer100 = 900;
  static const double maxMacroPer100 = 100;
  static const int maxUnitsLength = 1000;
  static const int maxItemsLength = 8000;
  static const double maxUnitGrams = 5000;
  static const double maxDefaultQty = 5000;

  final AppDatabase _appDb;
  final SyncTable<CustomFood> _foods = SyncTable(
    CustomFoodTable(),
    collection: 'custom_foods',
  );
  final SyncTable<SavedMeal> _meals = SyncTable(
    SavedMealTable(),
    collection: 'saved_meals',
  );

  Future<void> ensureSchema() async {
    await _foods.create(_appDb.db);
    await _meals.create(_appDb.db);
  }

  // --- Custom foods ---

  /// Live custom foods, by name.
  Future<List<CustomFood>> customFoods() async =>
      (await _foods.live(_appDb.db))
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Future<CustomFood?> customFood(String uid) => _foods.byUid(_appDb.db, uid);

  /// Creates [food], or overwrites the one with its uid.
  Future<CustomFood> saveCustomFood(CustomFood food) {
    checkCustomFood(food);
    return _foods.upsert(_appDb.db, food);
  }

  Future<void> deleteCustomFood(String uid, String nowIso) =>
      _foods.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteCustomFood]. Returns whether a food was restored.
  Future<bool> restoreCustomFood(String uid, String nowIso) =>
      _foods.restore(_appDb.db, uid, nowIso);

  // --- Saved meals ---

  /// Live saved meals, by name.
  Future<List<SavedMeal>> savedMeals() async =>
      (await _meals.live(_appDb.db))
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Future<SavedMeal?> savedMeal(String uid) => _meals.byUid(_appDb.db, uid);

  /// Creates [meal], or overwrites the one with its uid.
  Future<SavedMeal> saveMeal(SavedMeal meal) {
    checkSavedMeal(meal);
    return _meals.upsert(_appDb.db, meal);
  }

  Future<void> deleteSavedMeal(String uid, String nowIso) =>
      _meals.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteSavedMeal]. Returns whether a meal was restored.
  Future<bool> restoreSavedMeal(String uid, String nowIso) =>
      _meals.restore(_appDb.db, uid, nowIso);

  // --- Validation (mirrors firestore.rules) ---

  static void checkCustomFood(CustomFood food) {
    _require(food.name.trim().isNotEmpty, 'empty name');
    _require(food.name.length <= maxNameLength, 'name too long');
    final n = food.per100;
    _require(n.kcal >= 0 && n.kcal <= maxKcalPer100, 'kcal ${n.kcal}');
    for (final (label, value) in [
      ('protein', n.protein),
      ('carbs', n.carbs),
      ('fat', n.fat),
      ('fiber', n.fiber),
    ]) {
      _require(value >= 0 && value <= maxMacroPer100, '$label $value');
    }
    for (final unit in food.units) {
      _require(
        unit.grams > 0 && unit.grams <= maxUnitGrams,
        '${unit.kind.id} weighs ${unit.grams}',
      );
    }
    _require(
      CustomFood.encodeUnits(food.units).length <= maxUnitsLength,
      'too many units',
    );
    _require(
      food.defaultQty > 0 && food.defaultQty <= maxDefaultQty,
      'default qty ${food.defaultQty}',
    );
  }

  static void checkSavedMeal(SavedMeal meal) {
    _require(meal.name.trim().isNotEmpty, 'empty name');
    _require(meal.name.length <= maxNameLength, 'name too long');
    _require(meal.items.isNotEmpty, 'no items');
    _require(
      SavedMeal.encodeItems(meal.items).length <= maxItemsLength,
      'too many items',
    );
  }

  static void _require(bool ok, String message) {
    if (!ok) throw ArgumentError('Invalid food library record: $message');
  }

  // --- Sync ---

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'custom_foods': _foods,
    'saved_meals': _meals,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  /// Merges a downloaded record. These records never affect XP, so an
  /// applied document reports no XP dates.
  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) async {
    final table = _syncTables[collection];
    if (table == null) return null;
    final applied = await table.applyRemote(_appDb.db, data);
    return applied == null ? null : const {};
  }

  @override
  Future<List<SyncPush>> collectPending() async => [
    ...await _foods.pending(_appDb.db),
    ...await _meals.pending(_appDb.db),
  ];
}
