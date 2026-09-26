import 'package:flutter/material.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/leveling/life_category.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../custom/state/custom_controller.dart';
import '../../finances/state/finances_controller.dart';
import '../../habits/state/habits_controller.dart';
import '../../health/state/health_controller.dart';

class SnapshotBoard extends StatelessWidget {
  const SnapshotBoard({
    super.key,
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    return SignalConsumer(
      signals: [
        habits.habits,
        health.todayFood,
        health.todayActivities,
        health.calorieTarget,
        finances.monthTransactions,
        finances.currencyCode,
        custom.activeQuests,
        custom.milestonesByQuest,
      ],
      builder: (context, _) {
        final l10n = context.l10n;
        final signedNet =
            '${finances.monthNet >= 0 ? '+' : '-'}${finances.format(finances.monthNet.abs(), compact: true)}';
        return GlassCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.dashboardSnapshotTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.dashboardSnapshotSubtitle,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              _SnapshotRow(
                icon: Icons.bolt_rounded,
                color: AppColors.habits,
                title: LifeCategory.habits.title,
                detail: l10n.dashboardHabitsCompletedToday(
                  habits.completedToday,
                  habits.totalToday,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _SnapshotRow(
                icon: Icons.favorite_rounded,
                color: AppColors.health,
                title: LifeCategory.health.title,
                detail: l10n.dashboardKcalTracked(
                  health.caloriesToday,
                  health.calorieTarget.value,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _SnapshotRow(
                icon: Icons.savings_rounded,
                color: AppColors.finances,
                title: LifeCategory.finances.title,
                detail: l10n.dashboardNetThisMonth(signedNet),
              ),
              const SizedBox(height: AppSpacing.md),
              _SnapshotRow(
                icon: Icons.auto_awesome_rounded,
                color: AppColors.custom,
                title: LifeCategory.custom.title,
                detail: l10n.dashboardSnapshotQuests(
                  custom.activeQuestCount,
                  custom.completedMilestoneCount,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SnapshotRow extends StatelessWidget {
  const _SnapshotRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
