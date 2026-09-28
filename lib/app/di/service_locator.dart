import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../core/account/account_service.dart';
import '../../core/account/local_data_scope.dart';
import '../../core/data/config/config_registry.dart';
import '../../core/data/database/app_database.dart';
import '../../core/data/database/database_key_store.dart';
import '../../core/data/progress/level_event_repository.dart';
import '../../core/data/storage/kv_service.dart';
import '../../core/data/storage/storage_keys.dart';
import '../../core/data/sync/firestore_sync_remote.dart';
import '../../core/data/sync/sync_service.dart';
import '../../core/env/app_env.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../core/game/game_host.dart';
import '../../core/game/haptics_service.dart';
import '../../core/game/sfx_service.dart';
import '../../core/leveling/xp_engine.dart';
import '../../core/services/app_lifecycle_watcher.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/locale_currency_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/settings/app_settings.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/celebrate/state/celebration_coordinator.dart';
import '../../features/custom/data/custom_repository.dart';
import '../../features/custom/state/custom_controller.dart';
import '../../features/finances/data/finance_config_service.dart';
import '../../features/finances/data/finance_currency_service.dart';
import '../../features/finances/data/finance_repository.dart';
import '../../features/finances/state/finances_controller.dart';
import '../../features/habits/data/habit_repository.dart';
import '../../features/habits/state/habits_controller.dart';
import '../../features/health/data/health_repository.dart';
import '../../features/health/data/meal_plan_repository.dart';
import '../../features/health/data/user_foods_repository.dart';
import '../../features/health/state/food_catalog_store.dart';
import '../../features/health/state/health_controller.dart';
import '../../features/health/state/meal_plan_controller.dart';
import '../../features/health/state/meal_reminder_scheduler.dart';
import '../../features/onboarding/onboarding_gate.dart';
import '../../features/pip/art/pip_image_cache.dart';
import '../../features/rewards/data/rewards_repository.dart';
import '../../features/rewards/state/achievements_controller.dart';
import '../../features/rewards/state/boss_controller.dart';
import '../../features/rewards/state/rewards_controller.dart';
import '../../features/today/state/daily_quests_controller.dart';
import '../../l10n/l10n.dart';

/// Wires up all singletons via just_di. Call once during bootstrap, after
/// Firebase has been initialized.
Future<void> setupServiceLocator() async {
  // --- Time & ids ---
  const Clock clock = SystemClock();
  final uuid = UuidV7(clock: clock);
  JustDi.registerSingleton<Clock>(clock);
  JustDi.registerSingleton<UuidV7>(uuid);

  // --- Storage & database ---
  final kv = await KvService.create();
  JustDi.registerSingleton<KvService>(kv);

  final appDb = await AppDatabase.open(
    encryptionKey: await DatabaseKeyStore().obtainKey(),
  );
  JustDi.registerSingleton<AppDatabase>(appDb);
  if (appDb.upgradedFromV1) {
    for (final key in StorageKeys.resetOnV2Upgrade) {
      await kv.delete(key);
    }
  }

  // --- Preferences, sound, haptics and the game engine host ---
  final settings = AppSettings(kv);
  await settings.load();
  JustDi.registerSingleton<AppSettings>(settings);
  final sfx = SfxService(settings: settings);
  final haptics = HapticsService(settings: settings);
  final pipImages = PipImageCache();
  JustDi.registerSingleton<SfxService>(sfx);
  JustDi.registerSingleton<HapticsService>(haptics);
  JustDi.registerSingleton<PipImageCache>(pipImages);
  // The engine starts after the first frame (LevelingSoloApp), or on first
  // need; screens show Flutter fallbacks until it is ready.
  final gameHost = GameHost(pipImages: pipImages, sfx: sfx, haptics: haptics);
  JustDi.registerSingleton<GameHost>(gameHost);

  // --- Static JSON config ---
  // The food library is read on first need (Add food, editing a meal).
  final foodCatalog = FoodCatalogStore();
  JustDi.registerSingleton<FoodCatalogStore>(foodCatalog);

  final configRegistry = ConfigRegistry();
  JustDi.registerSingleton<ConfigRegistry>(configRegistry);

  final financeConfig = FinanceConfigService(configRegistry);
  await financeConfig.load(languageCode: L10n.deviceLanguage());
  JustDi.registerSingleton<FinanceConfigService>(financeConfig);

  final financeCurrency = FinanceCurrencyService(configRegistry);
  await financeCurrency.load();
  JustDi.registerSingleton<FinanceCurrencyService>(financeCurrency);

  // --- Services ---
  final notifications = NotificationService();
  await notifications.init();
  JustDi.registerSingleton<NotificationService>(notifications);

  final connectivity = ConnectivityService();
  await connectivity.init();
  JustDi.registerSingleton<ConnectivityService>(connectivity);

  final localeCurrency = LocaleCurrencyService();
  JustDi.registerSingleton<LocaleCurrencyService>(localeCurrency);

  // --- Auth ---
  final auth = AuthController(kv);
  await auth.init();
  JustDi.registerSingleton<AuthController>(auth);
  String ownerUid() => auth.uid;

  // --- Repositories ---
  final levels = LevelEventRepository(appDb, ownerUid: ownerUid);
  await levels.ensureSchema();
  JustDi.registerSingleton<LevelEventRepository>(levels);

  final habitRepo = HabitRepository(appDb);
  await habitRepo.ensureSchema();
  JustDi.registerSingleton<HabitRepository>(habitRepo);

  final healthRepo = HealthRepository(appDb);
  await healthRepo.ensureSchema();
  JustDi.registerSingleton<HealthRepository>(healthRepo);

  // Custom foods and saved meals (the user's own food library; never XP).
  final userFoodsRepo = UserFoodsRepository(appDb);
  await userFoodsRepo.ensureSchema();
  JustDi.registerSingleton<UserFoodsRepository>(userFoodsRepo);

  // The meal plan, week templates and grocery list (never XP).
  final mealPlanRepo = MealPlanRepository(appDb);
  await mealPlanRepo.ensureSchema();
  JustDi.registerSingleton<MealPlanRepository>(mealPlanRepo);

  final financeRepo = FinanceRepository(appDb);
  await financeRepo.ensureSchema();
  JustDi.registerSingleton<FinanceRepository>(financeRepo);

  final customRepo = CustomRepository(appDb);
  await customRepo.ensureSchema();
  JustDi.registerSingleton<CustomRepository>(customRepo);

  // Game sessions, unlocks and purchases (cosmetic rewards; never XP).
  final rewardsRepo = RewardsRepository(appDb);
  await rewardsRepo.ensureSchema();
  JustDi.registerSingleton<RewardsRepository>(rewardsRepo);

  // --- Leveling (XP ledger, derived from every repository's records) ---
  final xpEngine = XpEngine(database: appDb, clock: clock, ownerUid: ownerUid)
    ..registerProviders([
      habitRepo,
      healthRepo,
      financeRepo,
      customRepo,
      levels,
    ])
    ..setAuthority(
      XpAuthority.parse(await kv.readString(StorageKeys.xpAuthority)),
    );
  await xpEngine.ensureSchema();
  await xpEngine.load();
  JustDi.registerSingleton<XpEngine>(xpEngine);

  // --- Sync (two-way with Firestore) ---
  final scope = LocalDataScope(appDb, kv);
  late final HabitsController habitsController;
  late final HealthController healthController;
  late final MealPlanController mealPlanController;
  late final MealReminderScheduler mealReminders;
  late final FinancesController financesController;
  late final CustomController customController;
  late final DailyQuestsController dailyQuests;
  late final RewardsController rewardsController;
  late final BossController bossController;
  late final AchievementsController achievementsController;

  Future<void> reloadAll() async {
    await settings.load();
    await habitsController.load();
    await healthController.load();
    await mealPlanController.load();
    await financesController.load();
    await customController.load();
    await dailyQuests.load();
    await rewardsController.load();
    await bossController.load();
    await achievementsController.load();
    // Last: re-reads this device's reminder settings (cleared on sign-out)
    // and rebuilds the reminders from the reloaded plan and food log.
    await mealReminders.load();
  }

  final sync = SyncService(
    repositories: [
      habitRepo,
      healthRepo,
      userFoodsRepo,
      mealPlanRepo,
      financeRepo,
      customRepo,
      levels,
      rewardsRepo,
      xpEngine,
    ],
    remote: FirebaseBootstrap.isReady ? FirestoreSyncRemote() : null,
    cloudUid: auth.cloudUid,
    online: connectivity.isOnline,
    kv: kv,
    database: appDb,
    env: AppEnv.appEnv,
    onBeforeConnect: scope.adoptForeignRows,
    onRemoteChanges: (changes) async {
      await xpEngine.reconcileDays(changes.xpDates);
      await reloadAll();
      if (changes.collections.contains('habits')) {
        await habitsController.rescheduleReminders();
      }
    },
  );
  JustDi.registerSingleton<SyncService>(sync);

  // --- Day rollover and app lifecycle ---
  // Refresh "today" views at midnight, sync on resume, and save to disk
  // before the OS may kill a backgrounded app. Built before the controllers
  // that follow its `today`; started once everything exists.
  final lifecycle = AppLifecycleWatcher(
    clock: clock,
    // reloadAll ends with rebuilding the meal reminders for the new day.
    onDayChanged: (_) => reloadAll(),
    onResumed: () async {
      // Meals logged or times passed while away.
      await mealReminders.reschedule();
      await sync.pushAll();
    },
    onPaused: appDb.flush,
  );
  JustDi.registerSingleton<AppLifecycleWatcher>(lifecycle);

  // --- Feature controllers ---
  habitsController = HabitsController(
    repository: habitRepo,
    levels: levels,
    xpEngine: xpEngine,
    notifications: notifications,
    sync: sync,
    clock: clock,
    uuid: uuid,
    ownerUid: ownerUid,
  );
  await habitsController.load();
  await habitsController.rescheduleReminders();
  JustDi.registerSingleton<HabitsController>(habitsController);

  healthController = HealthController(
    repository: healthRepo,
    userFoods: userFoodsRepo,
    levels: levels,
    xpEngine: xpEngine,
    kv: kv,
    sync: sync,
    clock: clock,
    uuid: uuid,
    ownerUid: ownerUid,
  );
  await healthController.load();
  JustDi.registerSingleton<HealthController>(healthController);

  // The meal plan: planned meals show on Health and Today; logging one
  // earns what any meal earns (never extra XP).
  mealPlanController = MealPlanController(
    repository: mealPlanRepo,
    health: healthController,
    foods: foodCatalog,
    kv: kv,
    clock: clock,
    uuid: uuid,
    ownerUid: ownerUid,
    sync: sync,
    today: lifecycle.today,
  );
  await mealPlanController.load();
  JustDi.registerSingleton<MealPlanController>(mealPlanController);

  financesController = FinancesController(
    repository: financeRepo,
    config: financeConfig,
    levels: levels,
    xpEngine: xpEngine,
    kv: kv,
    sync: sync,
    localeCurrency: localeCurrency,
    currencyService: financeCurrency,
    clock: clock,
    uuid: uuid,
    ownerUid: ownerUid,
  );
  await financesController.load();
  JustDi.registerSingleton<FinancesController>(financesController);

  customController = CustomController(
    repository: customRepo,
    levels: levels,
    xpEngine: xpEngine,
    sync: sync,
    clock: clock,
    uuid: uuid,
    ownerUid: ownerUid,
  );
  await customController.load();
  JustDi.registerSingleton<CustomController>(customController);

  // Today's checklist; each finished item earns a rewarded play.
  dailyQuests = DailyQuestsController(
    habits: habitsController,
    health: healthController,
    finances: financesController,
    custom: customController,
    kv: kv,
    clock: clock,
    today: lifecycle.today,
    mealPlan: mealPlanController,
  );
  await dailyQuests.load();
  JustDi.registerSingleton<DailyQuestsController>(dailyQuests);

  // Meal-time nudges for planned meals not logged yet (this device only).
  mealReminders = MealReminderScheduler(
    plan: mealPlanController,
    health: healthController,
    notifications: notifications,
    kv: kv,
    clock: clock,
    today: lifecycle.today,
    language: L10n.language,
    dataEpoch: scope.epoch,
  );
  await mealReminders.load();
  JustDi.registerSingleton<MealReminderScheduler>(mealReminders);

  // --- Motes, the weekly boss and achievements (cosmetic; never XP) ---
  rewardsController = RewardsController(
    repository: rewardsRepo,
    xp: xpEngine,
    clock: clock,
    kv: kv,
    dailyQuestsDone: dailyQuests.completedCount,
    ownerUid: ownerUid,
    sync: sync,
  );
  await rewardsController.load();
  JustDi.registerSingleton<RewardsController>(rewardsController);

  bossController = BossController(
    xp: xpEngine,
    repository: rewardsRepo,
    rewards: rewardsController,
    clock: clock,
    kv: kv,
    ownerUid: ownerUid,
    sync: sync,
    dataEpoch: scope.epoch,
  );
  await bossController.load();
  JustDi.registerSingleton<BossController>(bossController);

  achievementsController = AchievementsController(
    repository: rewardsRepo,
    xp: xpEngine,
    rewards: rewardsController,
    habits: habitsController,
    clock: clock,
    kv: kv,
    ownerUid: ownerUid,
    sync: sync,
    dataEpoch: scope.epoch,
  );
  await achievementsController.load();
  JustDi.registerSingleton<AchievementsController>(achievementsController);

  // Level-up and rank-up moments, once per level per account and device.
  JustDi.registerSingleton<CelebrationCoordinator>(
    CelebrationCoordinator(
      xp: xpEngine,
      kv: kv,
      ownerUid: ownerUid,
      sync: sync,
      host: gameHost,
      accountChanges: auth.currentUser,
    ),
  );

  // Existing users (data from before the welcome flow) skip onboarding.
  await ensureOnboardingState(
    settings: settings,
    habits: habitsController,
    health: healthController,
    finances: financesController,
    custom: customController,
  );

  JustDi.registerSingleton<AccountService>(
    AccountService(
      auth: auth,
      sync: sync,
      scope: scope,
      xp: xpEngine,
      notifications: notifications,
      reloadAll: reloadAll,
    ),
  );

  // Start syncing once everything that reacts to remote changes exists.
  sync.start();

  // The finance copy is JSON data rather than ARB strings: reload it when
  // the app language changes.
  L10n.language.addListener(() async {
    final language = L10n.language.value;
    if (language == financeConfig.language) return;
    await financeConfig.load(languageCode: language);
    await financesController.load();
  });

  lifecycle.start();
}
