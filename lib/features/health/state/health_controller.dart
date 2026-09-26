import 'dart:async';

import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/progress/level_event_repository.dart';
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../data/activity_log.dart';
import '../data/food_entry.dart';
import '../data/health_repository.dart';
import '../domain/health_framework.dart';

/// Reactive controller for Health: nutrition logging against daily targets and
/// the 4-level activity path.
///
/// The activity level comes from level events and progress from logged
/// sessions ([ActivityRules]); XP always goes through the ledger, so deleting
/// an entry revokes what it earned.
class HealthController {
  HealthController({
    required HealthRepository repository,
    required LevelEventRepository levels,
    required XpEngine xpEngine,
    required KvService kv,
    required SyncService sync,
    required Clock clock,
    required UuidV7 uuid,
    required String Function() ownerUid,
  }) : _repo = repository,
       _levels = levels,
       _xp = xpEngine,
       _kv = kv,
       _sync = sync,
       _clock = clock,
       _uuid = uuid,
       _ownerUid = ownerUid;

  final HealthRepository _repo;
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

  /// Level 1 counts every day since tracking began.
  static final LocalDate _beginning = LocalDate(1970, 1, 1);

  final Signal<List<FoodEntry>> todayFood = Signal<List<FoodEntry>>([]);
  final Signal<List<ActivityLog>> todayActivities = Signal<List<ActivityLog>>(
    [],
  );
  final Signal<List<ActivityLog>> recentActivities = Signal<List<ActivityLog>>(
    [],
  );
  final Signal<int> calorieTarget = Signal<int>(_defaultCalorieTarget);
  final Signal<int> proteinTarget = Signal<int>(_defaultProteinTarget);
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

  double get calorieFraction => calorieTarget.value <= 0
      ? 0
      : (caloriesToday / calorieTarget.value).clamp(0, 1).toDouble();

  double get proteinFraction => proteinTarget.value <= 0
      ? 0
      : (proteinToday / proteinTarget.value).clamp(0, 1).toDouble();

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

      final events = await _levels.forSubject(LevelDomain.activity);
      final latest = events.isEmpty ? null : events.last;
      activityLevel.value = latest?.level ?? 1;
      _levelStartedOn = latest?.date ?? _beginning;

      await _refreshDay();
    } finally {
      loading.value = false;
    }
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

  Future<void> addFood({
    required String name,
    required int calories,
    required int protein,
    int carbs = 0,
    int fat = 0,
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
        mealType: mealType,
        date: _today,
      ),
    );
    await _afterChange(_today);
  }

  Future<void> deleteFood(FoodEntry entry) async {
    await _repo.deleteFood(entry.uid, _clock.nowUtcIso());
    await _afterChange(entry.date);
  }

  /// Undoes [deleteFood]: the entry comes back and earns its XP again.
  Future<void> restoreFood(FoodEntry entry) async {
    final dates = await _repo.restoreFood(entry.uid, _clock.nowUtcIso());
    await _afterRestore(dates);
  }

  /// Distinct foods logged in the last [recentFoodDays] days, most recent
  /// first: quick picks for the food editor.
  Future<List<FoodEntry>> recentFoods({int limit = 8}) =>
      _repo.recentFoods(_today.addDays(1 - recentFoodDays), limit: limit);

  Future<void> setTargets({required int calories, required int protein}) async {
    calorieTarget.value = calories;
    proteinTarget.value = protein;
    await _kv.writeInt(StorageKeys.dailyCalorieTarget, calories);
    await _kv.writeInt(StorageKeys.dailyProteinTarget, protein);
  }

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

  Future<void> _afterRestore(Set<LocalDate> dates) async {
    if (dates.isEmpty) return;
    await _refreshDay();
    await _xp.reconcileDays(dates);
    unawaited(_sync.pushAll());
  }
}
