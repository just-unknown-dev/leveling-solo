import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../../../shared/widgets/pixel_art.dart';
import '../../../../shared/widgets/status_panel.dart';
import '../../../../shared/widgets/xp_bar.dart';
import '../../domain/finance_framework.dart';
import '../../state/finance_month_view.dart';
import '../../state/finances_controller.dart';

/// The viewed month's status: money not spent, income / spending / savings
/// and segmented HUD bars against the targets, with arrows to browse
/// earlier months. For the current month the logging buttons follow it.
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
    final t = context.tokens;
    final l10n = context.l10n;
    final net = view.net;
    final month = DateFormat.yMMMM().format(view.month.firstDay.toDateTime());
    final budgetFraction = controller.budgetFractionOf(view);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatusPanel(
          accent: t.areaMoney,
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PixelIcon(PixelGlyph.coin, color: t.areaMoney, size: 16),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: HudLabel(month, color: t.areaMoney)),
                  IconButton(
                    tooltip: l10n.financePreviousMonth,
                    onPressed: controller.showPreviousMonth,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  IconButton(
                    tooltip: l10n.financeNextMonth,
                    onPressed: controller.canShowNextMonth
                        ? controller.showNextMonth
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HudLabel(l10n.financeNotSpentLabel),
                    const SizedBox(height: AppSpacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        // No sign on zero: "+$0.00" reads oddly.
                        '${net > 0
                            ? '+'
                            : net < 0
                            ? '-'
                            : ''}${controller.format(net.abs())}',
                        maxLines: 1,
                        style: context.textStyles.statLarge.copyWith(
                          color: net >= 0 ? t.text : t.danger,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.line)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _MoneyStat(
                              label: l10n.financeStatIncome,
                              amount: controller.format(
                                view.income,
                                compact: true,
                              ),
                              color: TransactionKind.income.colorIn(t),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _MoneyStat(
                              label: l10n.financeStatSpent,
                              amount: controller.format(
                                view.expense,
                                compact: true,
                              ),
                              color: TransactionKind.expense.colorIn(t),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _MoneyStat(
                              label: l10n.financeStatSaved,
                              amount: controller.format(
                                view.transfers,
                                compact: true,
                              ),
                              color: TransactionKind.transfer.colorIn(t),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _TargetBar(
                      label: l10n.financeSpendingBudget,
                      value: controller.format(view.expense, compact: true),
                      target: controller.format(
                        controller.spendingBudget.value,
                        compact: true,
                      ),
                      fraction: budgetFraction,
                      color: budgetFraction >= 1 ? t.danger : t.areaMoney,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _TargetBar(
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
                      color: t.mana,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (controller.viewingCurrentMonth)
          const _LogButtons()
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: controller.showCurrentMonth,
              icon: const Icon(Icons.today_rounded),
              label: Text(l10n.financeBackToThisMonth),
            ),
          ),
      ],
    );
  }
}

/// Add an expense (the common case, primary) or income / savings.
class _LogButtons extends StatelessWidget {
  const _LogButtons();

  void _open(BuildContext context, TransactionKind kind) =>
      context.push(Routes.transactionNew(kind: kind.name));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final money = context.tokens.areaMoney;
    final outlined = AreaButtons.outlined(context, money).copyWith(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: AreaButtons.filled(context, money),
          onPressed: () => _open(context, TransactionKind.expense),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.financeAddExpense),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: outlined,
                onPressed: () => _open(context, TransactionKind.income),
                icon: Icon(TransactionKind.income.icon, size: 18),
                label: Text(l10n.financeAddIncome, textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                style: outlined,
                onPressed: () => _open(context, TransactionKind.transfer),
                icon: Icon(TransactionKind.transfer.icon, size: 18),
                label: Text(
                  l10n.financeAddSavings,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One figure in the stat row: a coloured pixel, a quiet label, the amount.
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
    final t = context.tokens;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium!.copyWith(color: t.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(amount, maxLines: 1, style: context.textStyles.stat),
          ),
        ],
      ),
    );
  }
}

/// A target's progress: its label, "value / target" (which shrinks rather
/// than overflow with large text or amounts) and a 10-segment HUD bar.
class _TargetBar extends StatelessWidget {
  const _TargetBar({
    required this.label,
    required this.value,
    required this.target,
    required this.fraction,
    required this.color,
  });

  final String label;
  final String value;
  final String target;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge!.copyWith(color: t.text2),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // Flush right; long amounts shrink instead of wrapping.
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  context.l10n.sharedValueOfTarget(value, target),
                  maxLines: 1,
                  style: context.textStyles.stat.copyWith(fontSize: 13),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        XpBar(
          fraction: fraction,
          height: 8,
          segments: 10,
          color: color,
          semanticsLabel: label,
        ),
      ],
    );
  }
}
