import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/finance_framework.dart';
import '../../state/finance_month_view.dart';
import '../../state/finances_controller.dart';

/// The viewed month's income, spending and savings against targets, with
/// arrows to browse earlier months.
class FinanceSummaryCard extends StatelessWidget {
  const FinanceSummaryCard({
    super.key,
    required this.controller,
    required this.view,
  });
  final FinancesController controller;
  final FinanceMonthView view;

  @override
  Widget build(BuildContext context) {
    final net = view.net;
    final netColor = net >= 0 ? AppColors.success : AppColors.danger;
    final l10n = context.l10n;
    final month = DateFormat.yMMMM().format(view.month.firstDay.toDateTime());
    final budgetFraction = controller.budgetFractionOf(view);

    return GlassCard(
      gradient: LinearGradient(
        colors: [
          AppColors.finances.withValues(alpha: 0.22),
          Colors.transparent,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_rounded, color: AppColors.finances),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.financeSummaryTitle(month),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.financePreviousMonth,
                visualDensity: VisualDensity.compact,
                onPressed: controller.showPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: l10n.financeNextMonth,
                visualDensity: VisualDensity.compact,
                onPressed: controller.canShowNextMonth
                    ? controller.showNextMonth
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${net >= 0 ? '+' : '-'}${controller.format(net.abs())}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: netColor,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _MoneyStat(
                  label: l10n.financeStatIncome,
                  amount: controller.format(view.income),
                  color: AppColors.success,
                ),
              ),
              Expanded(
                child: _MoneyStat(
                  label: l10n.financeStatSpent,
                  amount: controller.format(view.expense),
                  color: AppColors.danger,
                ),
              ),
              Expanded(
                child: _MoneyStat(
                  label: l10n.financeStatSaved,
                  amount: controller.format(view.transfers),
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LabeledProgressBar(
            label: l10n.financeSpendingBudget,
            value: controller.format(view.expense, compact: true),
            target: controller.format(
              controller.spendingBudget.value,
              compact: true,
            ),
            fraction: budgetFraction,
            color: budgetFraction >= 1 ? AppColors.danger : AppColors.finances,
          ),
          const SizedBox(height: AppSpacing.md),
          LabeledProgressBar(
            label: l10n.financeSavingsGoal,
            value: controller.format(
              view.net.clamp(0, double.infinity),
              compact: true,
            ),
            target: controller.format(
              controller.savingsGoal.value,
              compact: true,
            ),
            fraction: controller.savingsFractionOf(view),
            color: AppColors.secondary,
          ),
          if (controller.viewingCurrentMonth) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (final kind in TransactionKind.values) ...[
                  if (kind != TransactionKind.values.first)
                    const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: kind.color,
                        foregroundColor: AppColors.onColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                      ),
                      onPressed: () =>
                          context.push('/finances/new?kind=${kind.name}'),
                      icon: Icon(kind.icon, size: 18),
                      label: Text(kind.title),
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              onPressed: controller.showCurrentMonth,
              icon: const Icon(Icons.today_rounded),
              label: Text(l10n.financeBackToThisMonth),
            ),
          ],
        ],
      ),
    );
  }
}

class _MoneyStat extends StatelessWidget {
  const _MoneyStat({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          amount,
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
