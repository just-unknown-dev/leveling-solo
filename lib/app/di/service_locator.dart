import 'package:just_di/just_di.dart';

import '../../core/data/database/app_database.dart';
import '../../core/data/config/config_registry.dart';
import '../../core/data/storage/kv_service.dart';
import '../../core/data/sync/sync_service.dart';
import '../../core/leveling/xp_engine.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/currency_geolocation_service.dart';
import '../../core/services/notification_service.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/custom/data/custom_repository.dart';
import '../../features/custom/state/custom_controller.dart';
import '../../features/habits/data/habit_repository.dart';
import '../../features/habits/state/habits_controller.dart';
import '../../features/health/data/health_repository.dart';
import '../../features/health/state/health_controller.dart';
import '../../features/finances/data/finance_repository.dart';
import '../../features/finances/data/finance_config_service.dart';
import '../../features/finances/data/finance_currency_service.dart';
import '../../features/finances/data/finance_rules_service.dart';
import '../../features/finances/state/finances_controller.dart';

/// Wires up all singletons via just_di. Call once during bootstrap, after
/// Firebase has been initialized.
Future<void> setupServiceLocator() async {
  // --- Storage & database ---
  final kv = await KvService.create();
  JustDi.registerSingleton<KvService>(kv);

  final appDb = await AppDatabase.open();
  JustDi.registerSingleton<AppDatabase>(appDb);

  // --- Static JSON config registry ---
  final configRegistry = ConfigRegistry();
  JustDi.registerSingleton<ConfigRegistry>(configRegistry);

  final financeConfig = FinanceConfigService(configRegistry);
  await financeConfig.load();
  JustDi.registerSingleton<FinanceConfigService>(financeConfig);

  // --- Leveling ---
  final xpEngine = XpEngine(kv);
  await xpEngine.load();
  JustDi.registerSingleton<XpEngine>(xpEngine);

  // --- Services ---
  final notifications = NotificationService();
  await notifications.init();
  JustDi.registerSingleton<NotificationService>(notifications);

  final connectivity = ConnectivityService();
  await connectivity.init();
  JustDi.registerSingleton<ConnectivityService>(connectivity);

  final currencyGeolocation = CurrencyGeolocationService();
  JustDi.registerSingleton<CurrencyGeolocationService>(currencyGeolocation);

  // --- Auth ---
  final auth = AuthController(kv);
  await auth.init();
  JustDi.registerSingleton<AuthController>(auth);

  // --- Repositories ---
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

  final financeCurrency = FinanceCurrencyService();
  await financeCurrency.load();
  JustDi.registerSingleton<FinanceCurrencyService>(financeCurrency);

  // --- Finance rules ---
  final financeRules = FinanceRulesService();
  JustDi.registerSingleton<FinanceRulesService>(financeRules);

  // --- Sync (mirrors every syncable repository to Firestore) ---
  final sync = SyncService(
    repositories: [habitRepo, healthRepo, financeRepo, customRepo],
    auth: auth,
    connectivity: connectivity,
  )..start();
  JustDi.registerSingleton<SyncService>(sync);

  // --- Feature controllers ---
  final habitsController = HabitsController(
    repository: habitRepo,
    xpEngine: xpEngine,
    notifications: notifications,
    sync: sync,
  );
  await habitsController.load();
  JustDi.registerSingleton<HabitsController>(habitsController);

  final healthController = HealthController(
    repository: healthRepo,
    xpEngine: xpEngine,
    kv: kv,
    sync: sync,
  );
  await healthController.load();
  JustDi.registerSingleton<HealthController>(healthController);

  final financesController = FinancesController(
    repository: financeRepo,
    config: financeConfig,
    xpEngine: xpEngine,
    kv: kv,
    sync: sync,
    currencyGeolocation: currencyGeolocation,
    currencyService: financeCurrency,
    rulesService: financeRules,
  );
  await financesController.load();
  JustDi.registerSingleton<FinancesController>(financesController);

  final customController = CustomController(
    repository: customRepo,
    xpEngine: xpEngine,
    sync: sync,
  );
  await customController.load();
  JustDi.registerSingleton<CustomController>(customController);
}
