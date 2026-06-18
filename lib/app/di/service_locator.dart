import 'package:just_di/just_di.dart';

import '../../core/data/database/app_database.dart';
import '../../core/data/storage/kv_service.dart';
import '../../core/data/sync/sync_service.dart';
import '../../core/leveling/xp_engine.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/notification_service.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/habits/data/habit_repository.dart';
import '../../features/habits/state/habits_controller.dart';

/// Wires up all singletons via just_di. Call once during bootstrap, after
/// Firebase has been initialized.
Future<void> setupServiceLocator() async {
  // --- Storage & database ---
  final kv = await KvService.create();
  JustDi.registerSingleton<KvService>(kv);

  final appDb = await AppDatabase.open();
  JustDi.registerSingleton<AppDatabase>(appDb);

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

  // --- Auth ---
  final auth = AuthController(kv);
  await auth.init();
  JustDi.registerSingleton<AuthController>(auth);

  // --- Habits feature ---
  final habitRepo = HabitRepository(appDb);
  await habitRepo.ensureSchema();
  JustDi.registerSingleton<HabitRepository>(habitRepo);

  final sync = SyncService(
    habitRepository: habitRepo,
    auth: auth,
    connectivity: connectivity,
  )..start();
  JustDi.registerSingleton<SyncService>(sync);

  final habitsController = HabitsController(
    repository: habitRepo,
    xpEngine: xpEngine,
    notifications: notifications,
    sync: sync,
  );
  await habitsController.load();
  JustDi.registerSingleton<HabitsController>(habitsController);
}
