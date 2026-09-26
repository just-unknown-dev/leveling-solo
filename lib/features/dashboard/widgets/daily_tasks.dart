import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/services/app_lifecycle_watcher.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../custom/data/quest.dart';
import '../../custom/state/custom_controller.dart';
import '../../finances/domain/finance_framework.dart';
import '../../finances/state/finances_controller.dart';
import '../../habits/state/habits_controller.dart';
import '../../health/state/health_controller.dart';

class DailyTaskColumns extends StatelessWidget {
  const DailyTaskColumns({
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
    final today = JustDi.get<AppLifecycleWatcher>().today;
    return SignalConsumer(
      signals: [
        today,
        habits.habits,
        health.todayFood,
        health.calorieTarget,
        finances.monthTransactions,
        finances.currencyCode,
        custom.activeQuests,
        custom.milestonesByQuest,
      ],
      builder: (context, _) {
        final todayKey = today.value.key;
        final remainingHabits = habits.totalToday - habits.completedToday;
        final calorieRemaining =
            (health.calorieTarget.value - health.caloriesToday).clamp(
              0,
              999999,
            );
        final monthNet = finances.monthNet;
        final pendingHabits = habits.dueToday
            .where((habit) => !habits.statsFor(habit).doneToday)
            .toList();
        final firstPendingHabit = pendingHabits.isEmpty
            ? null
            : pendingHabits.first;
        final todaysFoodCount = health.todayFood.value.length;
        final todaysActivityCount = health.todayActivities.value.length;
        final todaysTransactions = finances.monthTransactions.value
            .where((tx) => tx.date.key == todayKey)
            .toList();
        final firstActiveQuest = custom.activeQuests.value.isEmpty
            ? null
            : custom.activeQuests.value.first;
        Quest? questWithOpenMilestone;
        for (final quest in custom.activeQuests.value) {
          final milestones = custom.currentMilestones(quest);
          if (milestones.any((milestone) => !milestone.completed)) {
            questWithOpenMilestone = quest;
            break;
          }
        }
        final openQuestId = questWithOpenMilestone?.uid;
        final openQuestRoute = openQuestId == null
            ? '/custom'
            : '/custom/$openQuestId';
        final hasActiveMilestones = custom.activeQuests.value.any(
          (quest) => custom.currentMilestones(quest).isNotEmpty,
        );
        final allMilestonesDone = hasActiveMilestones && openQuestId == null;

        final l10n = context.l10n;
        final habitsDoneToday = l10n.dashboardTaskDoneToday(
          habits.completedToday,
          habits.totalToday,
        );
        final habitTasks = [
          _DailyTask(
            title: firstPendingHabit == null
                ? l10n.dashboardTaskAllHabitsCompleted
                : l10n.dashboardTaskFinishHabit(firstPendingHabit.name),
            subtitle: firstPendingHabit == null
                ? habitsDoneToday
                : l10n.dashboardTaskHabitsRemaining(pendingHabits.length),
            done: remainingHabits <= 0,
            actionRoute: firstPendingHabit == null
                ? '/habits'
                : '/habits/${firstPendingHabit.uid}',
          ),
          _DailyTask(
            title: remainingHabits <= 0
                ? l10n.dashboardTaskPlanTomorrow
                : l10n.dashboardTaskCompleteRemainingHabits,
            subtitle: habitsDoneToday,
            done: remainingHabits <= 0,
            actionRoute: '/habits',
          ),
        ];

        final healthTasks = [
          _DailyTask(
            title: calorieRemaining == 0
                ? l10n.dashboardTaskCalorieTargetReached
                : l10n.dashboardTaskLogMoreKcal(calorieRemaining),
            subtitle: todaysFoodCount == 0
                ? l10n.dashboardTaskNoFoodYet
                : l10n.dashboardTaskFoodEntriesToday(todaysFoodCount),
            done: calorieRemaining == 0,
            actionRoute: '/health/food/new',
          ),
          _DailyTask(
            title: todaysActivityCount == 0
                ? l10n.dashboardTaskLogFirstActivity
                : l10n.dashboardTaskActivityStreak(todaysActivityCount),
            subtitle: l10n.dashboardTaskMovementSubtitle,
            done: todaysActivityCount > 0,
            actionRoute: '/health/activity/new',
          ),
        ];

        final monthNetAbs = finances.format(monthNet.abs(), compact: true);
        final financesTasks = [
          _DailyTask(
            title: todaysTransactions.isEmpty
                ? l10n.dashboardTaskLogFirstTransaction
                : l10n.dashboardTaskTransactionsToday(
                    todaysTransactions.length,
                  ),
            subtitle: todaysTransactions.isEmpty
                ? l10n.dashboardTaskDailyCaptureSubtitle
                : l10n.dashboardTaskTransactionSummary(
                    todaysTransactions.first.kind.title,
                    todaysTransactions.first.label,
                  ),
            done: todaysTransactions.isNotEmpty,
            actionRoute: '/finances/new',
          ),
          _DailyTask(
            title: monthNet >= 0
                ? l10n.dashboardTaskStayInSurplus
                : l10n.dashboardTaskRecoverToBreakEven(monthNetAbs),
            subtitle: l10n.dashboardNet(
              '${monthNet >= 0 ? '+' : '-'}$monthNetAbs',
            ),
            done: monthNet >= 0,
            actionRoute: '/finances',
          ),
        ];

        final customTasks = [
          _DailyTask(
            title: firstActiveQuest == null
                ? l10n.dashboardTaskCreateQuest
                : l10n.dashboardTaskAdvanceQuest(firstActiveQuest.title),
            subtitle: l10n.dashboardTaskActiveQuests(custom.activeQuestCount),
            done: custom.activeQuestCount > 0,
            actionRoute: firstActiveQuest == null
                ? '/custom'
                : '/custom/${firstActiveQuest.uid}',
          ),
          _DailyTask(
            title: openQuestId != null
                ? l10n.dashboardTaskCompleteOpenMilestone
                : allMilestonesDone
                ? l10n.dashboardTaskAllMilestonesComplete
                : l10n.dashboardTaskAddMilestones,
            subtitle: l10n.dashboardTaskMilestonesCompletedTotal(
              custom.completedMilestoneCount,
            ),
            done: allMilestonesDone,
            actionRoute: openQuestId != null
                ? openQuestRoute
                : firstActiveQuest == null
                ? '/custom/new'
                : '/custom/${firstActiveQuest.uid}',
          ),
        ];

        final columns = [
          _TaskColumnData(
            title: LifeCategory.habits.title,
            color: AppColors.habits,
            icon: Icons.bolt_rounded,
            route: '/habits',
            tasks: habitTasks,
          ),
          _TaskColumnData(
            title: LifeCategory.health.title,
            color: AppColors.health,
            icon: Icons.favorite_rounded,
            route: '/health',
            tasks: healthTasks,
          ),
          _TaskColumnData(
            title: LifeCategory.finances.title,
            color: AppColors.finances,
            icon: Icons.savings_rounded,
            route: '/finances',
            tasks: financesTasks,
          ),
          _TaskColumnData(
            title: LifeCategory.custom.title,
            color: AppColors.custom,
            icon: Icons.auto_awesome_rounded,
            route: '/custom',
            tasks: customTasks,
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final targetWidth = width >= 1200
                ? (width - (AppSpacing.md * 3)) / 4
                : width >= 760
                ? (width - AppSpacing.md) / 2
                : width;

            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final column in columns)
                  SizedBox(
                    width: targetWidth,
                    child: _TaskColumn(column: column),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TaskColumnData {
  const _TaskColumnData({
    required this.title,
    required this.color,
    required this.icon,
    required this.route,
    required this.tasks,
  });

  final String title;
  final Color color;
  final IconData icon;
  final String route;
  final List<_DailyTask> tasks;
}

class _DailyTask {
  const _DailyTask({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.actionRoute,
  });

  final String title;
  final String subtitle;
  final bool done;
  final String actionRoute;
}

class _TaskColumn extends StatelessWidget {
  const _TaskColumn({required this.column});

  final _TaskColumnData column;

  @override
  Widget build(BuildContext context) {
    final completedCount = column.tasks.where((task) => task.done).length;
    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: column.color.withValues(alpha: 0.25),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          leading: Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: column.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(column.icon, color: column.color),
          ),
          title: Text(
            column.title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            context.l10n.dashboardTasksComplete(
              completedCount,
              column.tasks.length,
            ),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          children: [
            for (final task in column.tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _TaskTile(
                  task: task,
                  color: column.color,
                  onTap: () => context.push(task.actionRoute),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.push(column.route),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: Text(context.l10n.dashboardOpenLane),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.color,
    required this.onTap,
  });

  final _DailyTask task;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: task.done
                ? color.withValues(alpha: 0.11)
                : Colors.white.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(
              color: task.done
                  ? color.withValues(alpha: 0.28)
                  : AppColors.glassStroke,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                task.done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: task.done ? color : AppColors.textMuted,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: color.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
