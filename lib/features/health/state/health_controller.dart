import 'dart:async';

import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/progress/level_event_repository.dart';
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../data/activity_log.dart';
import '../data/custom_food.dart';
import '../data/food_entry.dart';
import '../data/health_repository.dart';
import '../data/meal_group.dart';
import '../data/saved_meal.dart';
import '../data/user_foods_repository.dart';
import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';

export '../data/meal_group.dart' show MealGroup;
export '../data/saved_meal.dart' show SavedMeal, SavedMealItem;

/// Reactive controller for Health: nutrition logging against daily targets and
/// the 4-level activity path.
///
/// Food is logged as meals: the items of a plate share a meal id, and a meal
/// is one food log (5 XP within the daily limit, the "Log a meal" quest, one
/// boss hit) however many items it has. The user's own foods and saved meals
/// ([customFoods], [savedMeals]) sync with their account.
///
/// The activity level comes from level events and progress from logged
/// sessions ([ActivityRules]); XP always goes through the ledger, so deleting
/// an entry revokes what it earned.
class HealthController {
  HealthController({
    required HealthRepository repository,
    required UserFoodsRepository userFoods,
    required LevelEventRepository levels,
    required XpEngine xpEngine,
    required KvService kv,
    required SyncService sync,
    required Clock clock,
    required UuidV7 uuid,
    required String Function() ownerUid,
  }) : _repo = repository,
       _userFoods = userFoods,
       _levels = levels,
       _xp = xpEngine,
       _kv = kv,
       _sync = sync,
       _clock = clock,
       _uuid = uuid,
       _ownerUid = ownerUid;

  final HealthRepository _repo;
  final UserFoodsRepository _userFoods;
  final LevelEventRepository _levels;
  final XpEngine _xp;
  final KvService _kv;
  final SyncService _sync;
  final Clock _clock;
  final UuidV7 _uuid;
  final String Function() _ownerUid;

  /// How far back [recentFoods] looks, in days (today included).
  static const int recentFoodDays = 14;

  static const int _defaultCalorieTarget = 2000;
  static const int _defaultProteinTarget = 120;
  static const int defaultFiberTarget = 30;

  /// Level 1 counts every day since tracking began.
  static final LocalDate _beginning = LocalDate(1970, 1, 1);

  /// Today's food entries, in logging order.
  final Signal<List<FoodEntry>> todayFood = Signal<List<FoodEntry>>([]);

  /// Today's entries grouped into meals, in logging order.
  late final Computed<List<MealGroup>> todayMeals = Computed(
    () => groupMeals(todayFood.value),
  );

  /// The user's custom foods as library foods (id `custom:<uid>`), by name.
  final Signal<List<FoodDef>> customFoods = Signal<List<FoodDef>>([]);

  /// Saved meals, by name.
  final Signal<List<SavedMeal>> savedMeals = Signal<List<SavedMeal>>([]);

  final Signal<List<ActivityLog>> todayActivities = Signal<List<ActivityLog>>(
    [],
  );
  final Signal<List<ActivityLog>> recentActivities = Signal<List<ActivityLog>>(
    [],
  );
  final Signal<int> calorieTarget = Signal<int>(_defaultCalorieTarget);
  final Signal<int> proteinTarget = Signal<int>(_defaultProteinTarget);

  /// Daily fibre goal in grams (synced setting).
  final Signal<int> fiberTarget = Signal<int>(defaultFiberTarget);
  final Signal<int> activityLevel = Signal<int>(1);

  /// Qualifying active days since the current activity level started.
  final Signal<int> activityProgressDays = Signal<int>(0);
  final Signal<bool> loading = Signal<bool>(false);

  LocalDate _levelStartedOn = _beginning;
  bool _levelingUp = false;

  LocalDate get _today => _clock.today();

  // --- Derived nutrition state ---

  NutritionTotals get _totals => sumNutrition(todayFood.value);
  int get caloriesToday => _totals.calories;
  int get proteinToday => _totals.protein;
  int get carbsToday => _totals.carbs;
  int get fatToday => _totals.fat;
  int get fiberToday => _totals.fiber;

  /// Meals logged today (a meal counts once however many items it has).
  int get mealsToday => todayMeals.value.length;

  double get calorieFraction => calorieTarget.value <= 0
      ? 0
      : (caloriesToday / calorieTarget.value).clamp(0, 1).toDouble();

  double get proteinFraction => proteinTarget.value <= 0
      ? 0
      : (proteinToday / proteinTarget.value).clamp(0, 1).toDouble();

  double get fiberFraction => fiberTarget.value <= 0
      ? 0
      : (fiberToday / fiberTarget.value).clamp(0, 1).toDouble();

  // --- Derived activity state ---

  ActivityLevelInfo get activityLevelInfo =>
      HealthActivityFramework.forLevel(activityLevel.value);

  int get daysRequiredForLevel =>
      ActivityRules.daysRequired(activityLevel.value);

  bool get canLevelUpActivity => ActivityRules.canLevelUp(
    level: activityLevel.value,
    qualifyingDays: activityProgressDays.value,
  );

  /// Qualifying sessions in the current ISO week.
  int get activitiesThisWeek {
    final weekStart = _today.weekStart;
    return recentActivities.value
        .where((a) => a.isQualifying && !a.date.isBefore(weekStart))
        .length;
  }

  Future<void> load() async {
    loading.value = true;
    try {
      calorieTarget.value =
          await _kv.readInt(StorageKeys.dailyCalorieTarget) ??
          _defaultCalorieTarget;
      proteinTarget.value =
          await _kv.readInt(StorageKeys.dailyProteinTarget) ??
          _defaultProteinTarget;
      fiberTarget.value =
          await _kv.readInt(StorageKeys.dailyFiberTarget) ?? defaultFiberTarget;

      final events = await _levels.forSubject(LevelDomain.activity);
      final latest = events.isEmpty ? null : events.last;
      activityLevel.value = latest?.level ?? 1;
      _levelStartedOn = latest?.date ?? _beginning;

      await _refreshDay();
      await _refreshLibrary();
    } finally {
      loading.value = false;
    }
  }

  Future<void> _refreshLibrary() async {
    customFoods.value = [
      for (final food in await _userFoods.customFoods()) food.toFoodDef(),
    ];
    savedMeals.value = await _userFoods.savedMeals();
  }

  Future<void> _refreshDay() async {
    final today = _today;
    todayFood.value = await _repo.foodForDate(today);
    todayActivities.value = await _repo.activitiesForDate(today);
    recentActivities.value = await _repo.recentActivities();
    final sessions = await _repo.activitiesSince(_levelStartedOn);
    activityProgressDays.value = ActivityRules.qualifyingDaysSince(
      sessions.map((s) => (date: s.date, minutes: s.durationMinutes)),
      levelStartedOn: _levelStartedOn,
      today: today,
    );
  }

  /// Logs one quick item (typed-in values) as a meal of its own.
  Future<void> addFood({
    required String name,
    required int calories,
    required int protein,
    int carbs = 0,
    int fat = 0,
    int fiber = 0,
    MealType mealType = MealType.snack,
  }) async {
    final now = _clock.nowUtcIso();
    await _repo.addFood(
      FoodEntry(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        name: name,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        fiber: fiber,
        mealType: mealType,
        date: _today,
      ),
    );
    await _afterChange(_today);
  }

  /// Logs [items] as one meal on [date] (today by default) and returns its
  /// meal id. The meal earns one food log however many items it has.
  ///
  /// Each item stores its name, amount (unit id, quantity, grams), food id
  /// and rounded values; a quick item stores its typed values with grams 0
  /// and no unit. Throws [ArgumentError] for an empty plate or values outside
  /// the cloud rules' bounds (see [HealthRepository]).
  Future<String> logPlate(
    List<PlateItem> items, {
    required MealType mealType,
    LocalDate? date,
  }) async {
    if (items.isEmpty) throw ArgumentError('Nothing to log');
    final day = date ?? _today;
    final now = _clock.nowUtcIso();
    final owner = _ownerUid();
    String? mealId;
    final entries = <FoodEntry>[];
    for (final item in items) {
      final uid = _uuid.next();
      mealId ??= uid;
      final v = foodValues(item);
      entries.add(
        FoodEntry(
          uid: uid,
          ownerUid: owner,
          createdAt: now,
          updatedAt: now,
          name: v.name,
          calories: v.calories,
          protein: v.protein,
          carbs: v.carbs,
          fat: v.fat,
          fiber: v.fiber,
          mealType: mealType,
          date: day,
          grams: v.grams,
          foodId: v.foodId,
          unit: v.unit,
          qty: v.qty,
          mealId: mealId,
        ),
      );
    }
    await _repo.addFoods(entries);
    await _afterChange(day);
    return mealId!;
  }

  /// Logs [meal] again: its items from [lookup]'s current foods where found
  /// (see [platesFor]), as [mealType] (default: the meal's own, else the
  /// one for the time of day). Returns the new meal id.
  Future<String> logSavedMeal(
    SavedMeal meal,
    FoodDef? Function(String id) lookup, {
    MealType? mealType,
    LocalDate? date,
  }) => logPlate(
    platesFor(meal, lookup),
    mealType: mealType ?? meal.mealType ?? MealType.forTime(_clock.now()),
    date: date,
  );

  /// Changes a logged item: its food, amount and values ([item]) and/or its
  /// [mealType]. It stays in its meal and on its day.
  Future<void> updateEntry(
    FoodEntry entry, {
    PlateItem? item,
    MealType? mealType,
  }) async {
    if (item == null && mealType == null) return;
    final now = _clock.nowUtcIso();
    final updated = entry.edited(
      item: item,
      mealType: mealType,
      updatedAt: now,
    );
    if (!await _repo.updateFood(updated, now)) return;
    await _afterChange(entry.date);
  }

  /// Moves every item of meal [mealId] to [mealType].
  Future<void> setMealType(String mealId, MealType mealType) async {
    final entries = await _repo.mealEntries(mealId);
    if (entries.isEmpty) return;
    final now = _clock.nowUtcIso();
    for (final entry in entries) {
      if (entry.mealType == mealType) continue;
      await _repo.updateFood(
        entry.edited(mealType: mealType, updatedAt: now),
        now,
      );
    }
    await _afterChange(entries.first.date);
  }

  /// The live items of meal [mealId], in logging order.
  Future<List<FoodEntry>> mealEntries(String mealId) =>
      _repo.mealEntries(mealId);

  /// Deletes a whole meal; its food log (and XP) goes with it. Returns the
  /// deleted items, for [restoreMeal].
  Future<List<FoodEntry>> deleteMeal(String mealId) async {
    final entries = await _repo.deleteMeal(mealId, _clock.nowUtcIso());
    if (entries.isEmpty) return entries;
    await _afterChange(entries.first.date);
    return entries;
  }

  /// Undoes [deleteMeal]: the items come back and the meal earns again.
  Future<void> restoreMeal(List<FoodEntry> entries) async {
    final now = _clock.nowUtcIso();
    final dates = <LocalDate>{};
    for (final entry in entries) {
      dates.addAll(await _repo.restoreFood(entry.uid, now));
    }
    await _afterRestore(dates);
  }

  /// The meals logged on [date], in logging order (for today, [todayMeals]
  /// has the same, reactively).
  Future<List<MealGroup>> mealsFor(LocalDate date) async =>
      groupMeals(await _repo.foodForDate(date));

  /// Deletes one item. Deleting some items of a meal keeps its food log;
  /// deleting the last one revokes it.
  Future<void> deleteFood(FoodEntry entry) async {
    await _repo.deleteFood(entry.uid, _clock.nowUtcIso());
    await _afterChange(entry.date);
  }

  /// Undoes [deleteFood]: the entry comes back and earns its XP again.
  Future<void> restoreFood(FoodEntry entry) async {
    final dates = await _repo.restoreFood(entry.uid, _clock.nowUtcIso());
    await _afterRestore(dates);
  }

  /// Distinct foods (by name) logged in the last [recentFoodDays] days, most
  /// recent first: quick picks for re-logging. Each entry carries its food
  /// id, unit and quantity, or its values for a quick entry; turn one into a
  /// plate item with [plateFor].
  Future<List<FoodEntry>> recentFoods({int limit = 8}) =>
      _repo.recentFoods(_today.addDays(1 - recentFoodDays), limit: limit);

  /// A logged [entry] as a plate item (to log it again or edit it): from its
  /// food, found with [lookup], in the same unit and quantity; otherwise a
  /// quick item with its stored values.
  PlateItem plateFor(FoodEntry entry, FoodDef? Function(String id) lookup) {
    final foodId = entry.foodId;
    return SavedMealItem(
      foodId: foodId,
      name: entry.name,
      unit: entry.unitKind,
      qty: entry.qty ?? 0,
      grams: (entry.grams ?? 0).toDouble(),
      nutrients: entry.nutrients,
    ).toPlate(foodId == null ? null : lookup(foodId));
  }

  Future<void> setTargets({
    required int calories,
    required int protein,
    int? fiber,
  }) async {
    calorieTarget.value = calories;
    proteinTarget.value = protein;
    await _kv.writeInt(StorageKeys.dailyCalorieTarget, calories);
    await _kv.writeInt(StorageKeys.dailyProteinTarget, protein);
    if (fiber != null) await setFiberTarget(fiber);
  }

  /// Sets the daily fibre goal (grams; synced).
  Future<void> setFiberTarget(int grams) async {
    fiberTarget.value = grams;
    await _kv.writeInt(StorageKeys.dailyFiberTarget, grams);
  }

  // --- Custom foods ---

  /// The custom food with [id] (`custom:<uid>`), if it exists.
  FoodDef? customFood(String id) {
    for (final food in customFoods.value) {
      if (food.id == id) return food;
    }
    return null;
  }

  /// Creates a custom food, or updates the one with [id] (its `custom:<uid>`
  /// food id, or the bare uid). [per100] are the values for 100 g; [units]
  /// are measures besides grams (e.g. 1 piece = 40 g). Returns the food.
  ///
  /// Throws [ArgumentError] outside the cloud rules' bounds (see
  /// [UserFoodsRepository]).
  Future<FoodDef> saveCustomFood({
    String? id,
    required String name,
    required Nutrients per100,
    List<FoodUnit> units = const [],
    FoodUnitKind defaultUnit = FoodUnitKind.gram,
    double defaultQty = 100,
  }) async {
    final now = _clock.nowUtcIso();
    final uid = id == null ? null : (CustomFood.uidOf(id) ?? id);
    final existing = uid == null ? null : await _userFoods.customFood(uid);
    // One measure per kind; grams are always offered.
    final byKind = <FoodUnitKind, FoodUnit>{
      for (final unit in units)
        if (unit.kind != FoodUnitKind.gram) unit.kind: unit,
    };
    // The default must be a measure the food offers; else 100 g.
    final offered =
        defaultUnit == FoodUnitKind.gram || byKind.containsKey(defaultUnit);
    final saved = await _userFoods.saveCustomFood(
      CustomFood(
        uid: existing?.uid ?? uid ?? _uuid.next(),
        ownerUid: existing?.ownerUid ?? _ownerUid(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        name: name.trim(),
        per100: per100,
        units: byKind.values.toList(),
        defaultUnit: offered ? defaultUnit : FoodUnitKind.gram,
        defaultQty: offered ? defaultQty : 100,
      ),
    );
    await _afterLibraryChange();
    return saved.toFoodDef();
  }

  /// Deletes a custom food (by `custom:<uid>` or uid). Logged entries and
  /// saved meals that used it keep their stored values.
  Future<void> deleteCustomFood(String id) async {
    await _userFoods.deleteCustomFood(
      CustomFood.uidOf(id) ?? id,
      _clock.nowUtcIso(),
    );
    await _afterLibraryChange();
  }

  /// Undoes [deleteCustomFood].
  Future<void> restoreCustomFood(String id) async {
    final restored = await _userFoods.restoreCustomFood(
      CustomFood.uidOf(id) ?? id,
      _clock.nowUtcIso(),
    );
    if (restored) await _afterLibraryChange();
  }

  // --- Saved meals ---

  /// Saves [items] as a named meal to log again later, or updates the saved
  /// meal [uid]. Each item keeps a snapshot of its values.
  Future<SavedMeal> saveMeal(
    String name,
    List<PlateItem> items, {
    MealType? mealType,
    String? uid,
  }) async {
    final now = _clock.nowUtcIso();
    final existing = uid == null ? null : await _userFoods.savedMeal(uid);
    final saved = await _userFoods.saveMeal(
      SavedMeal(
        uid: existing?.uid ?? uid ?? _uuid.next(),
        ownerUid: existing?.ownerUid ?? _ownerUid(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        name: name.trim(),
        mealType: mealType,
        items: [for (final item in items) SavedMealItem.fromPlate(item)],
      ),
    );
    await _afterLibraryChange();
    return saved;
  }

  Future<void> deleteSavedMeal(String uid) async {
    await _userFoods.deleteSavedMeal(uid, _clock.nowUtcIso());
    await _afterLibraryChange();
  }

  /// Undoes [deleteSavedMeal].
  Future<void> restoreSavedMeal(String uid) async {
    if (await _userFoods.restoreSavedMeal(uid, _clock.nowUtcIso())) {
      await _afterLibraryChange();
    }
  }

  /// [meal]'s items as plate items: rebuilt from the current food ([lookup]
  /// by id; library and custom foods) in the saved unit and quantity, or as
  /// quick items with the saved values when the food is gone.
  List<PlateItem> platesFor(
    SavedMeal meal,
    FoodDef? Function(String id) lookup,
  ) => [
    for (final item in meal.items)
      item.toPlate(item.foodId == null ? null : lookup(item.foodId!)),
  ];

  /// Logs a session at the current activity level. Sessions shorter than
  /// [ActivityRules.minQualifyingMinutes] are kept but earn nothing.
  Future<void> logActivity({
    required ActivityType type,
    String title = '',
    required int durationMinutes,
    Intensity intensity = Intensity.moderate,
    String notes = '',
  }) async {
    final now = _clock.nowUtcIso();
    await _repo.addActivity(
      ActivityLog(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        type: type,
        title: title,
        durationMinutes: durationMinutes,
        intensity: intensity,
        levelAtLog: activityLevel.value,
        notes: notes,
        date: _today,
      ),
    );
    await _afterChange(_today);
  }

  Future<void> deleteActivity(ActivityLog log) async {
    await _repo.deleteActivity(log.uid, _clock.nowUtcIso());
    await _afterChange(log.date);
  }

  /// Undoes [deleteActivity]: the session counts and earns XP again.
  Future<void> restoreActivity(ActivityLog log) async {
    final dates = await _repo.restoreActivity(log.uid, _clock.nowUtcIso());
    await _afterRestore(dates);
  }

  /// Advances the activity level once enough qualifying days are logged.
  Future<void> levelUpActivity() async {
    if (_levelingUp || !canLevelUpActivity) return;
    _levelingUp = true;
    try {
      final next = activityLevel.value + 1;
      await _levels.record(
        domain: LevelDomain.activity,
        level: next,
        date: _today,
        nowIso: _clock.nowUtcIso(),
      );
      await load();
      await _xp.reconcileDay(_today);
      unawaited(_sync.pushAll());
    } finally {
      _levelingUp = false;
    }
  }

  Future<void> _afterChange(LocalDate date) async {
    await _refreshDay();
    await _xp.reconcileDay(date);
    unawaited(_sync.pushAll());
  }

  Future<void> _afterLibraryChange() async {
    await _refreshLibrary();
    unawaited(_sync.pushAll());
  }

  Future<void> _afterRestore(Set<LocalDate> dates) async {
    if (dates.isEmpty) return;
    await _refreshDay();
    await _xp.reconcileDays(dates);
    unawaited(_sync.pushAll());
  }
}
