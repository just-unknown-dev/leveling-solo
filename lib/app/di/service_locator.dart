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
import '../../core/leveling/xp_engine.dart';
import '../../core/services/app_lifecycle_watcher.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/locale_currency_service.dart';
import '../../core/services/notification_service.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/custom/data/custom_repository.dart';
import '../../features/custom/state/custom_controller.dart';
import '../../features/finances/data/finance_config_service.dart';
import '../../features/finances/data/finance_currency_service.dart';
import '../../features/finances/data/finance_repository.dart';
import '../../features/finances/state/finances_controller.dart';
import '../../features/habits/data/habit_repository.dart';
import '../../features/habits/state/habits_controller.dart';
import '../../features/health/data/health_repository.dart';
import '../../features/health/state/health_controller.dart';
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

  // --- Static JSON config ---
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

  final financeRepo = FinanceRepository(appDb);
  await financeRepo.ensureSchema();
  JustDi.registerSingleton<FinanceRepository>(financeRepo);

  final customRepo = CustomRepository(appDb);
  await customRepo.ensureSchema();
  JustDi.registerSingleton<CustomRepository>(customRepo);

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
  late final FinancesController financesController;
  late final CustomController customController;

  Future<void> reloadAll() async {
    await habitsController.load();
    await healthController.load();
    await financesController.load();
    await customController.load();
  }

  final sync = SyncService(
    repositories: [
      habitRepo,
      healthRepo,
      financeRepo,
      customRepo,
      levels,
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

  // --- Day rollover and app lifecycle ---
  // Refresh "today" views at midnight, sync on resume, and save to disk
  // before the OS may kill a backgrounded app.
  final lifecycle = AppLifecycleWatcher(
    clock: clock,
    onDayChanged: (_) => reloadAll(),
    onResumed: sync.pushAll,
    onPaused: appDb.flush,
  )..start();
  JustDi.registerSingleton<AppLifecycleWatcher>(lifecycle);
}
