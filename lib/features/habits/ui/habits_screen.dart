import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../data/habit.dart';
import '../state/habits_controller.dart';
import 'widgets/habit_card.dart';

/// Lists all active habits with today's check-off and the daily progress bar.
class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  late final HabitsController _controller = JustDi.get<HabitsController>();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/habits/new'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: SignalBuilder<List<Habit>>(
        signal: _controller.habits,
        builder: (context, habits, _) {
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
              _ProgressHeader(controller: _controller),
              const SizedBox(height: AppSpacing.lg),
              for (final habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: HabitCard(
                    habit: habit,
                    onComplete: () => _controller.completeToday(habit),
                    onTap: () => context.push('/habits/${habit.id}'),
                    nudge: _controller.needsNeverMissTwiceNudge(habit),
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
          "Today's momentum",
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
          '$done of $total habits completed',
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
              'Start with one too-easy-to-fail habit',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Scale it to under 2 minutes. Consistency beats intensity.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
