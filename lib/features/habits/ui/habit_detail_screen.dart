import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/habit.dart';
import '../domain/habit_framework.dart';
import '../state/habits_controller.dart';

/// Detail view for a single habit: level progress, streak stats, the framework
/// guidance and a level-up action.
class HabitDetailScreen extends StatelessWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final int habitId;

  @override
  Widget build(BuildContext context) {
    final controller = JustDi.get<HabitsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              final habit = _find(controller);
              if (habit != null) context.push('/habits/edit', extra: habit);
            },
          ),
        ],
      ),
      body: SignalBuilder<List<Habit>>(
        signal: controller.habits,
        builder: (context, habits, _) {
          final habit = habits.where((h) => h.id == habitId).firstOrNull;
          if (habit == null) {
            return const Center(child: Text('Habit not found'));
          }
          return _Body(habit: habit, controller: controller);
        },
      ),
    );
  }

  Habit? _find(HabitsController controller) =>
      controller.habits.value.where((h) => h.id == habitId).firstOrNull;
}

class _Body extends StatelessWidget {
  const _Body({required this.habit, required this.controller});
  final Habit habit;
  final HabitsController controller;

  @override
  Widget build(BuildContext context) {
    final levelInfo = habit.levelInfo;
    final progress = habit.daysRequiredForCurrentLevel == 0
        ? 0.0
        : (habit.levelProgressDays / habit.daysRequiredForCurrentLevel).clamp(
            0.0,
            1.0,
          );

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
                      'Level ${habit.level} · ${levelInfo.title}',
                      style: TextStyle(
                        color: habit.category.color,
                        fontWeight: FontWeight.w600,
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
                value: '${habit.currentStreak}',
                label: 'Current streak',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.emoji_events_rounded,
                color: AppColors.secondary,
                value: '${habit.longestStreak}',
                label: 'Longest streak',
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
                'Level progress',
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
                '${habit.levelProgressDays}/${habit.daysRequiredForCurrentLevel} qualifying days',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                levelInfo.levelUpRule,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
              if (habit.canLevelUp) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () async {
                    await controller.levelUp(habit);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Leveled up! New challenge unlocked.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.arrow_upward_rounded),
                  label: Text('Level up to Lv${habit.level + 1}'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _GuidanceCard(habit: habit),
        if (habit.ifThenFallback.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'If-Then fallback',
                  style: TextStyle(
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
        if (!habit.isCompletedToday)
          FilledButton.icon(
            onPressed: () => controller.completeToday(habit),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Complete for today'),
          )
        else
          const Center(
            child: Text(
              'Completed today ✓',
              style: TextStyle(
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
          label: const Text(
            'Archive habit',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      ],
    );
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
            'The level path',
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
