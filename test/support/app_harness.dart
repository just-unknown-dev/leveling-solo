import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/app.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/core/account/account_service.dart';
import 'package:leveling_solo/core/account/local_data_scope.dart';
import 'package:leveling_solo/core/data/config/config_registry.dart';
import 'package:leveling_solo/core/data/database/app_database.dart';
import 'package:leveling_solo/core/data/progress/level_event_repository.dart';
import 'package:leveling_solo/core/data/storage/kv_service.dart';
import 'package:leveling_solo/core/data/sync/sync_service.dart';
import 'package:leveling_solo/core/game/game_host.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/core/leveling/xp_engine.dart';
import 'package:leveling_solo/core/services/app_lifecycle_watcher.dart';
import 'package:leveling_solo/core/services/locale_currency_service.dart';
import 'package:leveling_solo/core/services/notification_service.dart';
import 'package:leveling_solo/core/settings/app_settings.dart';
import 'package:leveling_solo/features/auth/auth_controller.dart';
import 'package:leveling_solo/features/celebrate/state/celebration_coordinator.dart';
import 'package:leveling_solo/features/custom/data/custom_repository.dart';
import 'package:leveling_solo/features/custom/state/custom_controller.dart';
import 'package:leveling_solo/features/finances/data/finance_config_service.dart';
import 'package:leveling_solo/features/finances/data/finance_currency_service.dart';
import 'package:leveling_solo/features/finances/data/finance_repository.dart';
import 'package:leveling_solo/features/finances/state/finances_controller.dart';
import 'package:leveling_solo/features/habits/data/habit_repository.dart';
import 'package:leveling_solo/features/habits/state/habits_controller.dart';
import 'package:leveling_solo/features/health/data/health_repository.dart';
import 'package:leveling_solo/features/health/data/meal_plan_repository.dart';
import 'package:leveling_solo/features/health/data/user_foods_repository.dart';
import 'package:leveling_solo/features/health/state/food_catalog_store.dart';
import 'package:leveling_solo/features/health/state/health_controller.dart';
import 'package:leveling_solo/features/health/state/meal_plan_controller.dart';
import 'package:leveling_solo/features/health/state/meal_reminder_scheduler.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';
import 'package:leveling_solo/features/rewards/data/rewards_repository.dart';
import 'package:leveling_solo/features/rewards/state/achievements_controller.dart';
import 'package:leveling_solo/features/rewards/state/boss_controller.dart';
import 'package:leveling_solo/features/rewards/state/rewards_controller.dart';
import 'package:leveling_solo/features/today/state/daily_quests_controller.dart';

import 'harness.dart';

/// The whole app for widget tests: a [Harness] (in-memory database, fake
/// clock, controllers) plus everything screens look up in [JustDi].
///
/// ```dart
/// late AppHarness app;
/// setUp(() async => app = await AppHarness.create());
/// tearDown(AppHarness.reset);
///
/// testWidgets('...', (tester) async {
///   await pumpApp(tester, location: Routes.habits);
/// });
/// ```
///
/// Create it in `setUp` (or inside `tester.runAsync`): building the graph
/// needs real async work, which a widget test body's fake clock would stall.
class AppHarness {
  AppHarness._(this.core, this.settings, this.auth, this.lifecycle);

  /// Registers a fresh app graph in [JustDi] (replacing any previous one).
  ///
  /// [onboardingDone] marks the welcome flow as finished so the router shows
  /// the requested page instead of /welcome.
  static Future<AppHarness> create({
    bool onboardingDone = true,
    DateTime? now,
  }) async {
    reset();
    final core = await Harness.create(now: now);
    final settings = AppSettings(core.kv);
    await settings.load();
    if (onboardingDone) await settings.setOnboardingDone(true);
    // Firebase is not initialised in tests: this is a local guest session.
    final auth = AuthController(core.kv);
    await auth.init();
    // Not started: no midnight timer or lifecycle observer in tests.
    final lifecycle = core.lifecycle;

    // The food library, loaded up front so screens list it at once.
    await core.foods.ensureLoaded();

    final harness = AppHarness._(core, settings, auth, lifecycle);
    harness._register();
    await JustDi.get<DailyQuestsController>().load();
    return harness;
  }

  /// Clears [JustDi]; use as `tearDown(AppHarness.reset)`.
  static void reset() => JustDi.reset(dispose: false);

  final Harness core;
  final AppSettings settings;
  final AuthController auth;
  final AppLifecycleWatcher lifecycle;

  void _register() {
    final h = core;
    void add<T extends Object>(T instance) =>
        JustDi.registerSingleton<T>(instance);

    add<Clock>(h.clock);
    add<UuidV7>(h.uuid);
    add<KvService>(h.kv);
    add<AppDatabase>(h.db);
    add<AppSettings>(settings);
    add<SfxService>(SfxService());
    add<HapticsService>(HapticsService());
    add<PipImageCache>(PipImageCache());
    add<GameHost>(GameHost(enabled: false));
    add<ConfigRegistry>(ConfigRegistry());
    add<FinanceConfigService>(FakeFinanceConfig());
    add<FinanceCurrencyService>(FakeFx());
    add<NotificationService>(h.notifications);
    add<LocaleCurrencyService>(LocaleCurrencyService());
    add<AuthController>(auth);
    add<LevelEventRepository>(h.levels);
    add<HabitRepository>(h.habitRepo);
    add<HealthRepository>(h.healthRepo);
    add<UserFoodsRepository>(h.userFoodsRepo);
    add<MealPlanRepository>(h.mealPlanRepo);
    add<FinanceRepository>(h.financeRepo);
    add<CustomRepository>(h.customRepo);
    add<XpEngine>(h.xp);
    add<LocalDataScope>(h.scope);
    add<SyncService>(h.sync);
    add<HabitsController>(h.habits);
    add<HealthController>(h.health);
    add<FoodCatalogStore>(h.foods);
    add<MealPlanController>(h.mealPlan);
    add<MealReminderScheduler>(h.mealReminders);
    add<FinancesController>(h.finances);
    add<CustomController>(h.custom);
    add<RewardsRepository>(h.rewardsRepo);
    add<RewardsController>(h.rewards);
    add<BossController>(h.boss);
    add<AchievementsController>(h.achievements);
    add<AccountService>(
      AccountService(
        auth: auth,
        sync: h.sync,
        scope: h.scope,
        xp: h.xp,
        notifications: h.notifications,
        reloadAll: h.reloadAll,
      ),
    );
    add<AppLifecycleWatcher>(lifecycle);
    // No absorb window or sync wait (the coordinator's own tests cover
    // them): their timers would still be pending when a test ends.
    add<CelebrationCoordinator>(
      CelebrationCoordinator(
        xp: h.xp,
        kv: h.kv,
        ownerUid: () => auth.uid,
        host: JustDi.get<GameHost>(),
        accountChanges: auth.currentUser,
        adoptWindow: Duration.zero,
      ),
    );
    add<DailyQuestsController>(
      DailyQuestsController(
        habits: h.habits,
        health: h.health,
        finances: h.finances,
        custom: h.custom,
        kv: h.kv,
        clock: h.clock,
        today: lifecycle.today,
        mealPlan: h.mealPlan,
      ),
    );
  }
}

/// Pumps the real app (router, tab shell, themes, l10n) at [location].
///
/// [themeMode] picks Night (dark), Day (light) or the system setting.
/// Needs an [AppHarness] to be registered.
Future<void> pumpApp(
  WidgetTester tester, {
  String location = Routes.today,
  ThemeMode themeMode = ThemeMode.dark,
}) async {
  JustDi.get<AppSettings>().themeMode.value = switch (themeMode) {
    ThemeMode.dark => AppThemeMode.night,
    ThemeMode.light => AppThemeMode.day,
    ThemeMode.system => AppThemeMode.system,
  };
  await tester.pumpWidget(
    LevelingSoloApp(key: UniqueKey(), initialLocation: location),
  );
  await settle(tester);
}

/// Pumps frames until nothing more is scheduled (or [maxFrames] pass).
///
/// Unlike `pumpAndSettle` it does not fail on endless animations such as a
/// spinner; it just stops.
Future<void> settle(WidgetTester tester, {int maxFrames = 40}) async {
  await tester.pump();
  for (var i = 0; i < maxFrames && tester.binding.hasScheduledFrame; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
