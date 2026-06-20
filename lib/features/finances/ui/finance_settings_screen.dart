import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../state/finances_controller.dart';

const List<String> _commonSymbols = [r'$', '€', '£', '₹', '¥', '₩', '₽', 'R\$'];

/// Set the monthly spending budget, savings goal and currency symbol.
class FinanceSettingsScreen extends StatefulWidget {
  const FinanceSettingsScreen({super.key});

  @override
  State<FinanceSettingsScreen> createState() => _FinanceSettingsScreenState();
}

class _FinanceSettingsScreenState extends State<FinanceSettingsScreen> {
  final FinancesController _controller = JustDi.get<FinancesController>();

  late double _budget = _controller.spendingBudget.value;
  late double _savings = _controller.savingsGoal.value;
  late String _symbol = _controller.currencySymbol.value;
  bool _detectingCurrency = false;

  Future<void> _save() async {
    await _controller.setTargets(budget: _budget, savings: _savings);
    await _controller.setCurrencySymbol(_symbol);
    if (mounted) context.pop();
  }

  Future<void> _useCurrentLocationCurrency() async {
    if (_detectingCurrency) return;
    setState(() => _detectingCurrency = true);
    final symbol = await _controller.autoSelectCurrencyFromLocation();
    if (!mounted) return;
    setState(() {
      _detectingCurrency = false;
      if (symbol != null) _symbol = symbol;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          symbol == null
              ? 'Could not detect local currency from location. Choose one below.'
              : 'Currency set to $symbol based on your current location.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget & currency')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _TargetSlider(
            label: 'Monthly spending budget',
            value: _budget,
            min: 500,
            max: 10000,
            step: 100,
            symbol: _symbol,
            color: AppColors.finances,
            onChanged: (v) => setState(() => _budget = v),
          ),
          const SizedBox(height: AppSpacing.xl),
          _TargetSlider(
            label: 'Monthly savings goal',
            value: _savings,
            min: 0,
            max: 5000,
            step: 50,
            symbol: _symbol,
            color: AppColors.secondary,
            onChanged: (v) => setState(() => _savings = v),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text(
            'Currency symbol',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _detectingCurrency
                  ? null
                  : _useCurrentLocationCurrency,
              icon: _detectingCurrency
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded, size: 16),
              label: const Text('Use current location'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final s in _commonSymbols)
                ChoiceChip(
                  label: Text(s),
                  selected: _symbol == s,
                  onSelected: (_) => setState(() => _symbol = s),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: _commonSymbols.contains(_symbol) ? '' : _symbol,
            maxLength: 3,
            decoration: const InputDecoration(
              labelText: 'Custom symbol',
              hintText: 'e.g. kr',
            ),
            onChanged: (v) =>
                setState(() => _symbol = v.trim().isEmpty ? r'$' : v.trim()),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}

class _TargetSlider extends StatelessWidget {
  const _TargetSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.symbol,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final String symbol;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final display = value.round();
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
              '$symbol$display',
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          label: '$symbol$display',
          activeColor: color,
          onChanged: (v) => onChanged((v / step).round() * step),
        ),
      ],
    );
  }
}
