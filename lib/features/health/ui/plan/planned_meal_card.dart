import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../domain/meal_plan.dart';
import '../food/food_format.dart';
import '../food/food_widgets.dart';
import 'plan_format.dart';

/// A small uppercase tag in the health colour ("PLANNED", "TODAY").
class PlanTag extends StatelessWidget {
  const PlanTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: healthTint(t),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          text.toUpperCase(),
          semanticsLabel: text,
          maxLines: 1,
          style: context.textStyles.hud.copyWith(
            fontSize: 10,
            letterSpacing: 1.4,
            color: healthNumberColor(t),
          ),
        ),
      ),
    );
  }
}

/// "Changed for today": a quiet gold tag on a meal that differs from the
/// weekly plan on that date.
class ChangedTag extends StatelessWidget {
  const ChangedTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          t.reward.withValues(alpha: t.isNight ? 0.16 : 0.13),
          t.surface,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall!.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: t.reward,
          ),
        ),
      ),
    );
  }
}

/// Today's planned meal that is not logged yet, on Health: a dashed card
/// with the planned foods and their values.
///
/// Expanded (the next planned meal) it offers "Ate this" (log it as
/// planned) and "Change" (adjust it in Add food first); collapsed it is one
/// line that opens Add food with the meal on the plate.
class PlannedMealCard extends StatelessWidget {
  const PlannedMealCard({
    super.key,
    required this.meal,
    required this.expanded,
    required this.onAte,
    required this.onChange,
    this.busy = false,
  });

  final PlannedMeal meal;
  final bool expanded;

  /// While the meal is being logged "Ate this" is off (no double logs).
  final bool busy;
  final VoidCallback onAte;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return expanded ? _full(context) : _compact(context);
  }

  Widget _title(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PlanTag(l10n.planPlannedTag),
        Text(
          meal.mealType.title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall!.copyWith(fontSize: 15, color: t.text),
        ),
      ],
    );
  }

  Widget _full(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget fit(String label) =>
        FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1));
    return GameTile(
      state: GameTileState.invite,
      accent: t.areaHealth,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context),
          const SizedBox(height: 6),
          Text(
            l10n.planItemsSummary(meal.items),
            style: text.bodyMedium!.copyWith(fontSize: 14, color: t.text),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.foodTotals(meal.totals),
            style: text.bodySmall!.copyWith(fontSize: 12, color: t.text2),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: l10n.planLogMeal(meal.mealType.title),
                  button: true,
                  excludeSemantics: true,
                  onTap: busy ? null : onAte,
                  child: FilledButton.icon(
                    style: AreaButtons.filled(context, t.areaHealth).copyWith(
                      minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
                    ),
                    onPressed: busy ? null : onAte,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: fit(l10n.planAteThis),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: t.surface,
                  ),
                  onPressed: onChange,
                  child: fit(l10n.planChange),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _compact(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final line = [
      l10n.planItemsSummary(meal.items),
      l10n.foodKcal(meal.totals.kcal),
    ].join(' · ');
    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: l10n.planChange,
        child: GameTile(
          state: GameTileState.invite,
          accent: t.areaHealth,
          onTap: onChange,
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _title(context),
                    const SizedBox(height: 3),
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontSize: 12,
                        color: t.text2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, size: 20, color: t.muted),
            ],
          ),
        ),
      ),
    );
  }
}
