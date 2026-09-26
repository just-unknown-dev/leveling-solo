import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/undo_snackbar.dart';
import '../../data/money_transaction.dart';
import '../../domain/finance_framework.dart';
import '../../state/finances_controller.dart';
import 'finance_baseline_card.dart';

/// Transactions as tiles, each with its category's icon tile. Deleting one
/// is immediate, with Undo. With nothing logged yet, an invite tile opens
/// the editor.
class RecentTransactionsCard extends StatelessWidget {
  const RecentTransactionsCard({
    super.key,
    required this.controller,
    required this.transactions,
    required this.selectedTag,
  });
  final FinancesController controller;

  /// Recent entries, or the viewed month's when browsing an earlier month.
  final List<MoneyTransaction> transactions;
  final String? selectedTag;

  Future<void> _delete(BuildContext context, MoneyTransaction t) async {
    final message = context.l10n.financeTransactionDeleted(t.label);
    await controller.deleteTransaction(t);
    if (!context.mounted) return;
    showUndoSnackBar(
      context,
      message: message,
      onUndo: () => controller.restoreTransaction(t),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterTag = selectedTag?.trim();
    final items = filterTag == null || filterTag.isEmpty
        ? transactions
        : transactions
              .where((t) => t.tags.contains(filterTag))
              .toList(growable: false);
    if (items.isEmpty) {
      if (filterTag != null && filterTag.isNotEmpty) {
        return MutedHint(context.l10n.financeNoTransactionsForTag(filterTag));
      }
      return FinanceInviteTile(
        title: context.l10n.financeNoTransactions,
        action: context.l10n.financeAddExpense,
        onTap: () => context.push(
          Routes.transactionNew(kind: TransactionKind.expense.name),
        ),
      );
    }
    final shown = items.take(8).toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _TransactionTile(
            key: ValueKey(shown[i].uid),
            controller: controller,
            transaction: shown[i],
            onDelete: () => _delete(context, shown[i]),
          ),
        ],
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    super.key,
    required this.controller,
    required this.transaction,
    required this.onDelete,
  });

  final FinancesController controller;
  final MoneyTransaction transaction;
  final VoidCallback onDelete;

  String _metaText(MoneyTransaction t) {
    final tagsText = t.tags.isEmpty ? '' : ' · #${t.tags.join(' #')}';
    final sub = t.subcategory.trim();
    final subText = sub.isEmpty ? '' : ' · $sub';
    return '${t.category.title}$subText · '
        '${DateFormat.MMMd().format(t.date.toDateTime())}$tagsText';
  }

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final accent = t.category.colorIn(tokens);
    // Spending is the everyday case: plain text. Income and savings stand out.
    final amountColor = t.kind == TransactionKind.expense
        ? tokens.text
        : t.kind.colorIn(tokens);
    return GameTile(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 0, 6),
      child: Row(
        children: [
          AreaIconTile.icon(icon: t.category.icon, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  _metaText(t),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium!.copyWith(
                    color: tokens.muted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Very large amounts shrink rather than squeeze out the label.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 132),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${t.kind.sign}${controller.formatMoney(t.amount)}',
                maxLines: 1,
                style: context.textStyles.stat.copyWith(color: amountColor),
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.commonDelete,
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            color: tokens.muted,
            style: IconButton.styleFrom(minimumSize: const Size.square(44)),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
