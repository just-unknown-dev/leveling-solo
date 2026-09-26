import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/finance_framework.dart';
import '../../state/finances_controller.dart';

class FinanceLevelCard extends StatelessWidget {
  const FinanceLevelCard({super.key, required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final info = controller.financeLevelInfo;
    final level = controller.financeLevel.value;
    final status = controller.levelUpStatus.value;

    return GlassCard(
      borderColor: AppColors.finances.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: AppColors.finances),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  context.l10n.financeLevelCardTitle(level),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            info.title,
            style: const TextStyle(
              color: AppColors.finances,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            info.focus,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            info.stage,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final tip in info.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.finances,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (status != null && status.criteria != null) ...[
            const SizedBox(height: AppSpacing.md),
            _NextLevelChecklist(controller: controller, status: status),
          ],
          const SizedBox(height: AppSpacing.lg),
          _CreditDebitSummary(info: info),
        ],
      ),
    );
  }
}

/// What the next level needs, checked against the latest complete month.
class _NextLevelChecklist extends StatelessWidget {
  const _NextLevelChecklist({required this.controller, required this.status});

  final FinancesController controller;
  final FinanceLevelUpStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final criteria = status.criteria!;
    final latest = status.window.isEmpty ? null : status.window.last;
    final minSavings = controller.format(
      controller.fromInr(criteria.minMonthlySavingsInr),
      compact: true,
    );
    final rows = <(String, bool?)>[
      (
        l10n.financeCriteriaLoggingDays(criteria.minLoggingDays),
        latest?.loggingOk,
      ),
      (
        l10n.financeCriteriaSavingsRate(
          (criteria.minSavingsRate * 100).round(),
        ),
        latest?.savingsRateOk,
      ),
      (l10n.financeCriteriaMinSavings(minSavings), latest?.savingsAmountOk),
      if (criteria.requireCapsRespected)
        (l10n.financeCriteriaCaps, latest?.capsOk),
      if (criteria.requireSavingsTransfer)
        (l10n.financeCriteriaTransfer, latest?.transferOk),
      if (criteria.requirePassiveIncomeCoversEssentials)
        (
          l10n.financeCriteriaPassiveIncome,
          latest == null ? null : status.passiveIncomeOk,
        ),
    ];
    final nextMonth = DateFormat.MMMM().format(
      DateTime(DateTime.now().year, DateTime.now().month + 1),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.finances.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.financeNextLevelHeading(status.level + 1, criteria.months),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (label, ok) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(
                    ok == null
                        ? Icons.radio_button_unchecked_rounded
                        : ok
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 16,
                    color: ok == null
                        ? AppColors.textMuted
                        : ok
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            latest == null
                ? l10n.financeFirstMonthPending(nextMonth)
                : l10n.financeQualifyingMonths(
                    status.qualifyingMonthsInRow,
                    criteria.months,
                    DateFormat.yMMMM().format(
                      DateTime(
                        latest.summary.month.year,
                        latest.summary.month.month,
                      ),
                    ),
                  ),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          if (status.eligible) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: () async {
                await controller.claimLevelUp();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.l10n.financeLevelUpSnack(
                          controller.financeLevel.value,
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(l10n.financeClaimLevel(status.level + 1)),
            ),
          ],
        ],
      ),
    );
  }
}

class _CreditDebitSummary extends StatelessWidget {
  const _CreditDebitSummary({required this.info});
  final FinanceLevelInfo info;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: AppSpacing.sm),
        _ControlSection(
          icon: Icons.credit_card_rounded,
          label: context.l10n.financeCreditStatus(info.creditStatus),
          actions: info.creditActions,
          color: AppColors.primaryBright,
        ),
        const SizedBox(height: AppSpacing.md),
        _ControlSection(
          icon: Icons.account_balance_wallet_rounded,
          label: context.l10n.financeDebitStatus(info.debitStatus),
          actions: info.debitActions,
          color: AppColors.finances,
        ),
      ],
    );
  }
}

class _ControlSection extends StatelessWidget {
  const _ControlSection({
    required this.icon,
    required this.label,
    required this.actions,
    required this.color,
  });

  final IconData icon;
  final String label;
  final List<String> actions;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final action in actions)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.arrow_right_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                Expanded(
                  child: Text(
                    action,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
