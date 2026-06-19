import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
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

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Finances'),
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
            _BreakdownCard(controller: _controller),
            const SizedBox(height: AppSpacing.xl),
            _LevelCard(controller: _controller),
            const SizedBox(height: AppSpacing.md),
            _RecentTransactions(controller: _controller),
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
          FilledButton.icon(
            onPressed: () => context.push('/finances/new'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add transaction'),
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
  const _BreakdownCard({required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final symbol = controller.currencySymbol.value;
    final breakdown = controller.expenseBreakdown;
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);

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
  const _RecentTransactions({required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final symbol = controller.currencySymbol.value;
    final items = controller.recentTransactions.value;
    if (items.isEmpty) {
      return const _MutedHint('No transactions logged yet.');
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
                          '${t.category.title} · ${t.date}',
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
