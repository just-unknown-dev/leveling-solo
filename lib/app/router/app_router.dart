import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../features/auth/auth_controller.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/custom/data/quest.dart';
import '../../features/custom/ui/custom_screen.dart';
import '../../features/custom/ui/quest_detail_screen.dart';
import '../../features/custom/ui/quest_editor_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/finances/ui/finance_settings_screen.dart';
import '../../features/finances/ui/finances_screen.dart';
import '../../features/finances/ui/transaction_editor_screen.dart';
import '../../features/finances/ui/finance_onboarding_screen.dart';
import '../../features/habits/data/habit.dart';
import '../../features/habits/ui/habit_editor_screen.dart';
import '../../features/habits/ui/habit_detail_screen.dart';
import '../../features/habits/ui/habits_screen.dart';
import '../../features/health/ui/activity_log_editor_screen.dart';
import '../../features/health/ui/food_entry_editor_screen.dart';
import '../../features/health/ui/health_screen.dart';
import '../../features/health/ui/health_settings_screen.dart';
import '../../features/profile/profile_screen.dart';

/// Builds the app router. Authentication is automatic (anonymous/local guest),
/// so [auth] mainly guards against the brief null window during sign-in.
GoRouter buildRouter() {
  final auth = JustDi.get<AuthController>();

  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: auth.currentUser,
    redirect: (context, state) {
      final signedIn = auth.currentUser.value != null;
      final goingToAuth = state.matchedLocation == '/auth';
      if (!signedIn && !goingToAuth) return '/auth';
      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
      GoRoute(path: '/dashboard', builder: (_, _) => const DashboardScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: '/habits',
        builder: (_, _) => const HabitsScreen(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const HabitEditorScreen()),
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                HabitEditorScreen(existing: state.extra as Habit?),
          ),
          GoRoute(
            path: ':id',
            builder: (_, state) => HabitDetailScreen(
              habitId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/health',
        builder: (_, _) => const HealthScreen(),
        routes: [
          GoRoute(
            path: 'food/new',
            builder: (_, _) => const FoodEntryEditorScreen(),
          ),
          GoRoute(
            path: 'activity/new',
            builder: (_, _) => const ActivityLogEditorScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, _) => const HealthSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/finances',
        builder: (_, _) => const FinancesScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, _) => const TransactionEditorScreen(),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, _) => const FinanceSettingsScreen(),
          ),
          GoRoute(
            path: 'onboarding',
            builder: (_, _) => const FinanceOnboardingScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/custom',
        builder: (_, _) => const CustomScreen(),
        routes: [
          GoRoute(path: 'new', builder: (_, _) => const QuestEditorScreen()),
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                QuestEditorScreen(existing: state.extra as Quest?),
          ),
          GoRoute(
            path: ':id',
            builder: (_, state) => QuestDetailScreen(
              questId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
}
