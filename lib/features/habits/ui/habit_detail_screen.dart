import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/habit.dart';
import '../domain/habit_framework.dart';
import '../state/habits_controller.dart';
import 'habit_labels.dart';
import 'widgets/habit_heatmap.dart';

//// Detail view for a single habit: level progress, streak stats, the framework
/// guidance and level actions.
class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitUid});

  final String habitUid;

  @override
  Widget build(BuildContext context) {
    final controller = JustDi.get<HabitsController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.habitsDetailTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.commonEdit,
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => context.push('/habits/$habitUid/edit'),
          ),
        ],
      ),
      body: SignalBuilder<Map<String, HabitStats>>(
        signal: controller.stats,
        builder: (context, _, _) {
          final habit = controller.habitByUid(habitUid);
          if (habit == null) {
            return Center(child: Text(context.l10n.habitsNotFound));
          }
          return _Body(
            habit: habit,
            stats: controller.statsFor(habit),
            controller: controller,
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.habit,
    required this.stats,
    required this.controller,
  });
  final Habit habit;
  final HabitStats stats;
  final HabitsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final levelInfo = habit.levelInfo;
    final progress = stats.periodsRequired == 0
        ? 1.0
        : (stats.levelProgress / stats.periodsRequired).clamp(0.0, 1.0);
    final unit = stats.unit.name;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        GlassCard(
          gradient: LinearGradient(
            colors: [
              habit.category.color.withValues(alpha: 0.25),
              Colors.transparent,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            children: [
              Icon(habit.category.icon, color: habit.category.color, size: 40),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      l10n.habitsLevelWithTitle(habit.level, levelInfo.title),
                      style: TextStyle(
                        color: habit.category.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      scheduleLabel(habit.schedule),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                color: AppColors.warning,
                value: '${stats.currentStreak}',
                label: l10n.habitsCurrentStreakLabel(unit),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.emoji_events_rounded,
                color: AppColors.secondary,
                value: '${stats.longestStreak}',
                label: l10n.habitsLongestStreakLabel(unit),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.habitsLevelProgressTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: AppColors.surfaceHigh,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    habit.category.color,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                stats.isMaxLevel
                    ? l10n.habitsMaxLevelNote
                    : stats.unit == PeriodUnit.week
                    ? l10n.habitsLevelProgressWeeks(
                        stats.levelProgress,
                        stats.periodsRequired,
                      )
                    : l10n.habitsLevelProgressDays(
                        stats.levelProgress,
                        stats.periodsRequired,
                      ),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              if (!stats.isMaxLevel) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  levelUpRequirement(habit.schedule, stats.periodsRequired),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
              if (stats.canLevelUp) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () async {
                    await controller.levelUp(habit);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.l10n.habitsLeveledUpSnack),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.arrow_upward_rounded),
                  label: Text(l10n.habitsLevelUpButton(habit.level + 1)),
                ),
              ],
              if (stats.canDropLevel) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: () => _confirmDropLevel(context),
                  icon: const Icon(Icons.arrow_downward_rounded),
                  label: Text(
                    stats.shouldSuggestDropLevel
                        ? l10n.habitsDropLevelSuggested(habit.level - 1)
                        : l10n.habitsDropLevelButton(habit.level - 1),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        HabitHeatmap(
          habit: habit,
          completions: controller.completionsFor(habit.uid),
          today: controller.today,
        ),
        const SizedBox(height: AppSpacing.lg),
        _GuidanceCard(habit: habit),
        if (habit.ifThenFallback.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.habitsIfThenTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  habit.ifThenFallback,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        if (!stats.doneToday)
          FilledButton.icon(
            onPressed: () => controller.completeToday(habit),
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.habitsCompleteForToday),
          )
        else
          Center(
            child: Text(
              l10n.habitsCompletedToday,
              style: const TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        TextButton.icon(
          onPressed: () async {
            await controller.archiveHabit(habit);
            if (context.mounted) context.pop();
          },
          icon: const Icon(Icons.archive_rounded, color: AppColors.textMuted),
          label: Text(
            l10n.habitsArchiveHabit,
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDropLevel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.habitsDropLevelDialogTitle(habit.level - 1)),
        content: Text(context.l10n.habitsDropLevelDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.habitsDropLevelConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.dropLevel(habit);
  }
}

class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.habitsLevelPathTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final info in HabitFramework.levels)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: info.level == habit.level
                        ? habit.category.color
                        : AppColors.surfaceHigh,
                    child: Text(
                      '${info.level}',
                      style: TextStyle(
                        color: info.level == habit.level
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: info.level == habit.level
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          info.activity,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
