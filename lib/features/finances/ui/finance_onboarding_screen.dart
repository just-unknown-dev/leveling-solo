import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../domain/finance_categories.dart';
import '../domain/finance_framework.dart';
import '../state/finances_controller.dart';

const List<String> _commonSymbols = [
  r'$',
  '€',
  '£',
  '₹',
  '¥',
  '₩',
  '₽',
  r'R$',
  'CHF',
  'kr',
];

/// One-time finance onboarding: collects monthly income + current bank balance,
/// computes the recommended starting level, and saves it.
class FinanceOnboardingScreen extends StatefulWidget {
  const FinanceOnboardingScreen({super.key});

  @override
  State<FinanceOnboardingScreen> createState() =>
      _FinanceOnboardingScreenState();
}

class _FinanceOnboardingScreenState extends State<FinanceOnboardingScreen> {
  final FinancesController _controller = JustDi.get<FinancesController>();
  final _formKey = GlobalKey<FormState>();
  final _income = TextEditingController();
  final _balance = TextEditingController();

  int? _previewLevel;
  bool _saving = false;
  bool _detectingCurrency = false;

  @override
  void dispose() {
    _income.dispose();
    _balance.dispose();
    super.dispose();
  }

  void _recalcPreview() {
    final income = double.tryParse(_income.text.trim()) ?? 0;
    final balance = double.tryParse(_balance.text.trim()) ?? 0;
    if (income > 0 || balance > 0) {
      setState(() {
        _previewLevel = calculateFinanceStartLevel(
          monthlyIncome: income,
          bankBalance: balance,
          currencyModifier: _controller.currentCurrencyModifier,
        );
      });
    } else {
      setState(() => _previewLevel = null);
    }
  }

  Future<void> _complete() async {
    if (!_formKey.currentState!.validate()) return;
    final income = double.tryParse(_income.text.trim()) ?? 0;
    final balance = double.tryParse(_balance.text.trim()) ?? 0;
    setState(() => _saving = true);
    await _controller.completeOnboarding(income: income, balance: balance);
    if (mounted) context.go('/finances');
  }

  Future<void> _useCurrentLocationCurrency() async {
    if (_detectingCurrency) return;
    setState(() => _detectingCurrency = true);
    final symbol = await _controller.autoSelectCurrencyFromLocation();
    if (!mounted) return;
    setState(() => _detectingCurrency = false);
    _recalcPreview();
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
    final levels = _controller.allFinanceLevels;
    final frameworkName = _controller.frameworkName;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            96,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                gradient: LinearGradient(
                  colors: [
                    AppColors.finances.withValues(alpha: 0.24),
                    AppColors.secondary.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: AppColors.glassStroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.finances.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                        ),
                        child: const Icon(
                          Icons.savings_rounded,
                          color: AppColors.finances,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Expanded(
                        child: Text(
                          'Finance Onboarding',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Set your baseline in 60 seconds',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    frameworkName,
                    style: const TextStyle(
                      color: AppColors.finances,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Your starting level is computed with weighted scoring: '
                    '60% monthly income + 40% bank balance. This only sets '
                    'your initial lane, not your ceiling.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SignalBuilder<bool>(
              signal: _controller.onboardingLevelNeedsRecalc,
              builder: (context, needsRecalc, _) {
                if (!needsRecalc) return const SizedBox.shrink();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _controller.acknowledgeOnboardingCurrencyRecalcHint();
                });
                return const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: GlassCard(
                    child: Text(
                      'Currency changed. Enter income and balance again to refresh your recommended starting level.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              },
            ),
            _LevelMapStrip(levels: levels, highlighted: _previewLevel),
            const SizedBox(height: AppSpacing.lg),
            SignalBuilder<String>(
              signal: _controller.currencySymbol,
              builder: (context, selectedCurrency, _) {
                return GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.currency_exchange_rounded,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Expanded(
                            child: Text(
                              'Choose your currency',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _detectingCurrency
                                ? null
                                : _useCurrentLocationCurrency,
                            icon: _detectingCurrency
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location_rounded,
                                    size: 16,
                                  ),
                            label: const Text('Use current location'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final s in _commonSymbols)
                            ChoiceChip(
                              label: Text(s),
                              selected: selectedCurrency == s,
                              onSelected: (_) async {
                                await _controller.setCurrencySymbol(s);
                                _recalcPreview();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Form(
              key: _formKey,
              child: SignalBuilder<String>(
                signal: _controller.currencySymbol,
                builder: (context, currency, _) {
                  return Column(
                    children: [
                      TextFormField(
                        controller: _income,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Monthly income',
                          prefixText: currency,
                          hintText: 'e.g. 3500',
                        ),
                        onChanged: (_) => _recalcPreview(),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) return 'Enter a valid amount';
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _balance,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Current bank balance',
                          prefixText: currency,
                          hintText: 'e.g. 1200',
                        ),
                        onChanged: (_) => _recalcPreview(),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) return 'Enter a valid amount';
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            if (_previewLevel != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _LevelPreviewCard(level: _previewLevel!),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _complete,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Start my financial journey'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: () async {
                // Skip onboarding — default to level 1.
                await _controller.completeOnboarding(income: 0, balance: 0);
                if (!context.mounted) return;
                context.go('/finances');
              },
              child: const Text('Skip for now (start at level 1)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelPreviewCard extends StatelessWidget {
  const _LevelPreviewCard({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    final info = FinanceFramework.forLevel(level);
    return GlassCard(
      borderColor: AppColors.finances.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.finances.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  'Level $level',
                  style: const TextStyle(
                    color: AppColors.finances,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  info.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            info.stage,
            style: const TextStyle(
              color: AppColors.finances,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            info.objective,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Level-up rule: ${info.levelUpRule}',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelMapStrip extends StatelessWidget {
  const _LevelMapStrip({required this.levels, required this.highlighted});

  final List<FinanceLevelInfo> levels;
  final int? highlighted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: levels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final info = levels[index];
          final active = highlighted != null && highlighted == info.level;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 170,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              color: active
                  ? AppColors.finances.withValues(alpha: 0.16)
                  : AppColors.surfaceHigh.withValues(alpha: 0.45),
              border: Border.all(
                color: active
                    ? AppColors.finances
                    : AppColors.glassStroke.withValues(alpha: 0.8),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${info.level}',
                  style: TextStyle(
                    color: active
                        ? AppColors.finances
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  info.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  info.focus,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
