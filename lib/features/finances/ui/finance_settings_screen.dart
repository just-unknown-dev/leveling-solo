import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../data/finance_currency_service.dart';
import '../state/finances_controller.dart';

/// Set the monthly spending budget, savings goal and display currency.
class FinanceSettingsScreen extends StatefulWidget {
  const FinanceSettingsScreen({super.key});

  @override
  State<FinanceSettingsScreen> createState() => _FinanceSettingsScreenState();
}

class _FinanceSettingsScreenState extends State<FinanceSettingsScreen> {
  final FinancesController _controller = JustDi.get<FinancesController>();

  late double _budget = _controller.spendingBudget.value;
  late double _savings = _controller.savingsGoal.value;
  late String _currency = _controller.currencyCode.value;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await _controller.setCurrency(_currency);
    await _controller.setTargets(budget: _budget, savings: _savings);
    if (mounted) context.pop();
  }

  Future<void> _useDeviceRegionCurrency() async {
    final code = await _controller.autoSelectCurrencyFromLocale();
    if (!mounted) return;
    if (code != null) setState(() => _currency = code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          code == null
              ? context.l10n.financeCurrencyDetectFailed
              : context.l10n.financeCurrencySetFromRegion(code),
        ),
      ),
    );
  }

  /// Slider bounds: fixed purchasing-power ranges shown in the currency.
  ({double max, double step}) _range(int maxInr) {
    final max = _controller.fromInr(maxInr);
    final raw = max / 100;
    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor());
    final step = [
      1,
      2,
      5,
      10,
    ].map((m) => m * magnitude).firstWhere((s) => s >= raw).toDouble();
    return (max: (max / step).ceil() * step, step: step);
  }

  @override
  Widget build(BuildContext context) {
    final budgetRange = _range(300000);
    final savingsRange = _range(150000);
    final symbol = _controller.currencySymbol;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.financeSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          TargetSlider(
            label: l10n.financeMonthlySpendingBudget,
            value: _budget,
            max: budgetRange.max,
            step: budgetRange.step,
            format: (v) => _controller.format(v, compact: true),
            color: AppColors.finances,
            onChanged: (v) => setState(() => _budget = v),
          ),
          const SizedBox(height: AppSpacing.xl),
          TargetSlider(
            label: l10n.financeMonthlySavingsGoal,
            value: _savings,
            max: savingsRange.max,
            step: savingsRange.step,
            format: (v) => _controller.format(v, compact: true),
            color: AppColors.secondary,
            onChanged: (v) => setState(() => _savings = v),
          ),
          if (_savings > _budget) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.financeSavingsAboveBudgetWarning,
              style: const TextStyle(color: AppColors.warning, fontSize: 12),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.financeCurrencyLabel(_currency, symbol),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.financeCurrencyChangeNote,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _useDeviceRegionCurrency,
              icon: const Icon(Icons.public_rounded, size: 16),
              label: Text(l10n.financeUseDeviceRegion),
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final code in FinanceCurrencyService.featuredCodes)
                ChoiceChip(
                  label: Text(code),
                  selected: _currency == code,
                  onSelected: (_) => setState(() => _currency = code),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
