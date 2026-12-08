import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_stars.dart';
import '../../../shared/widgets/split_columns.dart';
import '../state/finances_controller.dart';
import 'widgets/finance_alerts_card.dart';
import 'widgets/finance_baseline_card.dart';
import 'widgets/finance_breakdown_card.dart';
import 'widgets/finance_level_card.dart';
import 'widgets/finance_summary_card.dart';
import 'widgets/recent_transactions_card.dart';

/// Money home: the month's income / spending / savings against targets,
/// alerts, a category breakdown, the 5-level money path and recent entries.
///
/// Until the baseline (income and balance) is set, a card at the top offers
/// it; the baseline page never opens on its own.
class FinancesScreen extends StatefulWidget {
  const FinancesScreen({super.key});

  /// Side gutter, as on the other tabs.
  static const double gutter = 20;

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
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SignalConsumer(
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
            _controller.onboardingDone,
          ],
          builder: (context, _) {
            // A saved tag filter with no matches this month is ignored.
            final view = _controller.viewedMonthView.value;
            final tags = view.expenseTags();
            final tag = tags.contains(_selectedTag) ? _selectedTag : null;
            return LayoutBuilder(
              builder: (context, box) {
                const padding = EdgeInsets.fromLTRB(
                  FinancesScreen.gutter,
                  AppSpacing.sm,
                  FinancesScreen.gutter,
                  AppSpacing.xxl,
                );
                final header = PixelStars(
                  child: _Header(level: _controller.financeLevel.value),
                );
                final month = [
                  if (!_controller.onboardingDone.value) ...[
                    const FinanceBaselineCard(),
                    const SizedBox(height: AppSpacing.md),
                  ],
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
                ];
                final level = FinanceLevelCard(controller: _controller);
                final transactions = [
                  HudLabel(
                    l10n.financeTransactionsTitle,
                    color: context.tokens.areaMoney,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  RecentTransactionsCard(
                    controller: _controller,
                    transactions: _controller.viewingCurrentMonth
                        ? _controller.recentTransactions.value
                        : view.transactions,
                    selectedTag: tag,
                  ),
                ];
                // Wide windows: the month beside the money path and the
                // transactions.
                if (box.fitsTwoColumns(padding)) {
                  return ListView(
                    padding: box.centred(padding, AppLayout.wide),
                    children: [
                      header,
                      const SizedBox(height: AppSpacing.md),
                      SplitColumns(
                        start: month,
                        end: [
                          level,
                          const SizedBox(height: AppSpacing.xl),
                          ...transactions,
                        ],
                      ),
                    ],
                  );
                }
                return ListView(
                  padding: box.centred(padding),
                  children: [
                    header,
                    const SizedBox(height: AppSpacing.md),
                    ...month,
                    const SizedBox(height: AppSpacing.md),
                    level,
                    const SizedBox(height: AppSpacing.xl),
                    ...transactions,
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// "MONEY PATH · LEVEL 2" over "Money", with the budget button.
class _Header extends StatelessWidget {
  const _Header({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(
                  '${l10n.financeMoneyPathLabel} · ${l10n.commonLevel(level)}',
                  color: t.areaMoney,
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.navMoney,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          IconButton.outlined(
            tooltip: l10n.financeSettingsTitle,
            onPressed: () => context.push(Routes.financeSettings),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              foregroundColor: t.text2,
              backgroundColor: t.surface,
              side: BorderSide(color: t.line),
            ),
            icon: const Icon(Icons.tune_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
