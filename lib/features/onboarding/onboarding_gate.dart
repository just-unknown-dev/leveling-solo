import '../../core/settings/app_settings.dart';
import '../custom/state/custom_controller.dart';
import '../finances/state/finances_controller.dart';
import '../habits/state/habits_controller.dart';
import '../health/state/health_controller.dart';

/// Marks onboarding done, silently, for users who already have data (they
/// used the app before the welcome flow existed, or signed in on a new
/// device). Call at startup once the controllers are loaded.
///
/// "Data" is any habit, quest, food or activity log, transaction, or money
/// tracking already set up.
Future<void> ensureOnboardingState({
  required AppSettings settings,
  required HabitsController habits,
  required HealthController health,
  required FinancesController finances,
  required CustomController custom,
}) async {
  if (settings.onboardingDone.value) return;
  final hasData =
      habits.habits.value.isNotEmpty ||
      custom.activeQuests.value.isNotEmpty ||
      custom.archivedQuests.value.isNotEmpty ||
      health.todayFood.value.isNotEmpty ||
      health.recentActivities.value.isNotEmpty ||
      finances.recentTransactions.value.isNotEmpty ||
      finances.monthTransactions.value.isNotEmpty ||
      finances.onboardingDone.value;
  if (hasData) await settings.setOnboardingDone(true);
}
