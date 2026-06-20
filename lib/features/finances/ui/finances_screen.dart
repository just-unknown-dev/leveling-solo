import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_solo/shared/widgets/custom_app_bar.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/money_transaction.dart';
import '../domain/finance_framework.dart';
import '../state/finances_controller.dart';

/// Formats an amount with the user's chosen currency [symbol].
String formatMoney(double amount, String symbol) {
  final formatter = NumberFormat('#,##0.##');
  return '$symbol${formatter.format(amount)}';
}

/// Finances home: monthly income/expense summary against budget and savings
/// targets, a category breakdown chart, the 4-level money path and recents.
class FinancesScreen extends StatefulWidget {
  const FinancesScreen({super.key});

  @override
  State<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends State<FinancesScreen> {
  final FinancesController _controller = JustDi.get<FinancesController>();
  String? _selectedTag;
  bool _filterResetScheduled = false;
  bool _staleFilterHintShown = false;

  @override
  void initState() {
    super.initState();
    _controller.load();
    _loadSavedTagFilter();
    // Redirect to onboarding the first time Finances is opened.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.onboardingDone.value && mounted) {
        context.push('/finances/onboarding');
      }
    });
  }

  Future<void> _loadSavedTagFilter() async {
    final saved = await _controller.readExpenseTagFilter();
    if (!mounted) return;
    setState(() => _selectedTag = saved);
  }

  Future<void> _onTagChanged(String? tag) async {
    setState(() => _selectedTag = tag);
    await _controller.saveExpenseTagFilter(tag);
  }

  @override
  Widget build(BuildContext context) {
    final availableTags = _controller.monthExpenseTags();
    final selectedTag = _selectedTag;
    final hasStaleFilter =
        selectedTag != null &&
        selectedTag.isNotEmpty &&
        !availableTags.contains(selectedTag);

    if (hasStaleFilter && !_filterResetScheduled) {
      _filterResetScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        _filterResetScheduled = false;
        final current = _selectedTag;
        final stillStale =
            current != null &&
            current.isNotEmpty &&
            !_controller.monthExpenseTags().contains(current);
        if (!stillStale) return;
        await _onTagChanged(null);
        if (!mounted || _staleFilterHintShown) return;
        _staleFilterHintShown = true;
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Tag filter was cleared because it has no matches this month.',
            ),
          ),
        );
      });
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Finances',
        actions: [
          IconButton(
            tooltip: 'Budget & currency',
            onPressed: () => context.push('/finances/settings'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SignalConsumer(
        signals: [
          _controller.monthTransactions,
          _controller.recentTransactions,
          _controller.spendingBudget,
          _controller.savingsGoal,
          _controller.financeLevel,
          _controller.currencySymbol,
        ],
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _SummaryCard(controller: _controller),
            const SizedBox(height: AppSpacing.md),
            _BreakdownCard(
              controller: _controller,
              selectedTag: hasStaleFilter ? null : selectedTag,
              onTagChanged: _onTagChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            _TagInsightsCard(controller: _controller),
            const SizedBox(height: AppSpacing.xl),
            _LevelCard(controller: _controller),
            const SizedBox(height: AppSpacing.md),
            _RecentTransactions(
              controller: _controller,
              selectedTag: hasStaleFilter ? null : selectedTag,
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final symbol = controller.currencySymbol.value;
    final net = controller.monthNet;
    final netColor = net >= 0 ? AppColors.success : AppColors.danger;
    final month = DateFormat.MMMM().format(DateTime.now());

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
              Text(
                '$month net',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${net >= 0 ? '+' : '-'}${formatMoney(net.abs(), symbol)}',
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
                  label: 'Income',
                  amount: formatMoney(controller.monthIncome, symbol),
                  color: AppColors.success,
                ),
              ),
              Expanded(
                child: _MoneyStat(
                  label: 'Expenses',
                  amount: formatMoney(controller.monthExpense, symbol),
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _ProgressBar(
            label: 'Spending budget',
            value: formatMoney(controller.monthExpense, symbol),
            target: formatMoney(controller.spendingBudget.value, symbol),
            fraction: controller.budgetFraction,
            color: controller.budgetFraction >= 1
                ? AppColors.danger
                : AppColors.finances,
          ),
          const SizedBox(height: AppSpacing.md),
          _ProgressBar(
            label: 'Savings goal',
            value: formatMoney(
              controller.monthNet.clamp(0, double.infinity),
              symbol,
            ),
            target: formatMoney(controller.savingsGoal.value, symbol),
            fraction: controller.savingsFraction,
            color: AppColors.secondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.success,
                    textStyle: const TextStyle(color: Colors.white),
                  ),
                  onPressed: () => context.push('/finances/new?type=income'),
                  icon: const Icon(Icons.trending_up_rounded),
                  label: const Text('Add income'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    textStyle: const TextStyle(color: Colors.white),
                  ),
                  onPressed: () => context.push('/finances/new?type=expense'),
                  icon: const Icon(Icons.trending_down_rounded),
                  label: const Text('Add expense'),
                ),
              ),
            ],
          ),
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

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$value / $target',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 9,
            backgroundColor: AppColors.surfaceHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.controller,
    required this.selectedTag,
    required this.onTagChanged,
  });
  final FinancesController controller;
  final String? selectedTag;
  final ValueChanged<String?> onTagChanged;

  @override
  Widget build(BuildContext context) {
    final symbol = controller.currencySymbol.value;
    final breakdown = controller.expenseBreakdownFiltered(tag: selectedTag);
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    final tags = controller.monthExpenseTags();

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
                'Where it goes',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('All tags'),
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
          const SizedBox(height: AppSpacing.lg),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                'No expenses logged this month yet.',
                style: TextStyle(color: AppColors.textMuted),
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
                    amount: formatMoney(e.value, symbol),
                    percent: total <= 0 ? 0 : e.value / total,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _IncomeExpenseBar(
              income: controller.monthIncome,
              expense: controller.monthExpense,
            ),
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
          '$label · $amount (${(percent * 100).round()}%)',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}

class _TagInsightsCard extends StatelessWidget {
  const _TagInsightsCard({required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final symbol = controller.currencySymbol.value;
    final topTags = controller.topExpenseTags();
    if (topTags.isEmpty) {
      return const SizedBox.shrink();
    }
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
                'Top expense tags',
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
                    formatMoney(row.amount, symbol),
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

/// A compact two-segment bar comparing income vs expense for the month.
class _IncomeExpenseBar extends StatelessWidget {
  const _IncomeExpenseBar({required this.income, required this.expense});

  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final total = income + expense;
    final incomeFlex = total <= 0 ? 1 : (income * 1000).round();
    final expenseFlex = total <= 0 ? 1 : (expense * 1000).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Income vs expense',
          style: TextStyle(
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

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final info = controller.financeLevelInfo;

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
                  'Money path · Level ${controller.financeLevel.value}',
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
          const SizedBox(height: AppSpacing.xs),
          Text(
            info.levelUpRule,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: AppSpacing.lg),
          _CreditDebitSummary(info: info),
          if (controller.canLevelUpFinance) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () async {
                await controller.levelUpFinance();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Money level up! Now Level ${controller.financeLevel.value}.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(
                'Advance to Level ${controller.financeLevel.value + 1}',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions({
    required this.controller,
    required this.selectedTag,
  });
  final FinancesController controller;
  final String? selectedTag;

  @override
  Widget build(BuildContext context) {
    final symbol = controller.currencySymbol.value;
    final filterTag = selectedTag?.trim();
    final items = filterTag == null || filterTag.isEmpty
        ? controller.recentTransactions.value
        : controller.recentTransactions.value
              .where((t) => t.tags.contains(filterTag))
              .toList(growable: false);
    if (items.isEmpty) {
      return _MutedHint(
        filterTag == null || filterTag.isEmpty
            ? 'No transactions logged yet.'
            : 'No transactions found for tag "$filterTag".',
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
                    '${t.type == TransactionType.income ? '+' : '-'}${formatMoney(t.amount, symbol)}',
                    style: TextStyle(
                      color: t.type.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => controller.deleteTransaction(t),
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
    return '${t.category.title}$subText · ${t.date}$tagsText';
  }
}

class _MutedHint extends StatelessWidget {
  const _MutedHint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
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
          label: 'Credit — ${info.creditStatus}',
          actions: info.creditActions,
          color: const Color(0xFF4169E1),
        ),
        const SizedBox(height: AppSpacing.md),
        _ControlSection(
          icon: Icons.account_balance_wallet_rounded,
          label: 'Debit — ${info.debitStatus}',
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
                Icon(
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
