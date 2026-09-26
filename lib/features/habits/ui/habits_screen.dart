import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../state/habits_controller.dart';
import 'widgets/habit_card.dart';

/// Lists all active habits with today's check-off and the daily progress bar.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = JustDi.get<HabitsController>();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.habitsScreenTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/habits/new'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: Text(context.l10n.habitsNewHabitButton),
      ),
      // Stats are recomputed whenever habits or completions change.
      body: SignalBuilder<Map<String, HabitStats>>(
        signal: controller.stats,
        builder: (context, stats, _) {
          final habits = controller.habits.value;
          if (habits.isEmpty) {
            return const _EmptyState();
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              96,
            ),
            children: [
              _ProgressHeader(controller: controller),
              const SizedBox(height: AppSpacing.lg),
              for (final habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: HabitCard(
                    habit: habit,
                    stats: controller.statsFor(habit),
                    onComplete: () => controller.completeToday(habit),
                    onTap: () => context.push('/habits/${habit.uid}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.controller});
  final HabitsController controller;

  @override
  Widget build(BuildContext context) {
    final total = controller.totalToday;
    final done = controller.completedToday;
    final fraction = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.habitsTodaysMomentum,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            backgroundColor: AppColors.surfaceHigh,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.secondary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          context.l10n.habitsDueTodayProgress(done, total),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.bolt_rounded,
              size: 64,
              color: AppColors.primaryBright,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.l10n.habitsEmptyTitle,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.habitsEmptyBody,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
