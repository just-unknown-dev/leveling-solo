import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../state/finances_controller.dart';
import 'widgets/finance_alerts_card.dart';
import 'widgets/finance_breakdown_card.dart';
import 'widgets/finance_level_card.dart';
import 'widgets/finance_summary_card.dart';
import 'widgets/recent_transactions_card.dart';

/// Finances home: the month's income / spending / savings against targets,
/// alerts, a category breakdown, the 5-level money path and recent entries.
class FinancesScreen extends StatefulWidget {
  const FinancesScreen({super.key});

  @override
  State<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends State<FinancesScreen> {
  final FinancesController _controller = JustDi.get<FinancesController>();
  String? _selectedTag;

  @override
  void initState() {
    super.initState();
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
    return Scaffold(
      appBar: CustomAppBar(
        title: context.l10n.financeTitle,
        actions: [
          IconButton(
            tooltip: context.l10n.financeSettingsTitle,
            onPressed: () => context.push('/finances/settings'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SignalConsumer(
        signals: [
          _controller.monthTransactions,
          _controller.recentTransactions,
          _controller.viewMonth,
          _controller.viewedTransactions,
          _controller.spendingBudget,
          _controller.savingsGoal,
          _controller.financeLevel,
          _controller.currencyCode,
          _controller.levelUpStatus,
          _controller.alerts,
        ],
        builder: (context, _) {
          // A saved tag filter with no matches this month is ignored.
          final view = _controller.viewedMonthView.value;
          final tags = view.expenseTags();
          final tag = tags.contains(_selectedTag) ? _selectedTag : null;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              FinanceSummaryCard(controller: _controller, view: view),
              if (_controller.alerts.value.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                FinanceAlertsCard(controller: _controller),
              ],
              const SizedBox(height: AppSpacing.md),
              FinanceBreakdownCard(
                controller: _controller,
                view: view,
                tags: tags,
                selectedTag: tag,
                onTagChanged: _onTagChanged,
              ),
              const SizedBox(height: AppSpacing.md),
              FinanceTagInsightsCard(controller: _controller, view: view),
              const SizedBox(height: AppSpacing.xl),
              FinanceLevelCard(controller: _controller),
              const SizedBox(height: AppSpacing.md),
              RecentTransactionsCard(
                controller: _controller,
                transactions: _controller.viewingCurrentMonth
                    ? _controller.recentTransactions.value
                    : view.transactions,
                selectedTag: tag,
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          );
        },
      ),
    );
  }
}
