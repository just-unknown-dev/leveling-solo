import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/habit.dart';

/// Completion history for the last [weeks] weeks: one column per week
/// (Monday at the top), today in the last column. Done days are filled
/// with the habit's category colour.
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
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final accent = habit.category.colorIn(t);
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
          Text(l10n.habitsHistoryTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.habitsHistorySummary(done, weeks),
            style: text.bodySmall!.copyWith(color: t.text2),
          ),
          const SizedBox(height: AppSpacing.md),
          // The summary above says it in words; the grid is visual only.
          ExcludeSemantics(
            child: LayoutBuilder(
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
                                style: text.labelSmall!.copyWith(
                                  fontSize: 10,
                                  color: t.muted,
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
                                t,
                                accent,
                                firstDay.addDays(week * 7 + weekday),
                                cell,
                                gap,
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                _legend(context, accent, l10n.habitsLegendDone),
                _legend(context, t.raised, l10n.habitsLegendNotDone),
                if (habit.schedule is WeekdaysSchedule)
                  _legend(
                    context,
                    Colors.transparent,
                    l10n.habitsLegendRestDay,
                    outlined: true,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(
    AppTokens t,
    Color accent,
    LocalDate date,
    double size,
    double gap,
  ) {
    final Color fill;
    var outlined = false;
    if (date.isAfter(today) || date.isBefore(habit.createdOn)) {
      fill = Colors.transparent;
    } else if (completions.contains(date)) {
      fill = accent;
    } else if (habit.schedule.isScheduledOn(date)) {
      fill = t.raised;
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
        borderRadius: BorderRadius.circular(2),
        border: outlined
            ? Border.all(color: t.line)
            : date == today
            ? Border.all(color: t.text2)
            : null,
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    Color color,
    String label, {
    bool outlined = false,
  }) {
    final t = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
            border: outlined ? Border.all(color: t.line) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall!.copyWith(color: t.muted),
        ),
      ],
    );
  }
}
