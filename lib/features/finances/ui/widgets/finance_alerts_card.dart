import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../domain/finance_framework.dart';
import '../../state/finances_controller.dart';

class FinanceAlertsCard extends StatelessWidget {
  const FinanceAlertsCard({super.key, required this.controller});
  final FinancesController controller;

  String _message(AppLocalizations l10n, FinanceAlert alert) {
    final category = alert.category?.title ?? '';
    final spent = alert.spentInr == null
        ? ''
        : controller.format(controller.fromInr(alert.spentInr!), compact: true);
    final cap = alert.capInr == null
        ? ''
        : controller.format(controller.fromInr(alert.capInr!), compact: true);
    return switch (alert.kind) {
      FinanceAlertKind.overCap => l10n.financeAlertOverCap(
        category,
        spent,
        cap,
      ),
      FinanceAlertKind.nearCap => l10n.financeAlertNearCap(
        category,
        spent,
        cap,
      ),
      FinanceAlertKind.spendingAboveIncome =>
        l10n.financeAlertSpendingAboveIncome,
      FinanceAlertKind.lockedCategory => l10n.financeAlertLockedCategory(
        category,
        controller.minLevelFor(alert.category!),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: AppColors.warning.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final alert in controller.alerts.value)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    alert.kind == FinanceAlertKind.nearCap
                        ? Icons.info_outline_rounded
                        : Icons.warning_amber_rounded,
                    size: 18,
                    color: alert.kind == FinanceAlertKind.nearCap
                        ? AppColors.warning
                        : AppColors.danger,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _message(context.l10n, alert),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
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
