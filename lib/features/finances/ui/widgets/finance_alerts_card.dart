import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../domain/finance_framework.dart';
import '../../state/finances_controller.dart';

/// This month's heads-ups as lifted tiles: categories near their cap (a
/// reward-gold edge) or over it, and spending above income (a danger edge).
class FinanceAlertsCard extends StatelessWidget {
  const FinanceAlertsCard({super.key, required this.controller});
  final FinancesController controller;

  /// The alert's text, or `null` for kinds that are no longer shown.
  String? _message(AppLocalizations l10n, FinanceAlert alert) {
    final category = alert.category?.title ?? '';
    String amount(num? inr) => inr == null
        ? ''
        : controller.format(controller.fromInr(inr), compact: true);
    final kind = alert.kind;
    if (kind == FinanceAlertKind.overCap) {
      return l10n.financeAlertOverCap(
        category,
        amount(alert.spentInr),
        amount(alert.capInr),
      );
    }
    if (kind == FinanceAlertKind.nearCap) {
      return l10n.financeAlertNearCap(
        category,
        amount(alert.spentInr),
        amount(alert.capInr),
      );
    }
    if (kind == FinanceAlertKind.spendingAboveIncome) {
      return l10n.financeAlertSpendingAboveIncome;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final rows = [
      for (final alert in controller.alerts.value)
        if (_message(l10n, alert) case final message?) (alert, message),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (alert, message)) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _AlertTile(
            icon:
                alert.category?.icon ??
                (alert.kind == FinanceAlertKind.nearCap
                    ? Icons.info_outline_rounded
                    : Icons.warning_amber_rounded),
            color: alert.kind == FinanceAlertKind.nearCap ? t.reward : t.danger,
            message: message,
            style: text.bodySmall!.copyWith(color: t.text),
          ),
        ],
      ],
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.icon,
    required this.color,
    required this.message,
    required this.style,
  });

  final IconData icon;
  final Color color;
  final String message;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return GameTile(
      state: GameTileState.active,
      accent: color,
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 14, 10),
      child: Row(
        children: [
          AreaIconTile.icon(icon: icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: style)),
        ],
      ),
    );
  }
}
