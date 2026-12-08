import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_layout.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../../../shared/widgets/readable_list_view.dart';
import '../../../../shared/widgets/undo_snackbar.dart';
import '../../../../shared/widgets/xp_bar.dart';
import '../../domain/food/food_model.dart';
import '../../domain/health_framework.dart';
import '../../state/health_controller.dart';
import '../../state/meal_plan_controller.dart';
import '../food/food_format.dart';
import '../food/food_widgets.dart';
import 'copy_sheet.dart';
import 'plan_format.dart';
import 'planned_meal_card.dart';
import 'templates_sheet.dart';

/// The weekly meal plan: a week strip (Monday to Sunday), the selected
/// day's planned meals in eating order and what they add up to.
///
/// The plan repeats every week; any date can be changed on its own ("Changed
/// for today"). Tapping a meal plans it in Add food. Past days are read-only.
/// Nothing here logs food or earns XP.
class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key, this.initialDay});

  /// The day to open at; today when null.
  final LocalDate? initialDay;

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

enum _DayCommand { copy, templates, clear, reset }

class _MealPlanScreenState extends State<MealPlanScreen> {
  final MealPlanController _plan = JustDi.get<MealPlanController>();
  final HealthController _health = JustDi.get<HealthController>();

  late LocalDate _day = widget.initialDay ?? _plan.today.value;

  LocalDate get _today => _plan.today.value;
  bool get _past => _day.isBefore(_today);

  void _select(LocalDate day) => setState(() => _day = day);

  // --- Actions ---

  Future<void> _openMeal(MealType meal) async {
    if (_past) return;
    await context.push<bool>(Routes.planMeal(_day, meal.name));
  }

  /// Plans the next meal of today (from the empty state).
  Future<void> _planToday() async {
    final meal = MealType.forTime(JustDi.get<Clock>().now());
    setState(() => _day = _today);
    await context.push<bool>(Routes.planMeal(_today, meal.name));
  }

  Future<void> _copy({MealType? only}) async {
    final l10n = context.l10n;
    final day = _plan.dayPlan(_day);
    final empty = only == null ? day.isEmpty : !day.meals.containsKey(only);
    if (empty) {
      _tell(l10n.planCopyNothing);
      return;
    }
    final copied = await showCopySheet(context, from: _day, only: only);
    if (copied == null || copied == 0 || !mounted) return;
    _tell(l10n.planCopied(copied));
  }

  Future<void> _templates() async {
    final message = await showTemplatesSheet(context, week: IsoWeek.of(_day));
    if (message != null && mounted) _tell(message);
  }

  Future<void> _clearMeal(MealType meal, MealPlanScope scope) async {
    final l10n = context.l10n;
    try {
      final undo = await _plan.clearMeal(_day, meal, scope);
      if (!mounted) return;
      showUndoSnackBar(
        context,
        message: l10n.planMealCleared(meal.title),
        onUndo: undo,
      );
    } on StateError {
      _tell(l10n.foodPlanPastDay);
    }
  }

  Future<void> _clearDay() async {
    final l10n = context.l10n;
    final weekday = l10n.planWeekday(_day);
    final scope = await showDialog<MealPlanScope>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.planClearDayTitle(weekday)),
        content: Text(l10n.planClearDayBody(weekday)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(MealPlanScope.everyWeek),
            child: Text(l10n.foodPlanEveryWeekday(weekday)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(MealPlanScope.thisDay),
            child: Text(l10n.planClearOnlyThisDate),
          ),
        ],
      ),
    );
    if (scope == null || !mounted) return;
    try {
      final undo = await _plan.clearDay(_day, scope);
      if (!mounted) return;
      showUndoSnackBar(
        context,
        message: l10n.planDayCleared(weekday),
        onUndo: undo,
      );
    } on StateError {
      _tell(l10n.foodPlanPastDay);
    }
  }

  /// Drops the day's one-day changes (all, or just [meal]'s) so it follows
  /// the weekly plan again. Undo puts the changes back as they were.
  Future<void> _useWeekly({MealType? meal}) async {
    final l10n = context.l10n;
    final date = _day;
    final before = _plan.dayPlan(date);
    final types = meal == null ? before.changed : {meal};
    try {
      await _plan.resetDay(date, meal: meal);
    } on StateError {
      _tell(l10n.foodPlanPastDay);
      return;
    }
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: l10n.planBackToWeekly(l10n.planWeekday(date)),
      onUndo: () async {
        for (final type in types) {
          final planned = before.meals[type];
          if (planned == null) {
            await _plan.clearMeal(date, type, MealPlanScope.thisDay);
          } else {
            final items = await _plan.platesFor(planned);
            await _plan.setMeal(date, type, items, MealPlanScope.thisDay);
          }
        }
      },
    );
  }

  void _tell(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // --- Layout ---

  @override
  Widget build(BuildContext context) {
    return SignalConsumer(
      signals: [
        _plan.revision,
        _plan.today,
        _plan.templates,
        _health.calorieTarget,
        _health.fiberTarget,
      ],
      builder: (context, _) {
        final week = IsoWeek.of(_day);
        final days = _plan.weekPlan(week);
        final day = _plan.dayPlan(_day);
        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                // Wide windows keep the week at a readable width in the
                // middle, over the day's meals.
                const page = AppLayout.readable + 2 * AppSpacing.lg;
                Widget readable(Widget child) => box.maxWidth > page
                    ? Center(
                        child: SizedBox(width: page, child: child),
                      )
                    : child;
                return Column(
                  children: [
                    _header(context, day),
                    readable(
                      _WeekBar(
                        week: week,
                        onPrevious: () => _select(_day.addDays(-7)),
                        onNext: () => _select(_day.addDays(7)),
                      ),
                    ),
                    readable(
                      _WeekStrip(
                        days: days,
                        selected: _day,
                        today: _today,
                        onSelect: _select,
                      ),
                    ),
                    Expanded(child: _dayList(context, day)),
                    _Footer(
                      onCopy: day.isEmpty ? null : () => _copy(),
                      onTemplates: _templates,
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, DayPlan day) {
    final t = context.tokens;
    final l10n = context.l10n;
    final past = _past;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              foregroundColor: t.text,
            ),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Semantics(
              header: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.planTitle,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.titleLarge!
                      .copyWith(color: t.text),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton.outlined(
            tooltip: l10n.groceryTitle,
            onPressed: () => context.push(Routes.grocery()),
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              foregroundColor: t.text,
              backgroundColor: t.surface,
              side: BorderSide(color: t.line),
            ),
            icon: const Icon(Icons.shopping_basket_outlined, size: 20),
          ),
          PopupMenuButton<_DayCommand>(
            tooltip: l10n.planMoreOptions,
            icon: Icon(Icons.more_vert_rounded, color: t.text),
            style: IconButton.styleFrom(minimumSize: const Size.square(44)),
            onSelected: (command) => switch (command) {
              _DayCommand.copy => _copy(),
              _DayCommand.templates => _templates(),
              _DayCommand.clear => _clearDay(),
              _DayCommand.reset => _useWeekly(),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _DayCommand.copy,
                enabled: !day.isEmpty,
                child: Text(l10n.planCopyDay),
              ),
              PopupMenuItem(
                value: _DayCommand.templates,
                child: Text(l10n.planTemplates),
              ),
              if (!past && !day.isEmpty)
                PopupMenuItem(
                  value: _DayCommand.clear,
                  child: Text(l10n.planClearDay),
                ),
              if (!past && day.changed.isNotEmpty)
                PopupMenuItem(
                  value: _DayCommand.reset,
                  child: Text(l10n.planUseWeekly),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayList(BuildContext context, DayPlan day) {
    final l10n = context.l10n;
    final t = context.tokens;
    final past = _past;
    final isToday = _day == _today;
    final templates = _plan.templates.value;
    final children = <Widget>[
      _DayHeader(
        date: _day,
        isToday: isToday,
        onToday: isToday ? null : () => _select(_today),
      ),
      const SizedBox(height: AppSpacing.sm),
      if (past) ...[
        _PastNote(text: l10n.foodPlanPastDay),
        const SizedBox(height: AppSpacing.md),
      ],
      if (!_plan.hasPlan && !past) ...[
        _EmptyPlan(
          onStart: _planToday,
          onTemplates: templates.isEmpty ? null : _templates,
        ),
        const SizedBox(height: AppSpacing.md),
      ] else if (!day.isEmpty) ...[
        _DayTotals(
          totals: day.totals,
          kcalTarget: _health.calorieTarget.value,
          fiberTarget: _health.fiberTarget.value,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      for (final (i, type) in mealsInEatingOrder.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        _mealTile(context, day, type),
      ],
      if (!past) ...[
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.planRepeatsNote,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall!
              .copyWith(fontSize: 12, color: t.muted),
        ),
      ],
    ];
    return ReadableListView(
      key: const PageStorageKey('meal-plan-day'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        14,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: children,
    );
  }

  Widget _mealTile(BuildContext context, DayPlan day, MealType type) {
    final planned = day.meals[type];
    final changed = day.changed.contains(type);
    final changedLabel = !changed
        ? null
        : (_day == _today
              ? context.l10n.planChangedToday
              : context.l10n.planChangedThisDay);
    if (planned != null) {
      return _PlanMealCard(
        key: ValueKey('plan-${type.name}'),
        meal: planned,
        changedLabel: changedLabel,
        readOnly: _past,
        onOpen: () => _openMeal(type),
        onCommand: (command) => switch (command) {
          _MealCommand.edit => _openMeal(type),
          _MealCommand.copy => _copy(only: type),
          _MealCommand.reset => _useWeekly(meal: type),
          _MealCommand.clearDay => _clearMeal(type, MealPlanScope.thisDay),
          _MealCommand.clearWeek => _clearMeal(type, MealPlanScope.everyWeek),
        },
      );
    }
    return _EmptyMealTile(
      key: ValueKey('empty-${type.name}'),
      type: type,
      readOnly: _past,
      changedLabel: changedLabel,
      onOpen: () => _openMeal(type),
      onReset: changed && !_past ? () => _useWeekly(meal: type) : null,
    );
  }
}

/// The week's number and dates between the buttons to the weeks before and
/// after.
class _WeekBar extends StatelessWidget {
  const _WeekBar({
    required this.week,
    required this.onPrevious,
    required this.onNext,
  });

  final IsoWeek week;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final style = IconButton.styleFrom(
      minimumSize: const Size.square(44),
      foregroundColor: t.text2,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.planPreviousWeek,
            onPressed: onPrevious,
            style: style,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: HudLabel(
                  l10n.planWeekTitle(week),
                  color: healthNumberColor(t),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.planNextWeek,
            onPressed: onNext,
            style: style,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

/// Monday to Sunday: each day's short name and number, with a dot under
/// days that have something planned. The selected day is filled in; today
/// has an edge in the health colour. Each day is a full 1/7 of the row
/// (at least 44 px on a phone).
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final List<DayPlan> days;
  final LocalDate selected;
  final LocalDate today;
  final ValueChanged<LocalDate> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final day in days)
            Expanded(
              child: _DayCell(
                date: day.date,
                planned: !day.isEmpty,
                selected: day.date == selected,
                isToday: day.date == today,
                past: day.date.isBefore(today),
                onTap: () => onSelect(day.date),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.planned,
    required this.selected,
    required this.isToday,
    required this.past,
    required this.onTap,
  });

  final LocalDate date;
  final bool planned;
  final bool selected;
  final bool isToday;
  final bool past;
  final VoidCallback onTap;

  static const double radius = 14;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final at = date.toDateTime();
    final ink = selected ? t.onMana : (past ? t.muted : t.text);
    final ink2 = selected ? t.onMana : (past ? t.muted : t.text2);
    final Color fill;
    final Color edge;
    if (selected) {
      fill = t.areaHealth;
      edge = t.areaHealth;
    } else {
      fill = past ? Color.lerp(t.surface, t.bg, 0.45)! : t.surface;
      edge = isToday ? t.areaHealth : t.line;
    }
    final dot = selected ? t.onMana : healthNumberColor(t);
    return Semantics(
      button: true,
      selected: selected,
      label: DateFormat.MMMMEEEEd().format(at),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: edge,
                width: isToday && !selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat.E().format(at),
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      fontSize: 11,
                      color: ink2,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat.d().format(at),
                    maxLines: 1,
                    style: context.textStyles.stat.copyWith(
                      fontSize: 16,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: planned ? dot : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Monday, 28 September" with a TODAY tag, or a way back to today.
class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.date,
    required this.isToday,
    required this.onToday,
  });

  final LocalDate date;
  final bool isToday;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final onToday = this.onToday;
    return Row(
      children: [
        Flexible(
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  DateFormat.MMMMEEEEd().format(date.toDateTime()),
                  style: Theme.of(context).textTheme.titleMedium!
                      .copyWith(color: t.text, fontWeight: FontWeight.w600),
                ),
              ),
              if (isToday) PlanTag(l10n.commonToday),
            ],
          ),
        ),
        if (onToday != null) ...[
          const SizedBox(width: AppSpacing.sm),
          TextButton.icon(
            onPressed: onToday,
            style: TextButton.styleFrom(
              foregroundColor: healthNumberColor(t),
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            icon: const Icon(Icons.today_rounded, size: 18),
            label: Text(l10n.commonToday),
          ),
        ],
      ],
    );
  }
}

/// A calm line on past days: they can't be changed.
class _PastNote extends StatelessWidget {
  const _PastNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Icon(Icons.history_rounded, size: 16, color: t.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall!
                .copyWith(color: t.text2),
          ),
        ),
      ],
    );
  }
}

/// "Planned for the day": the day's planned calories and fibre against the
/// daily targets, over a bar of the calories. Never in alarm colours.
class _DayTotals extends StatelessWidget {
  const _DayTotals({
    required this.totals,
    required this.kcalTarget,
    required this.fiberTarget,
  });

  final Nutrients totals;
  final int kcalTarget;
  final int fiberTarget;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final values = l10n.planDayTotals(
      l10n.foodCount(totals.kcal),
      l10n.foodCount(kcalTarget),
      l10n.foodCount(totals.fiber),
      l10n.foodCount(fiberTarget),
    );
    return Semantics(
      label: '${l10n.foodPlanForDay}: $values',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            runSpacing: 2,
            children: [
              Text(
                l10n.foodPlanForDay,
                style: Theme.of(context).textTheme.bodySmall!
                    .copyWith(fontSize: 12, color: t.text2),
              ),
              Text(
                values,
                style: context.textStyles.stat.copyWith(
                  fontSize: 12,
                  color: t.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          XpBar(
            fraction: kcalTarget <= 0 ? 0 : totals.kcal / kcalTarget,
            height: 6,
            color: t.areaHealth,
          ),
        ],
      ),
    );
  }
}

/// No plan at all yet: what the plan is, in one line, and ways to start.
class _EmptyPlan extends StatelessWidget {
  const _EmptyPlan({required this.onStart, required this.onTemplates});

  final VoidCallback onStart;
  final VoidCallback? onTemplates;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final onTemplates = this.onTemplates;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AreaIconTile.icon(
                  icon: Icons.calendar_month_rounded,
                  color: t.areaHealth,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.planEmptyTitle,
                    style: text.titleSmall!.copyWith(color: t.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.planEmptyBody,
              style: text.bodySmall!.copyWith(color: t.text2),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              style: AreaButtons.filled(context, t.areaHealth),
              onPressed: onStart,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.planEmptyStart),
            ),
            if (onTemplates != null) ...[
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                style: AreaButtons.outlined(context, t.areaHealth),
                onPressed: onTemplates,
                child: Text(l10n.planEmptyTemplate),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.bookmark_border_rounded, size: 16, color: t.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.planEmptyMyMeals,
                    style: text.bodySmall!.copyWith(
                      fontSize: 12,
                      color: t.muted,
                    ),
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

enum _MealCommand { edit, copy, reset, clearDay, clearWeek }

/// A planned meal: its type, the foods ("Rajma · Jeera rice · 2 Roti"),
/// their values and a menu. Tapping it plans it again in Add food.
class _PlanMealCard extends StatelessWidget {
  const _PlanMealCard({
    super.key,
    required this.meal,
    required this.changedLabel,
    required this.readOnly,
    required this.onOpen,
    required this.onCommand,
  });

  final PlannedMeal meal;

  /// "Changed for today" when the meal is a one-day change.
  final String? changedLabel;
  final bool readOnly;
  final VoidCallback onOpen;
  final ValueChanged<_MealCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final type = meal.mealType;
    final weekday = l10n.planWeekday(meal.date);
    final changedLabel = this.changedLabel;
    return GameTile(
      // Past days read a step quieter: they can't be changed.
      state: readOnly ? GameTileState.done : GameTileState.plain,
      onTap: readOnly ? null : onOpen,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 0, 10),
      child: Row(
        children: [
          AreaIconTile.icon(icon: type.icon, color: t.areaHealth),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    HudLabel(type.title, color: t.text2),
                    if (changedLabel != null) ChangedTag(changedLabel),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.planItemsSummary(meal.items),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium!.copyWith(
                    fontSize: 15,
                    color: t.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.foodTotals(meal.totals),
                  style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
                ),
              ],
            ),
          ),
          PopupMenuButton<_MealCommand>(
            tooltip: l10n.foodOptionsFor(type.title),
            icon: Icon(Icons.more_vert_rounded, size: 20, color: t.muted),
            style: IconButton.styleFrom(minimumSize: const Size.square(44)),
            onSelected: onCommand,
            itemBuilder: (context) => [
              if (!readOnly)
                PopupMenuItem(
                  value: _MealCommand.edit,
                  child: Text(l10n.commonEdit),
                ),
              PopupMenuItem(
                value: _MealCommand.copy,
                child: Text(l10n.planCopyToDays),
              ),
              if (!readOnly && changedLabel != null)
                PopupMenuItem(
                  value: _MealCommand.reset,
                  child: Text(l10n.planUseWeekly),
                ),
              if (!readOnly) ...[
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: _MealCommand.clearDay,
                  child: Text(l10n.planClearThisDay),
                ),
                PopupMenuItem(
                  value: _MealCommand.clearWeek,
                  child: Text(l10n.planClearEveryWeek(weekday)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A meal with nothing planned: a dashed "+ Plan a snack" invitation (a
/// quiet "Nothing planned" on past days). A meal cleared for just this day
/// keeps its tag and a way back to the weekly plan.
class _EmptyMealTile extends StatelessWidget {
  const _EmptyMealTile({
    super.key,
    required this.type,
    required this.readOnly,
    required this.changedLabel,
    required this.onOpen,
    required this.onReset,
  });

  final MealType type;
  final bool readOnly;
  final String? changedLabel;
  final VoidCallback onOpen;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final accent = healthNumberColor(t);
    final changedLabel = this.changedLabel;
    final onReset = this.onReset;
    final body = Row(
      children: [
        AreaIconTile.icon(icon: type.icon, color: t.muted, dim: readOnly),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  HudLabel(type.title, color: t.text2),
                  if (changedLabel != null) ChangedTag(changedLabel),
                ],
              ),
              const SizedBox(height: 2),
              if (readOnly)
                Text(
                  l10n.planNothingPlanned,
                  style: text.bodyMedium!.copyWith(color: t.muted),
                )
              else
                Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: accent,
                          ),
                        ),
                      ),
                      TextSpan(text: l10n.planAddMeal(type.name)),
                    ],
                  ),
                  style: text.bodyMedium!.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
        if (onReset != null)
          PopupMenuButton<bool>(
            tooltip: l10n.foodOptionsFor(type.title),
            icon: Icon(Icons.more_vert_rounded, size: 20, color: t.muted),
            style: IconButton.styleFrom(minimumSize: const Size.square(44)),
            onSelected: (_) => onReset(),
            itemBuilder: (context) => [
              PopupMenuItem(value: true, child: Text(l10n.planUseWeekly)),
            ],
          )
        else
          const SizedBox(width: 10),
      ],
    );
    if (readOnly) {
      return GameTile(
        state: GameTileState.done,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 0, 10),
        child: body,
      );
    }
    return Semantics(
      button: true,
      child: GameTile(
        state: GameTileState.invite,
        accent: t.areaHealth,
        onTap: onOpen,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 0, 10),
        child: body,
      ),
    );
  }
}

/// "Copy day" and "Templates" at the foot of the page.
class _Footer extends StatelessWidget {
  const _Footer({required this.onCopy, required this.onTemplates});

  final VoidCallback? onCopy;
  final VoidCallback onTemplates;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      backgroundColor: t.surface,
    );
    Widget label(String text) =>
        FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.bg,
        border: Border(top: BorderSide(color: t.line)),
      ),
      // As wide as the day above it.
      child: LayoutBuilder(
        builder: (context, box) => Padding(
          padding: box.centred(
            const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              10,
              AppSpacing.lg,
              AppSpacing.md,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: style,
                  onPressed: onCopy,
                  icon: const Icon(Icons.content_copy_rounded, size: 18),
                  label: label(l10n.planCopyDay),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: style,
                  onPressed: onTemplates,
                  icon: const Icon(Icons.bookmarks_outlined, size: 18),
                  label: label(l10n.planTemplates),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
