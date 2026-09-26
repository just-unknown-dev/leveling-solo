import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart' show LevelProgress;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/services/app_lifecycle_watcher.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/level_ring.dart';
import '../../../shared/widgets/rank_badge.dart';
import '../../auth/auth_controller.dart';
import '../../custom/state/custom_controller.dart';
import '../../finances/state/finances_controller.dart';
import '../../habits/state/habits_controller.dart';
import '../../health/state/health_controller.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SignalBuilder2(
            signal1: auth.currentUser,
            signal2: JustDi.get<AppLifecycleWatcher>().today,
            builder: (context, user, today, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.MMMMEEEEd().format(today.toDateTime()),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  context.l10n.dashboardWelcomeBack(
                    user?.label ?? context.l10n.dashboardDefaultName,
                  ),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.dashboardHeaderTagline,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.profileTitle,
          onPressed: () => context.push('/profile'),
          icon: const CircleAvatar(
            backgroundColor: AppColors.surfaceHigh,
            child: Icon(Icons.person_rounded, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.xp,
    required this.auth,
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final XpEngine xp;
  final AuthController auth;
  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: const LinearGradient(
        colors: [Color(0xFFF4ECE1), Color(0xFFFFFCF8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: SignalConsumer(
        signals: [
          xp.progress,
          auth.currentUser,
          habits.habits,
          health.todayFood,
          health.calorieTarget,
          finances.monthTransactions,
          finances.currencyCode,
          custom.activeQuests,
        ],
        builder: (context, _) {
          final progress = xp.progress.value;
          final user = auth.currentUser.value;
          final l10n = context.l10n;
          final name = (user?.label != null && user!.label!.isNotEmpty)
              ? user.label!
              : l10n.dashboardDefaultName;

          final narrative = _buildHeroNarrative(
            l10n: l10n,
            name: name,
            progress: progress,
            habitsCompleted: habits.completedToday,
            habitsTotal: habits.totalToday,
            caloriesToday: health.caloriesToday,
            calorieTarget: health.calorieTarget.value,
            monthNet: finances.monthNet,
            activeQuests: custom.activeQuestCount,
            completedMilestones: custom.completedMilestoneCount,
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 760;

              final narrativeWidget = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RankBadge(level: progress.level),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    narrative,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.55,
                    ),
                  ),
                ],
              );

              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LevelRing(progress: progress, size: 110),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: narrativeWidget),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LevelRing(progress: progress, size: 142),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [narrativeWidget],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Generates a dynamic, context-aware narrative sentence for the hero panel
/// based on live completion state across all four categories.
String _buildHeroNarrative({
  required AppLocalizations l10n,
  required String name,
  required LevelProgress progress,
  required int habitsCompleted,
  required int habitsTotal,
  required int caloriesToday,
  required int calorieTarget,
  required double monthNet,
  required int activeQuests,
  required int completedMilestones,
}) {
  final allHabitsDone = habitsTotal > 0 && habitsCompleted >= habitsTotal;
  final noHabitsYet = habitsTotal == 0;
  final caloriesDone = calorieTarget > 0 && caloriesToday >= calorieTarget;
  final financesPositive = monthNet >= 0;
  final hasQuests = activeQuests > 0;
  final hasMilestones = completedMilestones > 0;
  final xpLeft = progress.xpRemaining;
  final level = progress.level;
  final fraction = progress.fraction;

  // Nearly leveling up — highest priority message
  if (xpLeft <= 30) {
    return l10n.dashboardNarrativeNearLevelUp(name, xpLeft, level + 1);
  }

  // All four systems are green
  if (allHabitsDone && caloriesDone && financesPositive && hasQuests) {
    return l10n.dashboardNarrativeAllGreen(name, level, xpLeft);
  }

  // Habits all done — nudge towards weakest other lane
  if (allHabitsDone && !caloriesDone) {
    final kcalLeft = calorieTarget - caloriesToday;
    return l10n.dashboardNarrativeHabitsDoneHealthOpen(
      name,
      kcalLeft,
      xpLeft,
      level,
    );
  }

  if (allHabitsDone && !financesPositive) {
    return l10n.dashboardNarrativeHabitsDoneFinanceNegative(
      name,
      xpLeft,
      level + 1,
    );
  }

  if (allHabitsDone && !hasQuests) {
    return l10n.dashboardNarrativeHabitsDoneNoQuests(name, xpLeft);
  }

  // Habits partially done
  if (!noHabitsYet && !allHabitsDone) {
    final remaining = habitsTotal - habitsCompleted;
    if (fraction >= 0.75) {
      return l10n.dashboardNarrativeHabitsNearlyDone(
        remaining,
        name,
        level,
        xpLeft,
      );
    }
    return l10n.dashboardNarrativeHabitsOpen(name, remaining, level, xpLeft);
  }

  // Finance lane is the bottleneck
  if (!financesPositive) {
    return l10n.dashboardNarrativeFinanceGap(name, xpLeft, level + 1);
  }

  // Quest milestone earned — acknowledge momentum
  if (hasMilestones && hasQuests) {
    return l10n.dashboardNarrativeMilestones(
      completedMilestones,
      name,
      xpLeft,
      level,
    );
  }

  // Generic fallback with XP context
  return l10n.dashboardNarrativeDefault(name, level, xpLeft);
}
