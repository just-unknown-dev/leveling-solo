import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/theme/app_layout.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/readable_list_view.dart';
import '../../data/user_foods_repository.dart';
import '../../domain/food/food_model.dart';
import '../../domain/health_framework.dart';
import '../../state/health_controller.dart';
import '../../state/meal_plan_controller.dart';
import '../../state/plate_draft.dart';
import '../widgets/health_widgets.dart';
import 'food_amount_sheet.dart';
import 'food_format.dart';
import 'food_widgets.dart';
import 'quick_add_sheet.dart';

/// A meal that was just logged, for the "Lunch logged" snack bar and its
/// Undo.
@immutable
class LoggedMeal {
  const LoggedMeal({
    required this.mealId,
    required this.mealType,
    required this.kcal,
  });

  final String mealId;
  final MealType mealType;
  final double kcal;
}

/// The plate before logging: its meal, each food with its amount, the
/// totals and where the day stands after it. Pops with a [LoggedMeal] once
/// logged, or with nothing to add more food.
///
/// [PlateReviewScreen.plan] reviews a meal being planned instead: where the
/// planned day stands with it, whether it repeats every week, and "Save to
/// plan", which pops with `true`.
class PlateReviewScreen extends StatefulWidget {
  /// Logging. With [fixedMeal] (a plate from the plan) the meal can't be
  /// changed here.
  const PlateReviewScreen({
    super.key,
    required this.draft,
    this.fixedMeal = false,
  }) : purpose = FoodPurpose.log,
       date = null;

  /// Planning the draft's meal on [date].
  const PlateReviewScreen.plan({
    super.key,
    required this.draft,
    required LocalDate this.date,
  }) : purpose = FoodPurpose.plan,
       fixedMeal = true;

  /// The plate, shared with the search screen that pushed this page.
  final PlateDraft draft;
  final FoodPurpose purpose;
  final bool fixedMeal;

  /// The date being planned ([FoodPurpose.plan] only).
  final LocalDate? date;

  @override
  State<PlateReviewScreen> createState() => _PlateReviewScreenState();
}

class _PlateReviewScreenState extends State<PlateReviewScreen> {
  final HealthController _health = JustDi.get<HealthController>();
  late final MealPlanController _mealPlan = JustDi.get<MealPlanController>();
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: _defaultName,
  );

  bool _saveMeal = false;
  bool _nameEdited = false;
  bool _busy = false;

  /// Where a planned meal goes: a meal already changed for just this day
  /// stays a change of that day; otherwise the weekly plan.
  late MealPlanScope _scope =
      _mealPlan.dayPlan(widget.date!).changed.contains(_draft.mealType.value)
      ? MealPlanScope.thisDay
      : MealPlanScope.everyWeek;

  PlateDraft get _draft => widget.draft;
  bool get _planning => widget.purpose == FoodPurpose.plan;

  String get _defaultName =>
      L10n.current.foodDefaultMealName(_draft.mealType.value.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pickMeal(MealType meal) {
    _draft.mealType.value = meal;
    // The suggested name follows the meal until the person edits it.
    if (!_nameEdited) _name.text = _defaultName;
  }

  Future<void> _editItem(PlateItem item) async {
    final sheet = item.isQuick
        ? showQuickAddSheet(context, item: item, mode: FoodSheetMode.editPlate)
        : showFoodAmountSheet(
            context,
            item: item,
            mode: FoodSheetMode.editPlate,
          );
    final result = await sheet;
    switch (result?.action) {
      case FoodSheetAction.save:
        _draft.replace(item, result!.item!);
      case FoodSheetAction.remove:
        _draft.remove(item);
      default:
        break;
    }
  }

  Future<void> _log() async {
    if (_busy || _draft.isEmpty) return;
    if (_saveMeal && !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final items = _draft.items.value;
      final meal = _draft.mealType.value;
      final kcal = _draft.totals.kcal;
      final mealId = await _health.logPlate(items, mealType: meal);
      if (_saveMeal) {
        try {
          await _health.saveMeal(_name.text.trim(), items, mealType: meal);
        } on ArgumentError catch (error, stack) {
          // Too big to keep as one saved meal. The meal itself is logged, so
          // the page still closes (logging again would log it twice).
          FlutterError.reportError(
            FlutterErrorDetails(exception: error, stack: stack),
          );
        }
      }
      if (!mounted) return;
      Navigator.of(context)
          .pop(LoggedMeal(mealId: mealId, mealType: meal, kcal: kcal));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Saves the plate as the planned meal and pops with `true`. Nothing is
  /// logged and nothing earns XP.
  Future<void> _saveToPlan() async {
    if (_busy || _draft.isEmpty) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    try {
      await _mealPlan.setMeal(
        widget.date!,
        _draft.mealType.value,
        _draft.items.value,
        _scope,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ArgumentError {
      _tell(l10n.foodPlanTooBig);
    } on StateError {
      _tell(l10n.foodPlanPastDay);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Everything planned on the day with this plate as the meal.
  Nutrients _plannedDayWith(Nutrients plate) {
    final day = _mealPlan.dayPlan(widget.date!);
    final meal = _draft.mealType.value;
    return Nutrients.sum([
          for (final MapEntry(:key, :value) in day.meals.entries)
            if (key != meal) value.totals,
        ]) +
        plate;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SignalConsumer(
      signals: [
        _draft.items,
        _draft.mealType,
        _health.todayFood,
        _health.calorieTarget,
        _health.fiberTarget,
        if (_planning) _mealPlan.revision,
      ],
      builder: (context, _) {
        final items = _draft.items.value;
        final totals = _draft.totals;
        final meal = _draft.mealType.value;
        final day = _planning
            ? _plannedDayWith(totals)
            : Nutrients(
                kcal: _health.caloriesToday + totals.kcal,
                fiber: _health.fiberToday + totals.fiber,
              );
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: l10n.foodBackToSearch,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            title: Text(
              _planning ? l10n.foodPlanTitle(meal.name) : l10n.foodYourPlate,
            ),
          ),
          body: Form(
            key: _form,
            child: Column(
              children: [
                Expanded(
                  child: ReadableListView(
                    maxWidth: AppLayout.form,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    children: [
                      if (!widget.fixedMeal) ...[
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final m in MealType.values)
                              HealthChoiceChip(
                                label: m.title,
                                icon: m.icon,
                                selected: meal == m,
                                onSelected: () => _pickMeal(m),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (items.isEmpty)
                        MutedHint(l10n.foodPlateEmpty)
                      else
                        _ItemsCard(
                          items: items,
                          onEdit: _editItem,
                          onRemove: _draft.remove,
                        ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: healthNumberColor(context.tokens),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.add_rounded),
                          label: Text(l10n.foodAddMore),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _TotalsCard(
                        totals: totals,
                        dayLabel: _planning
                            ? l10n.foodPlanForDay
                            : l10n.foodAfterThisMeal,
                        day: day,
                        kcalTarget: _health.calorieTarget.value,
                        fiberTarget: _health.fiberTarget.value,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_planning)
                        _scopeChoice(context)
                      else
                        _saveTile(context),
                    ],
                  ),
                ),
                // An empty plate can be neither logged nor planned.
                HealthBottomBar(
                  child: FilledButton(
                    style: AreaButtons.filled(
                      context,
                      context.tokens.areaHealth,
                    ),
                    onPressed: items.isEmpty || _busy
                        ? null
                        : (_planning ? _saveToPlan : _log),
                    child: Text(
                      _planning
                          ? l10n.foodPlanSave(l10n.foodCount(totals.kcal))
                          : l10n.foodLogMeal(l10n.foodCount(totals.kcal)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Planning: the weekly plan ("Every Monday") or this date only.
  Widget _scopeChoice(BuildContext context) {
    final l10n = context.l10n;
    final date = widget.date!.toDateTime();
    void pick(MealPlanScope scope) => setState(() => _scope = scope);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.foodPlanRepeat,
          style: Theme.of(context).textTheme.labelLarge!
              .copyWith(fontSize: 13, color: context.tokens.text2),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            HealthChoiceChip(
              label: l10n.foodPlanEveryWeekday(DateFormat.EEEE().format(date)),
              icon: Icons.repeat_rounded,
              selected: _scope == MealPlanScope.everyWeek,
              onSelected: () => pick(MealPlanScope.everyWeek),
            ),
            HealthChoiceChip(
              label: l10n.foodPlanOnlyDate(DateFormat.MMMEd().format(date)),
              icon: Icons.event_rounded,
              selected: _scope == MealPlanScope.thisDay,
              onSelected: () => pick(MealPlanScope.thisDay),
            ),
          ],
        ),
      ],
    );
  }

  /// "Save as my meal": a switch that reveals the name to save it under.
  Widget _saveTile(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    void toggle(bool on) => setState(() => _saveMeal = on);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: GameTile(
            state: GameTileState.invite,
            accent: t.areaHealth,
            onTap: () => toggle(!_saveMeal),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.foodSaveAsMeal,
                        style: text.titleSmall!.copyWith(color: t.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.foodSaveAsMealBody,
                        style: text.bodySmall!.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Switch(
                  value: _saveMeal,
                  onChanged: toggle,
                  activeTrackColor: t.areaHealth,
                ),
              ],
            ),
          ),
        ),
        if (_saveMeal) ...[
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _name,
            onChanged: (_) => _nameEdited = true,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                UserFoodsRepository.maxNameLength,
              ),
            ],
            decoration: InputDecoration(labelText: l10n.foodMealName),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.healthFoodNameRequired
                : null,
          ),
        ],
      ],
    );
  }
}

/// The foods on the plate, each with its amount button and a remove button.
class _ItemsCard extends StatelessWidget {
  const _ItemsCard({
    required this.items,
    required this.onEdit,
    required this.onRemove,
  });

  final List<PlateItem> items;
  final ValueChanged<PlateItem> onEdit;
  final ValueChanged<PlateItem> onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            _ItemRow(
              item: items[i],
              onEdit: () => onEdit(items[i]),
              onRemove: () => onRemove(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.onEdit,
    required this.onRemove,
  });

  final PlateItem item;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final kcal = l10n.foodKcal(item.nutrients.kcal);
    final String subtitle;
    if (item.isQuick) {
      subtitle = [
        kcal,
        l10n.foodProteinAmount(l10n.foodGrams(item.nutrients.protein)),
      ].join(' · ');
    } else if (item.unit.kind.isWeight) {
      subtitle = [l10n.foodItemAmount(item), kcal].join(' · ');
    } else {
      subtitle = [
        l10n.foodItemAmount(item),
        l10n.foodWeight(item.grams, liquid: isLiquid(item.food)),
        kcal,
      ].join(' · ');
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 2, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FoodName(
                  name: item.name,
                  food: item.food,
                  style: text.bodyMedium!.copyWith(
                    color: t.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: text.bodySmall!.copyWith(color: t.muted)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Semantics(
              container: true,
              label: l10n.foodChangeAmountOf(item.name),
              button: true,
              onTap: onEdit,
              excludeSemantics: true,
              child: OutlinedButton(
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: text.labelMedium,
                ),
                child: Text(
                  item.isQuick ? l10n.commonEdit : l10n.foodItemAmount(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.foodRemoveItem(item.name),
            onPressed: onRemove,
            color: t.muted,
            style: IconButton.styleFrom(minimumSize: const Size.square(44)),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// The plate's energy and nutrients, and where the day stands with it
/// ([day]: today's log after it, or everything planned that day) against
/// the calorie and fibre targets (never in alarm colours).
class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.totals,
    required this.dayLabel,
    required this.day,
    required this.kcalTarget,
    required this.fiberTarget,
  });

  final Nutrients totals;
  final String dayLabel;
  final Nutrients day;
  final int kcalTarget;
  final int fiberTarget;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final kcalAfter = day.kcal;
    final fiberAfter = day.fiber;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BigKcal(kcal: totals.kcal, caption: l10n.foodOnThisPlate),
            const SizedBox(height: AppSpacing.md),
            NutrientGrid(nutrients: totals),
            const SizedBox(height: AppSpacing.md),
            Divider(height: 1, thickness: 1, color: t.line),
            const SizedBox(height: AppSpacing.md),
            LabeledProgressBar(
              label: dayLabel,
              value: l10n.foodCount(kcalAfter),
              target: l10n.commonKcal(kcalTarget),
              fraction: kcalTarget <= 0 ? 0 : kcalAfter / kcalTarget,
              color: t.areaHealth,
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledProgressBar(
              label: l10n.foodFibre,
              value: l10n.foodGrams(fiberAfter),
              target: l10n.commonGrams(fiberTarget),
              fraction: fiberTarget <= 0 ? 0 : fiberAfter / fiberTarget,
              color: Color.lerp(t.areaHealth, t.surface, 0.35)!,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 14, color: t.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.foodEstimates,
                    style: Theme.of(context).textTheme.bodySmall!
                        .copyWith(color: t.muted),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
