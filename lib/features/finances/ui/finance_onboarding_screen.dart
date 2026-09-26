import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/finance_currency_service.dart';
import '../domain/finance_framework.dart';
import '../state/finances_controller.dart';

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

  String get _currency => _controller.currencyCode.value;

  /// Parses an amount field in the current currency (0 when empty/invalid).
  double _amountOf(TextEditingController field) =>
      Money.tryParse(field.text, _currency)?.major ?? 0;

  void _recalcPreview() {
    final income = _amountOf(_income);
    final balance = _amountOf(_balance);
    setState(() {
      _previewLevel = income > 0 || balance > 0
          ? _controller.recommendedStartLevel(income: income, balance: balance)
          : null;
    });
  }

  String? _validateAmount(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    return Money.tryParse(value!, _currency) == null
        ? context.l10n.financeEnterValidAmount
        : null;
  }

  Future<void> _complete() async {
    if (!_formKey.currentState!.validate()) return;
    final income = _amountOf(_income);
    final balance = _amountOf(_balance);
    setState(() => _saving = true);
    await _controller.completeOnboarding(income: income, balance: balance);
    if (mounted) _leave();
  }

  /// Returns to the screen that opened onboarding (normally Finances). Falls
  /// back to `go` when onboarding was opened directly, e.g. via a deep link.
  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/finances');
    }
  }

  Future<void> _useDeviceRegionCurrency() async {
    if (_detectingCurrency) return;
    setState(() => _detectingCurrency = true);
    final code = await _controller.autoSelectCurrencyFromLocale();
    if (!mounted) return;
    setState(() => _detectingCurrency = false);
    _recalcPreview();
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

  @override
  Widget build(BuildContext context) {
    final levels = _controller.allFinanceLevels;
    final frameworkName = _controller.frameworkName;
    final l10n = context.l10n;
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
                      Expanded(
                        child: Text(
                          l10n.financeOnboardingLabel,
                          style: const TextStyle(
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
                    l10n.financeOnboardingHeadline,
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
                  Text(
                    l10n.financeOnboardingIntro,
                    style: const TextStyle(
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
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: GlassCard(
                    child: Text(
                      context.l10n.financeOnboardingCurrencyChanged,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              },
            ),
            _LevelMapStrip(levels: levels, highlighted: _previewLevel),
            const SizedBox(height: AppSpacing.lg),
            SignalBuilder<String>(
              signal: _controller.currencyCode,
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
                          Expanded(
                            child: Text(
                              context.l10n.financeChooseCurrency,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _detectingCurrency
                                ? null
                                : _useDeviceRegionCurrency,
                            icon: _detectingCurrency
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.public_rounded, size: 16),
                            label: Text(context.l10n.financeUseDeviceRegion),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final code
                              in FinanceCurrencyService.featuredCodes)
                            ChoiceChip(
                              label: Text(code),
                              selected: selectedCurrency == code,
                              onSelected: (_) async {
                                await _controller.setCurrency(code);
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
                signal: _controller.currencyCode,
                builder: (context, _, _) {
                  final currency = '${_controller.currencySymbol} ';
                  return Column(
                    children: [
                      TextFormField(
                        controller: _income,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,\s]'),
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: context.l10n.financeMonthlyIncome,
                          prefixText: currency,
                          hintText: context.l10n.financeMonthlyIncomeHint,
                        ),
                        onChanged: (_) => _recalcPreview(),
                        validator: _validateAmount,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _balance,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.,\s]'),
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: context.l10n.financeBankBalance,
                          prefixText: currency,
                          hintText: context.l10n.financeBankBalanceHint,
                        ),
                        onChanged: (_) => _recalcPreview(),
                        validator: _validateAmount,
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
                  : Text(l10n.financeOnboardingStart),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: () async {
                // Skip onboarding — default to level 1.
                await _controller.completeOnboarding(income: 0, balance: 0);
                if (!context.mounted) return;
                _leave();
              },
              child: Text(l10n.financeOnboardingSkip),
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
    final info = JustDi.get<FinancesController>().allFinanceLevels[level - 1];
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
                  context.l10n.commonLevel(level),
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
            context.l10n.financeOnboardingNextLevelsNote,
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
                  context.l10n.commonLevel(info.level),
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
