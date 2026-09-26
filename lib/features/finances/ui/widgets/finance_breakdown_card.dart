import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_choice_chip.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../../../shared/widgets/xp_bar.dart';
import '../../domain/finance_framework.dart';
import '../../state/finance_month_view.dart';
import '../../state/finances_controller.dart';

/// Where the month's spending went, by category, optionally for one tag.
class FinanceBreakdownCard extends StatelessWidget {
  const FinanceBreakdownCard({
    super.key,
    required this.controller,
    required this.tags,
    required this.view,
    required this.selectedTag,
    required this.onTagChanged,
  });
  final FinancesController controller;
  final FinanceMonthView view;
  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onTagChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final breakdown = view.expenseBreakdown(tag: selectedTag);
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    final l10n = context.l10n;

    return GameTile(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HudLabel(l10n.financeBreakdownTitle, color: t.areaMoney),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppChoiceChip(
                  label: l10n.financeAllTags,
                  selected: selectedTag == null,
                  onSelected: () => onTagChanged(null),
                ),
                for (final tag in tags)
                  AppChoiceChip(
                    label: tag,
                    selected: selectedTag == tag,
                    onSelected: () => onTagChanged(tag),
                  ),
              ],
            ),
          ],
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                l10n.financeNoSpendingThisMonth,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: t.muted),
              ),
            )
          else ...[
            const SizedBox(height: AppSpacing.lg),
            ExcludeSemantics(
              child: SizedBox(
                height: 160,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 44,
                    sections: [
                      for (final e in entries)
                        PieChartSectionData(
                          value: e.value,
                          color: e.key.colorIn(t),
                          radius: 28,
                          showTitle: false,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                for (final e in entries)
                  _LegendDot(
                    color: e.key.colorIn(t),
                    label: e.key.title,
                    amount: controller.format(e.value, compact: true),
                    percent: total <= 0 ? 0 : e.value / total,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _IncomeExpenseBar(income: view.income, expense: view.expense),
          ],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.amount,
    required this.percent,
  });

  final Color color;
  final String label;
  final String amount;
  final double percent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            context.l10n.financeBreakdownLegend(
              label,
              amount,
              (percent * 100).round(),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// The spending tags that cost the most this month.
class FinanceTagInsightsCard extends StatelessWidget {
  const FinanceTagInsightsCard({
    super.key,
    required this.controller,
    required this.view,
  });
  final FinancesController controller;
  final FinanceMonthView view;

  @override
  Widget build(BuildContext context) {
    final topTags = view.topExpenseTags();
    if (topTags.isEmpty) return const SizedBox.shrink();
    final t = context.tokens;
    final highest = topTags.first.amount <= 0 ? 1 : topTags.first.amount;

    return GameTile(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HudLabel(context.l10n.financeTopSpendingTags, color: t.areaMoney),
          const SizedBox(height: AppSpacing.md),
          for (final row in topTags)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      '#${row.tag}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge!.copyWith(color: t.text2),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 3,
                    child: XpBar(
                      fraction: row.amount / highest,
                      height: 6,
                      color: TransactionKind.expense.colorIn(t),
                      semanticsLabel: '#${row.tag}',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    controller.format(row.amount, compact: true),
                    style: context.textStyles.stat.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A compact two-segment bar comparing income vs spending for the month.
class _IncomeExpenseBar extends StatelessWidget {
  const _IncomeExpenseBar({required this.income, required this.expense});

  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final total = income + expense;
    final incomeFlex = total <= 0 ? 1 : (income * 1000 / total).round() + 1;
    final expenseFlex = total <= 0 ? 1 : (expense * 1000 / total).round() + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.financeIncomeVsSpending,
          style: Theme.of(
            context,
          ).textTheme.labelMedium!.copyWith(color: t.text2),
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: incomeFlex,
                  child: ColoredBox(color: TransactionKind.income.colorIn(t)),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: expenseFlex,
                  child: ColoredBox(color: TransactionKind.expense.colorIn(t)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
