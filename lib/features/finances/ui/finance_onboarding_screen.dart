import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../../../shared/widgets/status_panel.dart';
import '../data/finance_currency_service.dart';
import '../domain/finance_framework.dart';
import '../state/finances_controller.dart';

/// The finance baseline: monthly income and current bank balance give the
/// recommended starting level. Opened from the Money screen's "Set your
/// baseline" card (never on its own); it can be left with Back or skipped.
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
    try {
      await _controller.completeOnboarding(income: income, balance: balance);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted) _leave();
  }

  Future<void> _skip() async {
    // Start at level 1.
    await _controller.completeOnboarding(income: 0, balance: 0);
    if (mounted) _leave();
  }

  /// Returns to the screen that opened this page (normally Money). Falls
  /// back to `go` when it was opened directly, e.g. via a deep link.
  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.finances);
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
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final levels = _controller.allFinanceLevels;
    final frameworkName = _controller.frameworkName;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: _leave,
        ),
        titleSpacing: 0,
        title: Text(l10n.financeBaselineTitle, overflow: TextOverflow.ellipsis),
      ),
      body: ReadableListView(
        maxWidth: AppLayout.form,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          StatusPanel(
            accent: t.areaMoney,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (frameworkName.isNotEmpty) ...[
                  Row(
                    children: [
                      PixelIcon(PixelGlyph.coin, color: t.areaMoney, size: 16),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: HudLabel(frameworkName, color: t.areaMoney),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Text(l10n.financeOnboardingHeadline, style: text.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.financeOnboardingIntro,
                  style: text.bodyMedium!.copyWith(color: t.text2),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 16,
                        color: t.muted,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.financeOnboardingPrivacy,
                        style: text.bodySmall!.copyWith(color: t.muted),
                      ),
                    ),
                  ],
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
                child: GameTile(
                  state: GameTileState.active,
                  accent: t.reward,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    context.l10n.financeOnboardingCurrencyChanged,
                    style: text.bodySmall!.copyWith(color: t.text2),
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
              return GameTile(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.financeChooseCurrency,
                      style: text.labelLarge!.copyWith(color: t.text2),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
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
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final code in FinanceCurrencyService.featuredCodes)
                          AppChoiceChip(
                            label: code,
                            selected: selectedCurrency == code,
                            onSelected: () async {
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AmountField(
                      controller: _income,
                      label: context.l10n.financeMonthlyIncome,
                      hint: context.l10n.financeMonthlyIncomeHint,
                      prefix: currency,
                      onChanged: _recalcPreview,
                      validator: _validateAmount,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _AmountField(
                      controller: _balance,
                      label: context.l10n.financeBankBalance,
                      hint: context.l10n.financeBankBalanceHint,
                      prefix: currency,
                      onChanged: _recalcPreview,
                      validator: _validateAmount,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      context.l10n.financeOnboardingTargets(
                        _controller.format(
                          _controller.spendingBudget.value,
                          compact: true,
                        ),
                        _controller.format(
                          _controller.savingsGoal.value,
                          compact: true,
                        ),
                      ),
                      style: text.bodySmall!.copyWith(color: t.muted),
                    ),
                  ],
                );
              },
            ),
          ),
          if (_previewLevel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _LevelPreviewCard(info: levels[_previewLevel! - 1]),
          ],
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _saving ? null : _complete,
            child: _saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: t.muted,
                    ),
                  )
                : Text(l10n.financeOnboardingStart),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: _saving ? null : _skip,
            child: Text(
              l10n.financeOnboardingSkip,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefix,
    required this.onChanged,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String prefix;
  final VoidCallback onChanged;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
      ],
      style: context.textStyles.stat.copyWith(fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        hintText: hint,
      ),
      onChanged: (_) => onChanged(),
      validator: validator,
    );
  }
}

class _LevelPreviewCard extends StatelessWidget {
  const _LevelPreviewCard({required this.info});
  final FinanceLevelInfo info;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return GameTile(
      state: GameTileState.active,
      accent: t.areaMoney,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HudLabel(context.l10n.commonLevel(info.level), color: t.areaMoney),
          const SizedBox(height: AppSpacing.xs),
          Text(info.title, style: text.titleMedium),
          if (info.stage.isNotEmpty)
            Text(info.stage, style: text.bodySmall!.copyWith(color: t.text2)),
          if (info.objective.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              info.objective,
              style: text.bodyMedium!.copyWith(color: t.text2),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.financeOnboardingNextLevelsNote,
            style: text.bodySmall!.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

/// The five levels side by side; the recommended one is highlighted.
class _LevelMapStrip extends StatelessWidget {
  const _LevelMapStrip({required this.levels, required this.highlighted});

  final List<FinanceLevelInfo> levels;
  final int? highlighted;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    // Sized by its content (not a fixed height), so larger text never clips.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final info in levels) ...[
              if (info != levels.first) const SizedBox(width: AppSpacing.sm),
              _levelTile(context, t, text, info),
            ],
          ],
        ),
      ),
    );
  }

  Widget _levelTile(
    BuildContext context,
    AppTokens t,
    TextTheme text,
    FinanceLevelInfo info,
  ) {
    final active = highlighted == info.level;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      width: 170,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(GameTile.radius),
        color: active
            ? Color.alphaBlend(
                t.areaMoney.withValues(alpha: t.isNight ? 0.12 : 0.08),
                t.surface,
              )
            : t.surface,
        border: Border.all(
          color: active
              ? t.areaMoney.withValues(alpha: t.isNight ? 0.6 : 0.7)
              : t.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HudLabel(
            context.l10n.commonLevel(info.level),
            color: active ? t.areaMoney : null,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            info.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelLarge,
          ),
          const SizedBox(height: 2),
          Text(
            info.focus,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall!.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}
