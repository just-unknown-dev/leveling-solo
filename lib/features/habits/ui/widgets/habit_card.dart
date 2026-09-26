import 'package:flutter/material.dart';

import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/habit.dart';
import '../habit_labels.dart';

/// A single habit row: name, level, schedule, streak and today's check-off.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.stats,
    required this.onComplete,
    required this.onTap,
  });

  final Habit habit;
  final HabitStats stats;
  final VoidCallback onComplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = stats.doneToday;
    final nudge = stats.shouldNudge || stats.shouldSuggestDropLevel;
    final streak = stats.unit == PeriodUnit.week
        ? l10n.habitsStreakWeeks(stats.currentStreak)
        : l10n.habitsStreakDays(stats.currentStreak);
    return GlassCard(
      onTap: onTap,
      borderColor: done
          ? AppColors.success.withValues(alpha: 0.5)
          : habit.category.color.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: habit.category.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  habit.category.icon,
                  color: habit.category.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.habitsCardSubtitle(
                        habit.level,
                        habit.levelInfo.title,
                        scheduleLabel(habit.schedule),
                      ),
                      style: TextStyle(
                        color: habit.category.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _CompleteButton(done: done, onTap: done ? null : onComplete),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: AppColors.warning,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                stats.isScheduledToday
                    ? streak
                    : l10n.habitsStreakRestDay(streak),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              if (stats.canLevelUp)
                _Badge(
                  label: l10n.habitsReadyToLevelUp,
                  color: AppColors.secondary,
                  icon: Icons.arrow_upward_rounded,
                ),
            ],
          ),
          if (nudge) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      stats.shouldSuggestDropLevel
                          ? l10n.habitsNudgeMissedTwice
                          : l10n.habitsNudgeMissedOnce,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompleteButton extends StatelessWidget {
  const _CompleteButton({required this.done, this.onTap});
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? AppColors.success : Colors.transparent,
          border: Border.all(
            color: done ? AppColors.success : AppColors.textMuted,
            width: 2,
          ),
        ),
        child: Icon(
          Icons.check_rounded,
          color: done ? Colors.white : AppColors.textMuted,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
