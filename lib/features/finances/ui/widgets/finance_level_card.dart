import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/game/haptics_service.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../../../shared/widgets/pixel_art.dart';
import '../../domain/finance_framework.dart';
import '../../state/finances_controller.dart';

/// The user's stage on the 5-level money path: what it focuses on, tips,
/// what the next level needs, and advice on cards, loans and spending.
class FinanceLevelCard extends StatelessWidget {
  const FinanceLevelCard({super.key, required this.controller});
  final FinancesController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final info = controller.financeLevelInfo;
    final level = controller.financeLevel.value;
    final status = controller.levelUpStatus.value;

    return GameTile(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AreaIconTile(glyph: PixelGlyph.flag, color: t.areaMoney),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: HudLabel(
                            l10n.financeMoneyPathLabel,
                            color: t.areaMoney,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        HudLabel(l10n.commonLevel(level), color: t.areaMoney),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(info.title, style: text.titleMedium),
                  ],
                ),
              ),
            ],
          ),
          if (info.stage.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(info.stage, style: text.bodySmall!.copyWith(color: t.text2)),
          ],
          if (info.focus.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(info.focus, style: text.bodyMedium!.copyWith(color: t.text2)),
          ],
          if (info.tips.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _Tips(info.tips),
          ],
          if (status != null && status.criteria != null) ...[
            const SizedBox(height: AppSpacing.md),
            _NextLevelChecklist(controller: controller, status: status),
          ],
          if (info.creditActions.isNotEmpty || info.debitActions.isNotEmpty)
            _LevelGuide(info: info),
        ],
      ),
    );
  }
}

/// The level's tips in an inset tile, each after a small pixel arrow.
class _Tips extends StatelessWidget {
  const _Tips(this.tips);
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: t.raised,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HudLabel(context.l10n.financeTipsLabel, color: t.areaMoney),
          const SizedBox(height: AppSpacing.sm),
          for (final tip in tips) _Bullet(tip, marker: t.areaMoney),
        ],
      ),
    );
  }
}

/// A quiet line after a pixel arrow (tips are advice, not ticks).
class _Bullet extends StatelessWidget {
  const _Bullet(this.text, {this.marker});
  final String text;

  /// The arrow's colour; defaults to muted.
  final Color? marker;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(color: t.text2);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // Centres the 8 px arrow on the first line of text.
            padding: const EdgeInsets.only(top: 5),
            child: PixelIcon(
              PixelGlyph.arrow,
              color: marker ?? t.muted,
              size: 8,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

/// What the next level needs, checked against the latest complete month.
class _NextLevelChecklist extends StatelessWidget {
  const _NextLevelChecklist({required this.controller, required this.status});

  final FinancesController controller;
  final FinanceLevelUpStatus status;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final criteria = status.criteria!;
    final latest = status.window.isEmpty ? null : status.window.last;
    final minSavings = controller.format(
      controller.fromInr(criteria.minMonthlySavingsInr),
      compact: true,
    );
    final rows = <(String, bool?)>[
      (
        l10n.financeCriteriaLoggingDays(criteria.minLoggingDays),
        latest?.loggingOk,
      ),
      (
        l10n.financeCriteriaSavingsRate(
          (criteria.minSavingsRate * 100).round(),
        ),
        latest?.savingsRateOk,
      ),
      (l10n.financeCriteriaMinSavings(minSavings), latest?.savingsAmountOk),
      if (criteria.requireCapsRespected)
        (l10n.financeCriteriaCaps, latest?.capsOk),
      if (criteria.requireSavingsTransfer)
        (l10n.financeCriteriaTransfer, latest?.transferOk),
      if (criteria.requirePassiveIncomeCoversEssentials)
        (
          l10n.financeCriteriaPassiveIncome,
          latest == null ? null : status.passiveIncomeOk,
        ),
    ];
    final today = controller.today;
    final nextMonth = DateFormat.MMMM().format(
      today.yearMonth.next.firstDay.toDateTime(),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: t.raised,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.financeNextLevelHeading(status.level + 1, criteria.months),
            style: text.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (label, ok) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      ok == null
                          ? Icons.radio_button_unchecked_rounded
                          : ok
                          ? Icons.check_circle_rounded
                          : Icons.remove_circle_outline_rounded,
                      size: 16,
                      color: ok == null
                          ? t.muted
                          : ok
                          ? t.positive
                          : t.danger,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: text.bodySmall!.copyWith(color: t.text2),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            latest == null
                ? l10n.financeFirstMonthPending(nextMonth)
                : l10n.financeQualifyingMonths(
                    status.qualifyingMonthsInRow,
                    criteria.months,
                    DateFormat.yMMMM().format(
                      latest.summary.month.firstDay.toDateTime(),
                    ),
                  ),
            style: text.labelMedium!.copyWith(color: t.muted),
          ),
          if (status.eligible) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              style: AreaButtons.filled(context, context.tokens.areaMoney),
              onPressed: () async {
                await controller.claimLevelUp();
                JustDi.get<HapticsService>().medium();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.l10n.financeLevelUpSnack(
                          controller.financeLevel.value,
                        ),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(l10n.financeClaimLevel(status.level + 1)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Advice on cards and loans, and on everyday spending, collapsed by default.
class _LevelGuide extends StatelessWidget {
  const _LevelGuide({required this.info});
  final FinanceLevelInfo info;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.xs),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: t.text2,
        collapsedIconColor: t.text2,
        title: Text(
          l10n.financeLevelGuideTitle,
          style: Theme.of(
            context,
          ).textTheme.labelLarge!.copyWith(color: t.text2),
        ),
        children: [
          if (info.creditActions.isNotEmpty)
            _GuideSection(
              icon: Icons.credit_card_rounded,
              label: l10n.financeCardsLoansStatus(info.creditStatus),
              actions: info.creditActions,
            ),
          if (info.creditActions.isNotEmpty && info.debitActions.isNotEmpty)
            const SizedBox(height: AppSpacing.md),
          if (info.debitActions.isNotEmpty)
            _GuideSection(
              icon: Icons.account_balance_wallet_outlined,
              label: l10n.financeEverydaySpendingStatus(info.debitStatus),
              actions: info.debitActions,
            ),
        ],
      ),
    );
  }
}

class _GuideSection extends StatelessWidget {
  const _GuideSection({
    required this.icon,
    required this.label,
    required this.actions,
  });

  final IconData icon;
  final String label;
  final List<String> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: t.areaMoney),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.labelLarge),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final action in actions) _Bullet(action),
      ],
    );
  }
}
