import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/habit.dart';

/// Completion history for the last [weeks] weeks: one column per week
/// (Monday at the top), today in the last column.
class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({
    super.key,
    required this.habit,
    required this.completions,
    required this.today,
    this.weeks = 15,
  });

  final Habit habit;
  final Set<LocalDate> completions;
  final LocalDate today;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final color = habit.category.color;
    final firstDay = today.weekStart.addDays(-7 * (weeks - 1));
    final done = completions
        .where((d) => !d.isBefore(firstDay) && !d.isAfter(today))
        .length;
    final l10n = context.l10n;
    final weekdayLetters = [
      for (var i = 0; i < 7; i++)
        DateFormat.E()
            .format(firstDay.addDays(i).toDateTime())
            .characters
            .first,
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.habitsHistoryTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.habitsHistorySummary(done, weeks),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 3.0;
              const labelWidth = 16.0;
              final cell = ((constraints.maxWidth - labelWidth) / weeks - gap)
                  .clamp(8.0, 22.0);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: labelWidth,
                    child: Column(
                      children: [
                        for (final letter in weekdayLetters)
                          SizedBox(
                            height: cell + gap,
                            child: Text(
                              letter,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  for (var week = 0; week < weeks; week++)
                    Padding(
                      padding: const EdgeInsets.only(right: gap),
                      child: Column(
                        children: [
                          for (var weekday = 0; weekday < 7; weekday++)
                            _cell(
                              firstDay.addDays(week * 7 + weekday),
                              cell,
                              gap,
                              color,
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            children: [
              _legend(color, l10n.habitsLegendDone),
              _legend(AppColors.surfaceHigh, l10n.habitsLegendNotDone),
              if (habit.schedule is WeekdaysSchedule)
                _legend(
                  Colors.transparent,
                  l10n.habitsLegendRestDay,
                  outlined: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(LocalDate date, double size, double gap, Color color) {
    final Color fill;
    var outlined = false;
    if (date.isAfter(today) || date.isBefore(habit.createdOn)) {
      fill = Colors.transparent;
    } else if (completions.contains(date)) {
      fill = color;
    } else if (habit.schedule.isScheduledOn(date)) {
      fill = AppColors.surfaceHigh;
    } else {
      fill = Colors.transparent;
      outlined = true;
    }
    return Container(
      width: size,
      height: size,
      margin: EdgeInsets.only(bottom: gap),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(3),
        border: outlined
            ? Border.all(color: AppColors.glassStroke)
            : date == today
            ? Border.all(color: AppColors.textSecondary)
            : null,
      ),
    );
  }

  Widget _legend(Color color, String label, {bool outlined = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            border: outlined ? Border.all(color: AppColors.glassStroke) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    );
  }
}
