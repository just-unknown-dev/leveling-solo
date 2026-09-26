import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/finance_framework.dart';
import '../../state/finance_month_view.dart';
import '../../state/finances_controller.dart';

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
    final breakdown = view.expenseBreakdown(tag: selectedTag);
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    final l10n = context.l10n;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pie_chart_rounded, color: AppColors.finances),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.financeBreakdownTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: Text(l10n.financeAllTags),
                  selected: selectedTag == null,
                  onSelected: (_) => onTagChanged(null),
                ),
                for (final tag in tags)
                  ChoiceChip(
                    label: Text(tag),
                    selected: selectedTag == tag,
                    onSelected: (_) => onTagChanged(tag),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                l10n.financeNoSpendingThisMonth,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            )
          else ...[
            SizedBox(
              height: 160,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 44,
                  sections: [
                    for (final e in entries)
                      PieChartSectionData(
                        value: e.value,
                        color: e.key.color,
                        radius: 28,
                        showTitle: false,
                      ),
                  ],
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
                    color: e.key.color,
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
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          context.l10n.financeBreakdownLegend(
            label,
            amount,
            (percent * 100).round(),
          ),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}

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
    final highest = topTags.first.amount <= 0 ? 1 : topTags.first.amount;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tag_rounded, color: AppColors.secondary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                context.l10n.financeTopSpendingTags,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final row in topTags)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(
                      '#${row.tag}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: LinearProgressIndicator(
                        value: (row.amount / highest).clamp(0, 1).toDouble(),
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceHigh,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.secondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    controller.format(row.amount, compact: true),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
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

/// A compact two-segment bar comparing income vs spending for the month.
class _IncomeExpenseBar extends StatelessWidget {
  const _IncomeExpenseBar({required this.income, required this.expense});

  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final total = income + expense;
    final incomeFlex = total <= 0 ? 1 : (income * 1000 / total).round() + 1;
    final expenseFlex = total <= 0 ? 1 : (expense * 1000 / total).round() + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.financeIncomeVsSpending,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                Expanded(
                  flex: incomeFlex,
                  child: Container(color: AppColors.success),
                ),
                Expanded(
                  flex: expenseFlex,
                  child: Container(color: AppColors.danger),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
