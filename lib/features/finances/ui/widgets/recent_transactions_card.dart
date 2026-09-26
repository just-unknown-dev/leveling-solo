import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../data/money_transaction.dart';
import '../../domain/finance_framework.dart';
import '../../state/finances_controller.dart';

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

  Future<void> _confirmDelete(BuildContext context, MoneyTransaction t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.financeDeleteTransactionTitle),
        content: Text(
          context.l10n.financeDeleteTransactionBody(
            t.label,
            controller.formatMoney(t.amount),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.deleteTransaction(t);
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
      return MutedHint(
        filterTag == null || filterTag.isEmpty
            ? context.l10n.financeNoTransactions
            : context.l10n.financeNoTransactionsForTag(filterTag),
      );
    }
    return Column(
      children: [
        for (final t in items.take(8))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(t.category.icon, color: t.category.color),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.label,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _metaText(t),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${t.kind.sign}${controller.formatMoney(t.amount)}',
                    style: TextStyle(
                      color: t.kind.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.commonDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => _confirmDelete(context, t),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _metaText(MoneyTransaction t) {
    final tagsText = t.tags.isEmpty ? '' : ' · #${t.tags.join(' #')}';
    final sub = t.subcategory.trim();
    final subText = sub.isEmpty ? '' : ' · $sub';
    return '${t.category.title}$subText · ${DateFormat.MMMd().format(t.date.toDateTime())}$tagsText';
  }
}
