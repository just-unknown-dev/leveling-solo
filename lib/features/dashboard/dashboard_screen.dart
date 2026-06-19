import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/leveling/level_thresholds.dart';
import '../../core/leveling/life_category.dart';
import '../../core/leveling/xp_engine.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/custom/data/quest.dart';
import '../../features/custom/state/custom_controller.dart';
import '../../features/finances/state/finances_controller.dart';
import '../../features/habits/state/habits_controller.dart';
import '../../features/health/state/health_controller.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/level_ring.dart';

/// Home dashboard: profile level, XP and the four life categories.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.get<XpEngine>();
    final auth = JustDi.get<AuthController>();
    final habits = JustDi.get<HabitsController>();
    final health = JustDi.get<HealthController>();
    final finances = JustDi.get<FinancesController>();
    final custom = JustDi.get<CustomController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6F1E9), Color(0xFFFCFAF6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 720;
              final isDesktop = constraints.maxWidth >= 1100;
              final padding = isDesktop
                  ? const EdgeInsets.fromLTRB(28, 28, 28, 40)
                  : const EdgeInsets.fromLTRB(16, 16, 16, 32);

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: ListView(
                    padding: padding,
                    children: [
                      _Header(auth: auth),
                      const SizedBox(height: AppSpacing.lg),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _HeroPanel(
                                xp: xp,
                                auth: auth,
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 5,
                              child: _SnapshotBoard(
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _HeroPanel(
                          xp: xp,
                          auth: auth,
                          habits: habits,
                          health: health,
                          finances: finances,
                          custom: custom,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        GridView.count(
                          crossAxisCount: isDesktop ? 4 : 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: isDesktop
                              ? 1.02
                              : isTablet
                              ? 0.98
                              : 0.9,
                          children: [
                            for (final category in LifeCategory.values)
                              _CategoryCard(
                                category: category,
                                xp: xp,
                                habits: habits,
                                health: health,
                                finances: finances,
                                custom: custom,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SnapshotBoard(
                          habits: habits,
                          health: health,
                          finances: finances,
                          custom: custom,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      _SectionHeader(
                        title: 'Focus lanes',
                        subtitle:
                            'Choose the area that needs attention today and keep the rest moving in parallel.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DailyTaskColumns(
                        habits: habits,
                        health: health,
                        finances: finances,
                        custom: custom,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.auth});
  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Row(
      children: [
        Expanded(
          child: SignalBuilder(
            signal: auth.currentUser,
            builder: (context, user, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Welcome back, ${user?.label ?? 'Hero'}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'A lighter workspace for building momentum across every lane.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        IconButton(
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

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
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
          finances.currencySymbol,
          custom.activeQuests,
        ],
        builder: (context, _) {
          final progress = xp.progress.value;
          final user = auth.currentUser.value;
          final name = (user?.label != null && user!.label!.isNotEmpty)
              ? user.label!
              : 'Hero';

          final narrative = _buildHeroNarrative(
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

              final narrativeWidget = Text(
                narrative,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.55,
                ),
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
    return '$name is $xpLeft XP from level ${level + 1}. One clean push across any lane gets you there right now.';
  }

  // All four systems are green
  if (allHabitsDone && caloriesDone && financesPositive && hasQuests) {
    return 'All lanes are green, $name. Level $level fully operational — $xpLeft XP until the next milestone. Use the surplus to go deeper.';
  }

  // Habits all done — nudge towards weakest other lane
  if (allHabitsDone && !caloriesDone) {
    final kcalLeft = calorieTarget - caloriesToday;
    return 'Habit stack complete, $name. ${kcalLeft} kcal left to log closes the health lane — $xpLeft XP still waiting at level $level.';
  }

  if (allHabitsDone && !financesPositive) {
    return 'Habits locked in, $name. Flip the finance lane positive and you pocket the XP — $xpLeft to level ${level + 1}.';
  }

  if (allHabitsDone && !hasQuests) {
    return 'Habits clear, $name. Open a custom quest to push the fourth lane and accelerate the ${xpLeft} XP climb.';
  }

  // Habits partially done
  if (!noHabitsYet && !allHabitsDone) {
    final remaining = habitsTotal - habitsCompleted;
    if (fraction >= 0.75) {
      return '$remaining ${remaining == 1 ? 'habit' : 'habits'} left, $name. Level $level is $xpLeft XP from the next — close the stack and let momentum carry the other lanes.';
    }
    return '$name has $remaining ${remaining == 1 ? 'habit' : 'habits'} still open today. At level $level, every consistent rep moves the XP counter — $xpLeft to go.';
  }

  // Finance lane is the bottleneck
  if (!financesPositive) {
    return 'Recover the month, $name — the finance gap is the clearest win right now. $xpLeft XP to level ${level + 1} and the lane metrics compound fast once the trend turns positive.';
  }

  // Quest milestone earned — acknowledge momentum
  if (hasMilestones && hasQuests) {
    return '$completedMilestones milestone${completedMilestones == 1 ? '' : 's'} done, $name. Keep the quest chain moving alongside your habits — $xpLeft XP left at level $level.';
  }

  // Generic fallback with XP context
  return '$name is level $level. $xpLeft XP to the next — today is about clean execution across every lane. Stack them one at a time.';
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(color: tone, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SnapshotBoard extends StatelessWidget {
  const _SnapshotBoard({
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
        finances.currencySymbol,
        custom.activeQuests,
        custom.milestonesByQuest,
      ],
      builder: (context, _) => GlassCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Snapshot', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'A quick read on the systems currently moving.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SnapshotRow(
              icon: Icons.bolt_rounded,
              color: AppColors.habits,
              title: 'Habits',
              detail:
                  '${habits.completedToday}/${habits.totalToday} completed today',
            ),
            const SizedBox(height: AppSpacing.md),
            _SnapshotRow(
              icon: Icons.favorite_rounded,
              color: AppColors.health,
              title: 'Health',
              detail:
                  '${health.caloriesToday}/${health.calorieTarget.value} kcal tracked',
            ),
            const SizedBox(height: AppSpacing.md),
            _SnapshotRow(
              icon: Icons.savings_rounded,
              color: AppColors.finances,
              title: 'Finances',
              detail:
                  '${finances.monthNet >= 0 ? '+' : '-'}${finances.currencySymbol.value}${finances.monthNet.abs().round()} net this month',
            ),
            const SizedBox(height: AppSpacing.md),
            _SnapshotRow(
              icon: Icons.auto_awesome_rounded,
              color: AppColors.custom,
              title: 'Custom',
              detail:
                  '${custom.activeQuestCount} active quests · ${custom.completedMilestoneCount} milestones finished',
            ),
          ],
        ),
      ),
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

class _DailyTaskColumns extends StatelessWidget {
  const _DailyTaskColumns({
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
        health.calorieTarget,
        finances.monthTransactions,
        finances.currencySymbol,
        custom.activeQuests,
        custom.milestonesByQuest,
      ],
      builder: (context, _) {
        final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final remainingHabits = habits.totalToday - habits.completedToday;
        final calorieRemaining =
            (health.calorieTarget.value - health.caloriesToday).clamp(
              0,
              999999,
            );
        final monthNet = finances.monthNet;
        final currency = finances.currencySymbol.value;
        final pendingHabits = habits.habits.value
            .where((habit) => !habit.isCompletedToday)
            .toList();
        final firstPendingHabit = pendingHabits.isEmpty
            ? null
            : pendingHabits.first;
        final todaysFoodCount = health.todayFood.value.length;
        final todaysActivityCount = health.todayActivities.value.length;
        final todaysTransactions = finances.monthTransactions.value
            .where((tx) => tx.date == todayKey)
            .toList();
        final firstActiveQuest = custom.activeQuests.value.isEmpty
            ? null
            : custom.activeQuests.value.first;
        Quest? questWithOpenMilestone;
        for (final quest in custom.activeQuests.value) {
          final questId = quest.id;
          if (questId == null) continue;
          final milestones =
              custom.milestonesByQuest.value[questId] ?? const [];
          if (milestones.any((milestone) => !milestone.completed)) {
            questWithOpenMilestone = quest;
            break;
          }
        }
        final openQuestId = questWithOpenMilestone?.id;
        final openQuestRoute = openQuestId == null
            ? '/custom'
            : '/custom/$openQuestId';

        final habitTasks = [
          _DailyTask(
            title: firstPendingHabit == null
                ? 'All habits completed'
                : 'Finish: ${firstPendingHabit.name}',
            subtitle: firstPendingHabit == null
                ? '${habits.completedToday}/${habits.totalToday} done today'
                : '${pendingHabits.length} habit${pendingHabits.length == 1 ? '' : 's'} remaining today',
            done: remainingHabits <= 0,
            actionRoute: firstPendingHabit?.id == null
                ? '/habits'
                : '/habits/${firstPendingHabit!.id}',
          ),
          _DailyTask(
            title: remainingHabits <= 0
                ? 'Plan tomorrow habit stack'
                : 'Complete all remaining habits',
            subtitle:
                '${habits.completedToday}/${habits.totalToday} done today',
            done: remainingHabits <= 0,
            actionRoute: '/habits',
          ),
        ];

        final healthTasks = [
          _DailyTask(
            title: calorieRemaining == 0
                ? 'Calorie target reached'
                : 'Log about $calorieRemaining kcal more',
            subtitle: todaysFoodCount == 0
                ? 'No food entries yet today'
                : '$todaysFoodCount food entr${todaysFoodCount == 1 ? 'y' : 'ies'} today',
            done: calorieRemaining == 0,
            actionRoute: '/health/food/new',
          ),
          _DailyTask(
            title: todaysActivityCount == 0
                ? 'Log your first activity today'
                : 'Activity streak: $todaysActivityCount logged today',
            subtitle: 'Movement log keeps health XP compounding',
            done: todaysActivityCount > 0,
            actionRoute: '/health/activity/new',
          ),
        ];

        final financesTasks = [
          _DailyTask(
            title: todaysTransactions.isEmpty
                ? 'Log today\'s first transaction'
                : 'Today: ${todaysTransactions.length} transaction${todaysTransactions.length == 1 ? '' : 's'} tracked',
            subtitle: todaysTransactions.isEmpty
                ? 'Daily capture keeps your budget accurate'
                : '${todaysTransactions.first.type.title}: ${todaysTransactions.first.label}',
            done: todaysTransactions.isNotEmpty,
            actionRoute: '/finances/new',
          ),
          _DailyTask(
            title: monthNet >= 0
                ? 'Stay in surplus this month'
                : 'Recover $currency${monthNet.abs().round()} to break even',
            subtitle:
                '${monthNet >= 0 ? '+' : '-'}$currency${monthNet.abs().round()} net',
            done: monthNet >= 0,
            actionRoute: '/finances',
          ),
        ];

        final customTasks = [
          _DailyTask(
            title: firstActiveQuest == null
                ? 'Create a quest for today'
                : 'Advance: ${firstActiveQuest.title}',
            subtitle: '${custom.activeQuestCount} active quest(s)',
            done: custom.activeQuestCount > 0,
            actionRoute: firstActiveQuest?.id == null
                ? '/custom'
                : '/custom/${firstActiveQuest!.id}',
          ),
          _DailyTask(
            title: openQuestId == null
                ? 'Add milestones to your quest'
                : 'Complete one open milestone',
            subtitle:
                '${custom.completedMilestoneCount} milestone(s) completed total',
            done: openQuestId != null,
            actionRoute: openQuestId == null ? '/custom/new' : openQuestRoute,
          ),
        ];

        final columns = [
          _TaskColumnData(
            title: 'Habits',
            color: AppColors.habits,
            icon: Icons.bolt_rounded,
            route: '/habits',
            tasks: habitTasks,
          ),
          _TaskColumnData(
            title: 'Health',
            color: AppColors.health,
            icon: Icons.favorite_rounded,
            route: '/health',
            tasks: healthTasks,
          ),
          _TaskColumnData(
            title: 'Finances',
            color: AppColors.finances,
            icon: Icons.savings_rounded,
            route: '/finances',
            tasks: financesTasks,
          ),
          _TaskColumnData(
            title: 'Custom',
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
            '$completedCount/${column.tasks.length} tasks complete',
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
                label: const Text('Open lane'),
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.xp,
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final LifeCategory category;
  final XpEngine xp;
  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () => context.push(category.route),
      gradient: LinearGradient(
        colors: [category.color.withValues(alpha: 0.1), Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: category.color.withValues(alpha: 0.22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(category.icon, color: category.color),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            category.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            category.tagline,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: DefaultTextStyle(
              style: TextStyle(
                color: category.color,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              child: _CategoryMetric(
                category: category,
                xp: xp,
                habits: habits,
                health: health,
                finances: finances,
                custom: custom,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryMetric extends StatelessWidget {
  const _CategoryMetric({
    required this.category,
    required this.xp,
    required this.habits,
    required this.health,
    required this.finances,
    required this.custom,
  });

  final LifeCategory category;
  final XpEngine xp;
  final HabitsController habits;
  final HealthController health;
  final FinancesController finances;
  final CustomController custom;

  @override
  Widget build(BuildContext context) {
    if (category == LifeCategory.habits) {
      return SignalBuilder(
        signal: habits.habits,
        builder: (context, _, _) => Text(
          '${habits.completedToday}/${habits.totalToday} completed today',
        ),
      );
    }

    if (category == LifeCategory.health) {
      return SignalConsumer(
        signals: [health.todayFood, health.calorieTarget],
        builder: (context, _) => Text(
          '${health.caloriesToday}/${health.calorieTarget.value} kcal tracked',
        ),
      );
    }

    if (category == LifeCategory.finances) {
      return SignalConsumer(
        signals: [finances.monthTransactions, finances.currencySymbol],
        builder: (context, _) => Text(
          '${finances.monthNet >= 0 ? '+' : '-'}${finances.currencySymbol.value}${finances.monthNet.abs().round()} net',
        ),
      );
    }

    if (category == LifeCategory.custom) {
      return SignalConsumer(
        signals: [custom.activeQuests, custom.milestonesByQuest],
        builder: (context, _) =>
            Text('${custom.activeQuestCount} quests active'),
      );
    }

    return SignalBuilder(
      signal: xp.categoryXp,
      builder: (context, _, _) => Text('${xp.xpForCategory(category)} XP'),
    );
  }
}
