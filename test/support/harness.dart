import 'dart:math';

import 'package:flutter/services.dart';
import 'package:just_database/just_database.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/account/local_data_scope.dart';
import 'package:leveling_solo/core/data/database/app_database.dart';
import 'package:leveling_solo/core/data/progress/level_event_repository.dart';
import 'package:leveling_solo/core/data/storage/kv_service.dart';
import 'package:leveling_solo/core/data/sync/sync_remote.dart';
import 'package:leveling_solo/core/data/sync/sync_service.dart';
import 'package:leveling_solo/core/leveling/xp_engine.dart';
import 'package:leveling_solo/core/services/app_lifecycle_watcher.dart';
import 'package:leveling_solo/core/services/locale_currency_service.dart';
import 'package:leveling_solo/core/services/notification_service.dart';
import 'package:leveling_solo/features/custom/data/custom_repository.dart';
import 'package:leveling_solo/features/custom/state/custom_controller.dart';
import 'package:leveling_solo/features/finances/data/finance_config.dart';
import 'package:leveling_solo/features/finances/data/finance_config_service.dart';
import 'package:leveling_solo/features/finances/data/finance_currency_service.dart';
import 'package:leveling_solo/features/finances/data/finance_repository.dart';
import 'package:leveling_solo/features/finances/state/finances_controller.dart';
import 'package:leveling_solo/features/habits/data/habit_repository.dart';
import 'package:leveling_solo/features/habits/state/habits_controller.dart';
import 'package:leveling_solo/features/health/data/health_repository.dart';
import 'package:leveling_solo/features/health/data/meal_plan_repository.dart';
import 'package:leveling_solo/features/health/data/user_foods_repository.dart';
import 'package:leveling_solo/features/health/domain/food/food_catalog.dart';
import 'package:leveling_solo/features/health/state/food_catalog_store.dart';
import 'package:leveling_solo/features/health/state/health_controller.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/state/meal_reminder_scheduler.dart';
import 'package:leveling_solo/features/rewards/data/rewards_repository.dart';
import 'package:leveling_solo/features/rewards/state/achievements_controller.dart';
import 'package:leveling_solo/features/rewards/state/boss_controller.dart';
import 'package:leveling_solo/features/rewards/state/rewards_controller.dart';

int _dbCounter = 0;
int _seed = 1;

/// A fresh in-memory database with the current schema applied.
Future<AppDatabase> memoryDatabase() async => AppDatabase.attach(
  await JustDatabase.open('test_db_${_dbCounter++}', persist: false),
);

class FakeNotifications implements NotificationService {
  final Map<int, String> scheduled = {};

  @override
  bool get isSupported => true;

  @override
  Future<void> init() async {}

  bool enabled = true;

  @override
  Future<bool> areEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async => enabled;

  @override
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async => scheduled[id] = 'daily $hour:$minute';

  @override
  Future<void> scheduleWeeklyReminder({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
  }) async => scheduled[id] = 'weekday $weekday $hour:$minute';

  /// Title and body of each scheduled meal reminder, by id.
  final Map<int, ({String title, String body})> mealTexts = {};

  @override
  Future<bool> scheduleMealReminder({
    required int id,
    required String title,
    required String body,
    required LocalDate date,
    required int hour,
    required int minute,
  }) async {
    scheduled[id] = 'meal ${date.key} $hour:${'$minute'.padLeft(2, '0')}';
    mealTexts[id] = (title: title, body: body);
    return true;
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    mealTexts.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    mealTexts.clear();
  }
}

class FakeFinanceConfig implements FinanceConfigService {
  @override
  FinanceConfigData get config => const FinanceConfigData(
    frameworkName: 'Test framework',
    levels: [],
    categories: [],
    tags: [],
  );

  @override
  String get language => 'en';

  @override
  Future<void> load({String languageCode = 'en'}) async {}
}

/// Market rates: INR per unit.
class FakeFx implements FinanceCurrencyService {
  static const Map<String, double> _rates = {'INR': 1, 'USD': 88, 'EUR': 100};

  @override
  List<String> get codes => _rates.keys.toList();

  @override
  bool supports(String code) => _rates.containsKey(code);

  @override
  Future<void> load() async {}

  @override
  double convert(double amount, {required String from, required String to}) =>
      amount * _rates[from]! / _rates[to]!;
}

/// The app's object graph (minus Firebase and platform plugins) on an
/// in-memory database, with a controllable clock, connection and session.
/// Several harnesses sharing one [SyncRemote] act as several devices.
class Harness {
  Harness._(this.db, this.clock, this.remote);

  static Future<Harness> create({
    DateTime? now,
    SyncRemote? remote,
    String? signedInAs,
  }) async {
    final harness = Harness._(
      await memoryDatabase(),
      FixedClock(now ?? DateTime(2026, 9, 25, 9)),
      remote,
    );
    harness.cloudUid.value = signedInAs;
    await harness._init();
    return harness;
  }

  final AppDatabase db;
  final FixedClock clock;
  final SyncRemote? remote;
  final MemoryKvBackend kvValues = MemoryKvBackend();
  late final KvService kv = KvService(kvValues);
  final FakeNotifications notifications = FakeNotifications();
  late final UuidV7 uuid = UuidV7(clock: clock, random: Random(_seed++));

  /// Cloud session uid (null = signed out / guest without cloud).
  final Signal<String?> cloudUid = Signal<String?>(null);
  final Signal<bool> online = Signal<bool>(true);

  /// Daily quests done today (drives rewarded mini-game plays).
  final Signal<int> dailyQuestsDone = Signal<int>(0);

  /// The real food library (assets/data/health/foods.json), read from the
  /// test asset bundle once per test file, when first needed.
  late final FoodCatalogStore foods = FoodCatalogStore(
    load: () => _library ??= FoodCatalog.load(rootBundle),
  );
  static Future<FoodCatalog>? _library;

  late final LevelEventRepository levels;
  late final HabitRepository habitRepo;
  late final HealthRepository healthRepo;
  late final UserFoodsRepository userFoodsRepo;
  late final MealPlanRepository mealPlanRepo;
  late final CustomRepository customRepo;
  late final FinanceRepository financeRepo;
  late final RewardsRepository rewardsRepo;
  late final XpEngine xp;
  late final LocalDataScope scope;
  late final SyncService sync;

  late final HabitsController habits;
  late final HealthController health;
  late final MealPlanController mealPlan;
  late final MealReminderScheduler mealReminders;
  late final CustomController custom;
  late final FinancesController finances;
  late final RewardsController rewards;
  late final AchievementsController achievements;
  late final BossController boss;

  /// The app's day (not started: no midnight timer or lifecycle observer).
  /// After moving the clock past midnight, [AppLifecycleWatcher.checkDay]
  /// rolls it over and reloads, as the app does at midnight.
  late final AppLifecycleWatcher lifecycle = AppLifecycleWatcher(
    clock: clock,
    onDayChanged: (_) => reloadAll(),
  );

  /// Owner of new rows: the cloud uid, or a local guest id.
  String ownerUid() => cloudUid.value ?? 'local-guest';

  Future<void> reloadAll() async {
    await habits.load();
    await health.load();
    await mealPlan.load();
    await custom.load();
    await finances.load();
    await rewards.load();
    await boss.load();
    await achievements.load();
    await mealReminders.load();
  }

  Future<void> _init() async {
    levels = LevelEventRepository(db, ownerUid: ownerUid);
    habitRepo = HabitRepository(db);
    healthRepo = HealthRepository(db);
    userFoodsRepo = UserFoodsRepository(db);
    mealPlanRepo = MealPlanRepository(db);
    customRepo = CustomRepository(db);
    financeRepo = FinanceRepository(db);
    rewardsRepo = RewardsRepository(db);
    for (final ensure in [
      levels.ensureSchema,
      habitRepo.ensureSchema,
      healthRepo.ensureSchema,
      userFoodsRepo.ensureSchema,
      mealPlanRepo.ensureSchema,
      customRepo.ensureSchema,
      financeRepo.ensureSchema,
      rewardsRepo.ensureSchema,
    ]) {
      await ensure();
    }

    xp = XpEngine(database: db, clock: clock, ownerUid: ownerUid)
      ..registerProviders([
        habitRepo,
        healthRepo,
        customRepo,
        financeRepo,
        levels,
      ]);
    await xp.ensureSchema();
    await xp.load();

    scope = LocalDataScope(db, kv);
    sync = SyncService(
      repositories: [
        habitRepo,
        healthRepo,
        userFoodsRepo,
        mealPlanRepo,
        financeRepo,
        customRepo,
        levels,
        rewardsRepo,
        xp,
      ],
      remote: remote,
      cloudUid: cloudUid,
      online: online,
      kv: kv,
      database: db,
      env: 'TEST',
      onBeforeConnect: scope.adoptForeignRows,
      onRemoteChanges: (changes) async {
        await xp.reconcileDays(changes.xpDates);
        await reloadAll();
      },
    );

    habits = HabitsController(
      repository: habitRepo,
      levels: levels,
      xpEngine: xp,
      notifications: notifications,
      sync: sync,
      clock: clock,
      uuid: uuid,
      ownerUid: ownerUid,
    );
    health = HealthController(
      repository: healthRepo,
      userFoods: userFoodsRepo,
      levels: levels,
      xpEngine: xp,
      kv: kv,
      sync: sync,
      clock: clock,
      uuid: uuid,
      ownerUid: ownerUid,
    );
    mealPlan = MealPlanController(
      repository: mealPlanRepo,
      health: health,
      foods: foods,
      kv: kv,
      clock: clock,
      uuid: uuid,
      ownerUid: ownerUid,
      sync: sync,
      today: lifecycle.today,
    );
    custom = CustomController(
      repository: customRepo,
      levels: levels,
      xpEngine: xp,
      sync: sync,
      clock: clock,
      uuid: uuid,
      ownerUid: ownerUid,
    );
    finances = FinancesController(
      repository: financeRepo,
      config: FakeFinanceConfig(),
      levels: levels,
      xpEngine: xp,
      kv: kv,
      sync: sync,
      localeCurrency: LocaleCurrencyService(),
      currencyService: FakeFx(),
      clock: clock,
      uuid: uuid,
      ownerUid: ownerUid,
    );
    rewards = RewardsController(
      repository: rewardsRepo,
      xp: xp,
      clock: clock,
      kv: kv,
      dailyQuestsDone: dailyQuestsDone,
      ownerUid: ownerUid,
      sync: sync,
    );
    boss = BossController(
      xp: xp,
      repository: rewardsRepo,
      rewards: rewards,
      clock: clock,
      kv: kv,
      ownerUid: ownerUid,
      sync: sync,
      dataEpoch: scope.epoch,
    );
    achievements = AchievementsController(
      repository: rewardsRepo,
      xp: xp,
      rewards: rewards,
      habits: habits,
      clock: clock,
      kv: kv,
      ownerUid: ownerUid,
      sync: sync,
      dataEpoch: scope.epoch,
      // Evaluate as soon as the event loop is free (tests settle, not wait).
      debounce: Duration.zero,
    );
    mealReminders = MealReminderScheduler(
      plan: mealPlan,
      health: health,
      notifications: notifications,
      kv: kv,
      clock: clock,
      today: lifecycle.today,
      dataEpoch: scope.epoch,
      debounce: Duration.zero,
    );
    kvValues.values['finance.currency.code'] = 'INR';
    await reloadAll();
    sync.start();
    await settle();
  }

  /// Lets queued sync work (uploads, downloads, reloads) finish.
  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
      await sync.settle();
    }
  }

  /// Moves the clock by whole days (keeping the time of day).
  void advanceDays(int days) {
    final now = clock.value;
    clock.value = DateTime(
      now.year,
      now.month,
      now.day + days,
      now.hour,
      now.minute,
    );
  }

  void advanceMinutes(int minutes) =>
      clock.value = clock.value.add(Duration(minutes: minutes));

  int get totalXp => xp.totalXp.value;
}

/// Settles several devices until no more sync work is pending.
Future<void> settleAll(List<Harness> devices) async {
  for (var round = 0; round < 5; round++) {
    for (final device in devices) {
      await device.settle();
    }
  }
}
