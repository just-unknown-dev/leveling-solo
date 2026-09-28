import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../core/settings/app_settings.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/boss/ui/boss_screen.dart';
import '../../features/custom/state/custom_controller.dart';
import '../../features/custom/ui/custom_screen.dart';
import '../../features/custom/ui/quest_detail_screen.dart';
import '../../features/custom/ui/quest_editor_screen.dart';
import '../../features/finances/ui/finance_onboarding_screen.dart';
import '../../features/finances/ui/finance_settings_screen.dart';
import '../../features/finances/ui/finances_screen.dart';
import '../../features/finances/ui/transaction_editor_screen.dart';
import '../../features/games/breathe/breathe_screen.dart';
import '../../features/games/firefly/firefly_catch_screen.dart';
import '../../features/games/glide/leaf_glide_screen.dart';
import '../../features/games/hop/pip_hop_screen.dart';
import '../../features/games/lantern/lantern_echo_screen.dart';
import '../../features/grove/grove_screen.dart';
import '../../features/habits/state/habits_controller.dart';
import '../../features/habits/ui/habit_detail_screen.dart';
import '../../features/habits/ui/habit_editor_screen.dart';
import '../../features/habits/ui/habits_screen.dart';
import '../../features/health/domain/health_framework.dart';
import '../../features/health/state/health_controller.dart';
import '../../features/health/ui/activity_log_editor_screen.dart';
import '../../features/health/ui/food/add_food_screen.dart';
import '../../features/health/ui/food/custom_food_editor_screen.dart';
import '../../features/health/ui/health_screen.dart';
import '../../features/health/ui/health_settings_screen.dart';
import '../../features/health/ui/plan/grocery_screen.dart';
import '../../features/health/ui/plan/meal_plan_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/profile/account_screen.dart';
import '../../features/profile/achievements_screen.dart';
import '../../features/profile/privacy_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shop/shop_screen.dart';
import '../../features/today/today_screen.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/not_found_screen.dart';
import '../shell/app_shell.dart';
import 'launch_location.dart';
import 'routes.dart';

/// The root navigator: full-screen pages (editors, settings, the grove)
/// open here, above the tab shell.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Builds the app router.
///
/// Starts at [initialLocation], else the route the app was launched with,
/// else Today. Authentication is automatic (anonymous or local guest), so
/// the auth redirect only covers the brief window without a user.
GoRouter buildRouter({String? initialLocation}) {
  final auth = JustDi.get<AuthController>();
  final settings = JustDi.get<AppSettings>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation ?? LaunchLocation.initial ?? Routes.today,
    refreshListenable: Listenable.merge([
      auth.currentUser,
      settings.onboardingDone,
    ]),
    errorBuilder: (_, _) => const NotFoundScreen(),
    redirect: (context, state) => appRedirect(
      state.uri,
      signedIn: auth.currentUser.value != null,
      onboardingDone: settings.onboardingDone.value,
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (_, _) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(routes: [_habits()]),
          StatefulShellBranch(routes: [_health()]),
          StatefulShellBranch(routes: [_finances()]),
          StatefulShellBranch(routes: [_quests()]),
        ],
      ),
      GoRoute(path: Routes.auth, builder: (_, _) => const AuthScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: Routes.account,
        builder: (_, _) => const AccountScreen(),
        routes: [
          // Public deletion page linked from the Play Store listing.
          GoRoute(
            path: 'delete',
            builder: (_, _) => const AccountScreen(focusDeletion: true),
          ),
        ],
      ),
      GoRoute(path: Routes.privacy, builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: Routes.grove,
        builder: (_, _) => const GroveScreen(),
        routes: [
          GoRoute(path: 'hop', builder: (_, _) => const PipHopScreen()),
          GoRoute(path: 'breathe', builder: (_, _) => const BreatheScreen()),
          GoRoute(
            path: 'firefly',
            builder: (_, _) => const FireflyCatchScreen(),
          ),
          GoRoute(path: 'glide', builder: (_, _) => const LeafGlideScreen()),
          GoRoute(
            path: 'lantern',
            builder: (_, _) => const LanternEchoScreen(),
          ),
        ],
      ),
      GoRoute(path: Routes.boss, builder: (_, _) => const BossScreen()),
      GoRoute(path: Routes.shop, builder: (_, _) => const ShopScreen()),
      GoRoute(
        path: Routes.achievements,
        builder: (_, _) => const AchievementsScreen(),
      ),
    ],
  );
}

/// Where to send [uri] instead, or null to show it.
///
/// Old links (`/`, `/dashboard`, `/custom/...`) move to their new homes;
/// without a user everything goes to sign-in; until onboarding is done
/// everything but a few public pages goes to the welcome flow.
String? appRedirect(
  Uri uri, {
  required bool signedIn,
  required bool onboardingDone,
}) {
  final legacy = legacyRedirect(uri);
  if (legacy != null) return legacy;

  final path = uri.path;
  if (!signedIn && path != Routes.auth) return Routes.authFrom(uri.toString());
  if (!onboardingDone && !Routes.beforeOnboarding.contains(path)) {
    return Routes.welcome;
  }
  if (onboardingDone && path == Routes.welcome) return Routes.today;
  return null;
}

/// The current location of a pre-shell link, or null when [uri] is current.
String? legacyRedirect(Uri uri) {
  final path = uri.path;
  if (path.isEmpty || path == '/' || path == '/dashboard') {
    return uri.replace(path: Routes.today).toString();
  }
  const old = '/custom';
  if (path == old || path.startsWith('$old/')) {
    return uri
        .replace(path: Routes.quests + path.substring(old.length))
        .toString();
  }
  return null;
}

GoRoute _habits() => GoRoute(
  path: Routes.habits,
  builder: (_, _) => const HabitsScreen(),
  routes: [
    GoRoute(
      path: 'new',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const HabitEditorScreen(),
    ),
    GoRoute(
      path: ':uid',
      builder: (_, state) => HabitDetailScreen(habitUid: _uid(state)),
      routes: [
        GoRoute(
          path: 'edit',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final habit = JustDi.get<HabitsController>().habitByUid(
              _uid(state),
            );
            return habit == null
                ? NotFoundScreen(message: context.l10n.appHabitNotFound)
                : HabitEditorScreen(existing: habit);
          },
        ),
      ],
    ),
  ],
);

GoRoute _health() => GoRoute(
  path: Routes.health,
  builder: (_, _) => const HealthScreen(),
  routes: [
    // `?meal=` is a MealType name; `?plan=1` starts with today's planned
    // meal on the plate.
    GoRoute(
      path: 'food/new',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => AddFoodScreen(
        meal: _mealType(state.uri.queryParameters['meal']),
        fromPlan: state.uri.queryParameters['plan'] == '1',
      ),
    ),
    // The meal plan, open at `?day=` (yyyy-mm-dd; today when missing).
    GoRoute(
      path: 'plan',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => MealPlanScreen(
        initialDay: LocalDate.tryParse(state.uri.queryParameters['day']),
      ),
      routes: [
        // Before `:date/:meal`; one segment never matches that anyway.
        GoRoute(
          path: 'grocery',
          parentNavigatorKey: rootNavigatorKey,
          builder: (_, state) => GroceryScreen(
            initialWeek: IsoWeek.tryParse(state.uri.queryParameters['week']),
          ),
        ),
        // Plans one meal of one date: Add food in plan mode.
        GoRoute(
          path: ':date/:meal',
          parentNavigatorKey: rootNavigatorKey,
          redirect: (_, state) =>
              _plannedMeal(state) == null ? Routes.mealPlan : null,
          builder: (_, state) {
            final (date, meal) = _plannedMeal(state)!;
            return AddFoodScreen.plan(date: date, meal: meal);
          },
        ),
      ],
    ),
    GoRoute(
      path: 'food/custom/new',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => CustomFoodEditorScreen(
        initialName: state.uri.queryParameters['name'],
      ),
    ),
    GoRoute(
      path: 'food/custom/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final food = JustDi.get<HealthController>().customFood(
          state.pathParameters['id'] ?? '',
        );
        return food == null
            ? NotFoundScreen(message: context.l10n.foodNotFound)
            : CustomFoodEditorScreen(existing: food);
      },
    ),
    GoRoute(
      path: 'activity/new',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const ActivityLogEditorScreen(),
    ),
    GoRoute(
      path: 'settings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const HealthSettingsScreen(),
    ),
  ],
);

GoRoute _finances() => GoRoute(
  path: Routes.finances,
  builder: (_, _) => const FinancesScreen(),
  routes: [
    // Reads `?kind=` itself.
    GoRoute(
      path: 'new',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const TransactionEditorScreen(),
    ),
    GoRoute(
      path: 'settings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const FinanceSettingsScreen(),
    ),
    GoRoute(
      path: 'onboarding',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const FinanceOnboardingScreen(),
    ),
  ],
);

GoRoute _quests() => GoRoute(
  path: Routes.quests,
  builder: (_, _) => const CustomScreen(),
  routes: [
    GoRoute(
      path: 'new',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const QuestEditorScreen(),
    ),
    GoRoute(
      path: ':uid',
      builder: (_, state) => QuestDetailScreen(questUid: _uid(state)),
      routes: [
        GoRoute(
          path: 'edit',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final quest = JustDi.get<CustomController>().questByUid(
              _uid(state),
            );
            return quest == null
                ? NotFoundScreen(message: context.l10n.appQuestNotFound)
                : QuestEditorScreen(existing: quest);
          },
        ),
      ],
    ),
  ],
);

/// The meal named by a `?meal=` query, if it is one.
MealType? _mealType(String? name) {
  for (final meal in MealType.values) {
    if (meal.name == name) return meal;
  }
  return null;
}

/// The date and meal of a `/health/plan/:date/:meal` link, or null when
/// either is not valid.
(LocalDate, MealType)? _plannedMeal(GoRouterState state) {
  final date = LocalDate.tryParse(state.pathParameters['date']);
  final meal = _mealType(state.pathParameters['meal']);
  return date == null || meal == null ? null : (date, meal);
}

/// The `:uid` path parameter (a record's cross-device id).
String _uid(GoRouterState state) => state.pathParameters['uid'] ?? '';
