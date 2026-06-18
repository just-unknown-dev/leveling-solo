import 'package:just_signals/just_signals.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/util/date_keys.dart';
import '../data/activity_log.dart';
import '../data/food_entry.dart';
import '../data/health_repository.dart';
import '../domain/health_framework.dart';

/// Reactive controller for the Health feature: nutrition logging against daily
/// targets, and the 4-level physical-activity progression that awards XP.
class HealthController {
  HealthController({
    required HealthRepository repository,
    required XpEngine xpEngine,
    required KvService kv,
    required SyncService sync,
  }) : _repo = repository,
       _xp = xpEngine,
       _kv = kv,
       _sync = sync;

  final HealthRepository _repo;
  final XpEngine _xp;
  final KvService _kv;
  final SyncService _sync;

  static const int _defaultCalorieTarget = 2000;
  static const int _defaultProteinTarget = 120;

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
  final Signal<int> activityProgressDays = Signal<int>(0);
  final Signal<bool> loading = Signal<bool>(false);

  // --- Derived nutrition state ---

  NutritionTotals get _totals => sumNutrition(todayFood.value);
  int get caloriesToday => _totals.calories;
  int get proteinToday => _totals.protein;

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
      HealthActivityFramework.daysRequiredForLevel(activityLevel.value);

  bool get canLevelUpActivity => HealthActivityFramework.canLevelUp(
    activityLevel.value,
    activityProgressDays.value,
  );

  int get activitiesThisWeek {
    final weekAgo = DateTime.now().subtract(const Duration(days: 6));
    final cutoff = DateTime(weekAgo.year, weekAgo.month, weekAgo.day);
    return recentActivities.value.where((a) {
      final d = DateTime.tryParse(a.date);
      return d != null && !d.isBefore(cutoff);
    }).length;
  }

  Future<void> load() async {
    loading.value = true;
    calorieTarget.value =
        await _kv.readInt(StorageKeys.dailyCalorieTarget) ??
        _defaultCalorieTarget;
    proteinTarget.value =
        await _kv.readInt(StorageKeys.dailyProteinTarget) ??
        _defaultProteinTarget;
    activityLevel.value = await _kv.readInt(StorageKeys.activityLevel) ?? 1;
    activityProgressDays.value =
        await _kv.readInt(StorageKeys.activityProgressDays) ?? 0;

    final today = todayKey();
    todayFood.value = await _repo.foodForDate(today);
    todayActivities.value = await _repo.activitiesForDate(today);
    recentActivities.value = await _repo.recentActivities();
    loading.value = false;
  }

  Future<void> addFood(FoodEntry entry) async {
    await _repo.addFood(entry);
    todayFood.value = await _repo.foodForDate(todayKey());
    await _xp.award(5, category: LifeCategory.health);
    _unawaitedSync();
  }

  Future<void> deleteFood(FoodEntry entry) async {
    if (entry.id == null) return;
    await _repo.deleteFood(entry.id!);
    todayFood.value = await _repo.foodForDate(todayKey());
  }

  Future<void> setTargets({required int calories, required int protein}) async {
    calorieTarget.value = calories;
    proteinTarget.value = protein;
    await _kv.writeInt(StorageKeys.dailyCalorieTarget, calories);
    await _kv.writeInt(StorageKeys.dailyProteinTarget, protein);
  }

  /// Logs an activity session. The first qualifying session on a new calendar
  /// day advances the activity level progress and earns more XP.
  Future<void> logActivity(ActivityLog log) async {
    final stamped = log.copyWith(levelAtLog: activityLevel.value);
    await _repo.logActivity(stamped);

    final today = todayKey();
    final lastActive = await _kv.readString(StorageKeys.lastActiveDate);
    final isNewQualifyingDay = stamped.isQualifying && lastActive != today;
    if (isNewQualifyingDay) {
      activityProgressDays.value = activityProgressDays.value + 1;
      await _kv.writeInt(
        StorageKeys.activityProgressDays,
        activityProgressDays.value,
      );
      await _kv.writeString(StorageKeys.lastActiveDate, today);
    }

    await _xp.award(10 * activityLevel.value, category: LifeCategory.health);

    todayActivities.value = await _repo.activitiesForDate(today);
    recentActivities.value = await _repo.recentActivities();
    _unawaitedSync();
  }

  Future<void> deleteActivity(ActivityLog log) async {
    if (log.id == null) return;
    await _repo.deleteActivity(log.id!);
    final today = todayKey();
    todayActivities.value = await _repo.activitiesForDate(today);
    recentActivities.value = await _repo.recentActivities();
  }

  /// Advances the activity level once enough qualifying days are accumulated.
  Future<void> levelUpActivity() async {
    if (!canLevelUpActivity) return;
    final next = activityLevel.value + 1;
    activityLevel.value = next;
    activityProgressDays.value = 0;
    await _kv.writeInt(StorageKeys.activityLevel, next);
    await _kv.writeInt(StorageKeys.activityProgressDays, 0);
    await _xp.award(50 * next, category: LifeCategory.health);
  }

  void _unawaitedSync() {
    // Fire-and-forget; sync is best-effort and offline-safe.
    _sync.pushAll();
  }
}
