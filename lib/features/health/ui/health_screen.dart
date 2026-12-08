import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/area_buttons.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../../../shared/widgets/pixel_stars.dart';
import '../../../shared/widgets/split_columns.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/undo_snackbar.dart';
import '../../../shared/widgets/xp_bar.dart';
import '../data/activity_log.dart';
import '../data/food_entry.dart';
import '../data/user_foods_repository.dart';
import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';
import '../state/food_catalog_store.dart';
import '../state/health_controller.dart';
import '../state/meal_plan_controller.dart';
import 'food/food_amount_sheet.dart';
import 'food/food_format.dart';
import 'food/food_widgets.dart';
import 'food/quick_add_sheet.dart';
import 'plan/planned_meal_card.dart';
import 'widgets/health_widgets.dart';

/// Health home: nutrition tracking against daily targets plus the 4-level
/// physical-activity progression.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  /// Side gutter, as on the other tabs.
  static const double gutter = 20;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final HealthController _controller = JustDi.get<HealthController>();
  final MealPlanController _plan = JustDi.get<MealPlanController>();

  /// Planned meals being logged by "Ate this" (a second tap does nothing).
  final Set<MealType> _logging = {};

  /// Looks up the food behind a logged entry: the library (read on first
  /// need) or the user's own foods.
  Future<FoodDef? Function(String id)> _lookup() async {
    final catalog = await JustDi.get<FoodCatalogStore>().ensureLoaded();
    return (String id) => catalog.byId(id) ?? _controller.customFood(id);
  }

  /// Opens a logged food at its amount (or its typed values) to change or
  /// delete it.
  Future<void> _editFood(FoodEntry entry) async {
    final lookup = await _lookup();
    if (!mounted) return;
    final item = _controller.plateFor(entry, lookup);
    final sheet = item.isQuick
        ? showQuickAddSheet(context, item: item, mode: FoodSheetMode.editLogged)
        : showFoodAmountSheet(
            context,
            item: item,
            mode: FoodSheetMode.editLogged,
          );
    final result = await sheet;
    if (!mounted || result == null) return;
    switch (result.action) {
      case FoodSheetAction.save:
        await _controller.updateEntry(entry, item: result.item);
      case FoodSheetAction.remove:
        await _deleteFood(entry);
      default:
        break;
    }
  }

  Future<void> _deleteMeal(MealGroup meal) async {
    final entries = await _controller.deleteMeal(meal.mealId);
    if (!mounted || entries.isEmpty) return;
    showUndoSnackBar(
      context,
      message: context.l10n.healthEntryRemoved(meal.mealType.title),
      onUndo: () => _controller.restoreMeal(entries),
    );
  }

  /// Keeps a logged meal in My meals, under a name the person confirms.
  Future<void> _saveMeal(MealGroup meal) async {
    final l10n = context.l10n;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _MealNameDialog(
        initial: l10n.foodDefaultMealName(meal.mealType.name),
      ),
    );
    if (name == null || !mounted) return;
    final lookup = await _lookup();
    await _controller.saveMeal(name, [
      for (final entry in meal.entries) _controller.plateFor(entry, lookup),
    ], mealType: meal.mealType);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.foodMealSaved(name))));
  }

  Future<void> _deleteFood(FoodEntry entry) async {
    await _controller.deleteFood(entry);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.healthEntryRemoved(entry.name),
      onUndo: () => _controller.restoreFood(entry),
    );
  }

  /// Logs today's planned [meal] as planned, with an Undo that deletes it.
  Future<void> _atePlanned(PlannedMeal meal) async {
    final type = meal.mealType;
    if (!_logging.add(type)) return;
    setState(() {});
    final l10n = context.l10n;
    try {
      final mealId = await _plan.logPlanned(type);
      if (!mounted) return;
      JustDi.getOrNull<HapticsService>()?.light();
      unawaited(JustDi.getOrNull<SfxService>()?.play(Sfx.questDone));
      final kcal = _controller.todayFood.value
          .where((e) => e.mealId == mealId)
          .fold(0, (sum, e) => sum + e.calories);
      showUndoSnackBar(
        context,
        message: l10n.foodMealLogged(type.title, l10n.foodCount(kcal)),
        onUndo: () async {
          await _controller.deleteMeal(mealId);
        },
      );
    } on StateError {
      // The plan changed meanwhile: nothing planned for that meal now.
    } finally {
      _logging.remove(type);
      if (mounted) setState(() {});
    }
  }

  Future<void> _deleteActivity(ActivityLog log) async {
    await _controller.deleteActivity(log);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.healthEntryRemoved(log.label),
      onUndo: () => _controller.restoreActivity(log),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SignalConsumer(
          signals: [
            _controller.todayFood,
            _controller.todayMeals,
            _controller.todayActivities,
            _controller.recentActivities,
            _controller.calorieTarget,
            _controller.proteinTarget,
            _controller.fiberTarget,
            _controller.activityLevel,
            _controller.activityProgressDays,
            _plan.revision,
            _plan.todayPlan,
            _plan.todayProgress,
          ],
          builder: (context, _) => LayoutBuilder(
            builder: (context, box) {
              const padding = EdgeInsets.fromLTRB(
                HealthScreen.gutter,
                AppSpacing.sm,
                HealthScreen.gutter,
                AppSpacing.xxl,
              );
              final nutrition = _NutritionPanel(controller: _controller);
              final meals = _TodayMeals(
                controller: _controller,
                plan: _plan,
                logging: _logging,
                onAtePlanned: _atePlanned,
                onChangePlanned: (meal) => context.push(
                  Routes.foodNewFor(meal.mealType.name, fromPlan: true),
                ),
                onEdit: _editFood,
                onDelete: _deleteFood,
                onMove: (meal, type) =>
                    _controller.setMealType(meal.mealId, type),
                onSave: _saveMeal,
                onDeleteMeal: _deleteMeal,
              );
              final activity = _ActivityCard(controller: _controller);
              final sessions = _RecentSessions(
                controller: _controller,
                onDelete: _deleteActivity,
              );
              // Wide windows: the day's numbers and movement beside the
              // meals.
              if (box.fitsTwoColumns(padding)) {
                return ListView(
                  padding: box.centred(padding, AppLayout.wide),
                  children: [
                    const PixelStars(child: _Header()),
                    const SizedBox(height: AppSpacing.md),
                    SplitColumns(
                      start: [
                        nutrition,
                        const SizedBox(height: AppSpacing.xl),
                        activity,
                        const SizedBox(height: AppSpacing.xl),
                        sessions,
                      ],
                      end: [meals],
                    ),
                  ],
                );
              }
              return ListView(
                padding: box.centred(padding),
                children: [
                  const PixelStars(child: _Header()),
                  const SizedBox(height: AppSpacing.md),
                  nutrition,
                  const SizedBox(height: AppSpacing.xl),
                  meals,
                  const SizedBox(height: AppSpacing.xl),
                  activity,
                  const SizedBox(height: AppSpacing.xl),
                  sessions,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Today's date as a HUD label over "Health", with the targets button.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final today = JustDi.get<Clock>().today().toDateTime();
    final style = IconButton.styleFrom(
      minimumSize: const Size.square(44),
      foregroundColor: t.text2,
      backgroundColor: t.surface,
      side: BorderSide(color: t.line),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HudLabel(
                  DateFormat.MMMMEEEEd().format(today),
                  color: t.areaHealth,
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.healthTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          IconButton.outlined(
            tooltip: l10n.planTitle,
            onPressed: () => context.push(Routes.mealPlan),
            style: style,
            icon: const Icon(Icons.calendar_month_rounded, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton.outlined(
            tooltip: l10n.healthSettingsTitle,
            onPressed: () => context.push(Routes.healthSettings),
            style: style,
            icon: const Icon(Icons.tune_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Today's calories against the target ("N kcal left") on a segmented bar,
/// then protein and fibre against their targets and the other macros, in
/// the screen's one status panel.
class _NutritionPanel extends StatelessWidget {
  const _NutritionPanel({required this.controller});

  final HealthController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final styles = context.textStyles;
    final target = controller.calorieTarget.value;
    final eaten = controller.caloriesToday;
    final left = target - eaten;
    final protein = l10n.sharedValueOfTarget(
      '${controller.proteinToday}',
      l10n.commonGrams(controller.proteinTarget.value),
    );
    final fiber = l10n.sharedValueOfTarget(
      '${controller.fiberToday}',
      l10n.commonGrams(controller.fiberTarget.value),
    );

    return StatusPanel(
      accent: t.areaHealth,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PixelIcon(PixelGlyph.heart, color: t.areaHealth, size: 16),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: HudLabel(
                  l10n.healthTodaysNutrition,
                  color: t.areaHealth,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            left >= 0 ? l10n.healthKcalLeft(left) : l10n.healthKcalOver(-left),
            style: styles.stat.copyWith(
              fontSize: 28,
              color: left >= 0 ? t.text : t.reward,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          XpBar(
            fraction: controller.calorieFraction,
            height: 8,
            segments: 10,
            color: t.areaHealth,
            semanticsLabel: l10n.healthCalories,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.healthCalories,
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: t.muted),
                ),
              ),
              Text(
                l10n.sharedValueOfTarget(
                  NumberFormat.decimalPattern(l10n.localeName).format(eaten),
                  l10n.commonKcal(target),
                ),
                style: styles.stat.copyWith(fontSize: 12, color: t.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MacroStat(
                  glyph: PixelGlyph.bolt,
                  label: l10n.healthProtein,
                  value: protein,
                  color: t.mana,
                  fraction: controller.proteinFraction,
                ),
                const SizedBox(height: AppSpacing.md),
                _MacroStat(
                  glyph: PixelGlyph.leaf,
                  label: l10n.foodFibre,
                  value: fiber,
                  color: t.areaHealth,
                  fraction: controller.fiberFraction,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _MacroStat(
                        glyph: PixelGlyph.star,
                        label: l10n.healthCarbs,
                        value: l10n.commonGrams(controller.carbsToday),
                        color: t.reward,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: _MacroStat(
                        glyph: PixelGlyph.spark,
                        label: l10n.healthFat,
                        value: l10n.commonGrams(controller.fatToday),
                        color: t.areaQuests,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            style: AreaButtons.filled(context, context.tokens.areaHealth),
            onPressed: () => context.push(Routes.foodNew),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.healthAddFood),
          ),
        ],
      ),
    );
  }
}

/// One macro as a character attribute: pixel icon, HUD label and value in
/// its colour, over a thin bar when it has a target ([fraction]).
class _MacroStat extends StatelessWidget {
  const _MacroStat({
    required this.glyph,
    required this.label,
    required this.value,
    required this.color,
    this.fraction,
  });

  final PixelGlyph glyph;
  final String label;
  final String value;
  final Color color;
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Area colours lifted toward the text colour stay readable at 13 px.
    final valueColor = t.isNight ? Color.lerp(color, t.text, 0.35)! : color;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              PixelIcon(glyph, color: color, size: 12),
              const SizedBox(width: 6),
              Expanded(
                // Long names ("Kohlenhydrate") shrink rather than lose
                // their ends.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    style: context.textStyles.hud.copyWith(
                      color: t.text2,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                value,
                style: context.textStyles.stat.copyWith(
                  fontSize: 13,
                  color: valueColor,
                ),
              ),
            ],
          ),
          if (fraction != null) ...[
            const SizedBox(height: 6),
            XpBar(fraction: fraction!, height: 4, color: color),
          ],
        ],
      ),
    );
  }
}

/// A small HUD heading above a section, in the health colour.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: HudLabel(title, color: context.tokens.areaHealth),
  );
}

/// Today's food, one card per meal in the order they were logged, with
/// today's planned meals that are not logged yet among them (in eating
/// order): the next one offers "Ate this" and "Change", later ones open Add
/// food. Without any plan, a quiet invitation to plan meals.
class _TodayMeals extends StatelessWidget {
  const _TodayMeals({
    required this.controller,
    required this.plan,
    required this.logging,
    required this.onAtePlanned,
    required this.onChangePlanned,
    required this.onEdit,
    required this.onDelete,
    required this.onMove,
    required this.onSave,
    required this.onDeleteMeal,
  });

  final HealthController controller;
  final MealPlanController plan;
  final Set<MealType> logging;
  final ValueChanged<PlannedMeal> onAtePlanned;
  final ValueChanged<PlannedMeal> onChangePlanned;
  final ValueChanged<FoodEntry> onEdit;
  final ValueChanged<FoodEntry> onDelete;
  final void Function(MealGroup meal, MealType type) onMove;
  final ValueChanged<MealGroup> onSave;
  final ValueChanged<MealGroup> onDeleteMeal;

  static int _rank(MealType type) => mealsInEatingOrder.indexOf(type);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meals = controller.todayMeals.value;
    final today = plan.todayPlan.value;
    final progress = plan.todayProgress.value;
    final pending = [
      for (final meal in today.ordered)
        if (!progress.logged.contains(meal.mealType)) meal,
    ];

    Widget planned(PlannedMeal meal) => PlannedMealCard(
      key: ValueKey('planned-${meal.mealType.name}'),
      meal: meal,
      expanded: meal.mealType == progress.next,
      busy: logging.contains(meal.mealType),
      onAte: () => onAtePlanned(meal),
      onChange: () => onChangePlanned(meal),
    );

    // Logged meals keep their order; each planned one goes before the
    // first logged meal eaten after it.
    final cards = <Widget>[];
    var next = 0;
    for (final meal in meals) {
      while (next < pending.length &&
          _rank(pending[next].mealType) < _rank(meal.mealType)) {
        cards.add(planned(pending[next++]));
      }
      cards.add(
        _MealCard(
          key: ValueKey(meal.mealId),
          meal: meal,
          onEdit: onEdit,
          onDelete: onDelete,
          onMove: (type) => onMove(meal, type),
          onSave: () => onSave(meal),
          onDeleteMeal: () => onDeleteMeal(meal),
        ),
      );
    }
    while (next < pending.length) {
      cards.add(planned(pending[next++]));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MealsHeader(title: l10n.healthMealsToday),
        if (cards.isEmpty)
          HealthInviteTile(
            message: l10n.healthNoFoodToday,
            action: l10n.healthAddFood,
            onTap: () => context.push(Routes.foodNew),
          )
        else
          TileList(children: cards),
        if (!plan.hasPlan) ...[
          const SizedBox(height: TileList.gap),
          const _PlanInvite(),
        ],
      ],
    );
  }
}

/// "TODAY'S MEALS" with a "Meal plan ›" link.
class _MealsHeader extends StatelessWidget {
  const _MealsHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Expanded(child: HudLabel(title, color: t.areaHealth)),
          const SizedBox(width: AppSpacing.sm),
          // Long names ("Planning des repas") shrink rather than push the
          // section title off the row.
          Flexible(
            child: TextButton(
              onPressed: () => context.push(Routes.mealPlan),
              style: TextButton.styleFrom(
                foregroundColor: healthNumberColor(t),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsetsDirectional.only(start: 8, end: 2),
                textStyle: Theme.of(context).textTheme.labelLarge!
                    .copyWith(fontSize: 13),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.planTitle, maxLines: 1),
                    const Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nothing planned yet: one quiet line inviting to plan meals.
class _PlanInvite extends StatelessWidget {
  const _PlanInvite();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final accent = healthNumberColor(t);
    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: l10n.planInviteAction,
        child: GameTile(
          state: GameTileState.invite,
          accent: t.areaHealth,
          onTap: () => context.push(Routes.mealPlan),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
          child: Row(
            children: [
              Icon(Icons.calendar_month_rounded, size: 18, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.planInvite,
                  style: Theme.of(context).textTheme.bodySmall!
                      .copyWith(color: t.text2),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.chevron_right_rounded, size: 20, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

enum _MealCommand { save, delete }

/// One logged meal: its type, time and totals with a menu (move, save,
/// delete), then each food; tapping a food changes its amount.
class _MealCard extends StatelessWidget {
  const _MealCard({
    super.key,
    required this.meal,
    required this.onEdit,
    required this.onDelete,
    required this.onMove,
    required this.onSave,
    required this.onDeleteMeal,
  });

  final MealGroup meal;
  final ValueChanged<FoodEntry> onEdit;
  final ValueChanged<FoodEntry> onDelete;
  final ValueChanged<MealType> onMove;
  final VoidCallback onSave;
  final VoidCallback onDeleteMeal;

  /// Food rows line up under the meal name: icon tile plus its gap.
  static const double _indent = 46;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final type = meal.mealType;
    final time = DateFormat.jm(l10n.localeName).format(meal.loggedAt);

    return GameTile(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AreaIconTile.icon(icon: type.icon, color: t.areaHealth),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              type.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall!.copyWith(color: t.text),
                            ),
                          ),
                        ),
                        Text(
                          ' · $time',
                          style: text.bodySmall!.copyWith(color: t.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.foodTotals(meal.totals),
                      style: context.textStyles.stat.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: healthNumberColor(t),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<Object>(
                tooltip: l10n.foodOptionsFor(type.title),
                icon: Icon(Icons.more_vert_rounded, size: 20, color: t.muted),
                style: IconButton.styleFrom(minimumSize: const Size.square(44)),
                onSelected: (choice) => switch (choice) {
                  final MealType other => onMove(other),
                  _MealCommand.save => onSave(),
                  _MealCommand.delete => onDeleteMeal(),
                  _ => null,
                },
                itemBuilder: (context) => [
                  for (final other in MealType.values)
                    if (other != type)
                      PopupMenuItem<Object>(
                        value: other,
                        child: Text(l10n.foodMoveTo(other.title)),
                      ),
                  const PopupMenuDivider(),
                  PopupMenuItem<Object>(
                    value: _MealCommand.save,
                    child: Text(l10n.foodSaveAsMeal),
                  ),
                  PopupMenuItem<Object>(
                    value: _MealCommand.delete,
                    child: Text(l10n.foodDeleteMeal),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final entry in meal.entries)
            Padding(
              key: ValueKey(entry.uid),
              padding: const EdgeInsetsDirectional.only(start: _indent),
              child: _LoggedFoodRow(
                entry: entry,
                onTap: () => onEdit(entry),
                onDelete: () => onDelete(entry),
              ),
            ),
        ],
      ),
    );
  }
}

/// A logged food: its name and amount (tap to change), and delete.
class _LoggedFoodRow extends StatelessWidget {
  const _LoggedFoodRow({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final FoodEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  /// "1 katori · 210 kcal"; typed-in and older entries show their protein
  /// instead of an amount.
  static String summary(AppLocalizations l10n, FoodEntry entry) {
    final kind = entry.unitKind;
    final qty = entry.qty;
    final kcal = l10n.commonKcal(entry.calories);
    if (entry.isQuick || kind == null || qty == null || qty <= 0) {
      return [kcal, l10n.foodProteinAmount('${entry.protein}')].join(' · ');
    }
    return [l10n.foodAmountOf(kind, qty), kcal].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            hint: l10n.foodEditItem(entry.name),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        entry.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium!.copyWith(
                          color: t.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        summary(l10n, entry),
                        style: text.bodySmall!.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        HealthDeleteButton(name: entry.name, onPressed: onDelete),
      ],
    );
  }
}

/// Asks for the name to save a logged meal under (at most 80 characters).
class _MealNameDialog extends StatefulWidget {
  const _MealNameDialog({required this.initial});

  final String initial;

  @override
  State<_MealNameDialog> createState() => _MealNameDialogState();
}

class _MealNameDialogState extends State<_MealNameDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial,
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.l10n.healthFoodNameRequired);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.foodSaveAsMeal),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(UserFoodsRepository.maxNameLength),
        ],
        decoration: InputDecoration(
          labelText: l10n.foodMealName,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.commonSave)),
      ],
    );
  }
}

/// The activity level: its focus, progress toward the next level (one
/// segment per qualifying day) and the actions to log a session or level
/// up. Lifted as the next thing to do once a level up is ready.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.controller});

  final HealthController controller;

  Future<void> _levelUp(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await controller.levelUpActivity();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.healthActivityLevelUpSnack(controller.activityLevel.value),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final level = controller.activityLevel.value;
    final info = controller.activityLevelInfo;
    final required = controller.daysRequiredForLevel;
    final progress = controller.activityProgressDays.value;
    final fraction = required <= 0
        ? 1.0
        : (progress / required).clamp(0, 1).toDouble();
    final canLevelUp = controller.canLevelUpActivity;

    return GameTile(
      state: canLevelUp ? GameTileState.active : GameTileState.plain,
      accent: t.areaHealth,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AreaIconTile(glyph: PixelGlyph.star, color: t.areaHealth),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HudLabel(
                      l10n.healthActivityCardTitle(level),
                      color: t.areaHealth,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.title,
                      style: text.titleSmall!.copyWith(color: t.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(info.focus, style: text.bodySmall!.copyWith(color: t.text2)),
          const SizedBox(height: AppSpacing.md),
          XpBar(
            fraction: fraction,
            height: 6,
            segments: required > 1 && required <= 20 ? required : 10,
            color: t.areaHealth,
            semanticsLabel: l10n.healthActivityCardTitle(level),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  l10n.healthActivityProgress(
                    progress,
                    required,
                    info.levelUpRule,
                  ),
                  style: text.bodySmall!.copyWith(color: t.muted),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.healthActivitiesThisWeek(controller.activitiesThisWeek),
                style: text.labelMedium!.copyWith(color: t.text2),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (canLevelUp) ...[
            FilledButton.icon(
              style: AreaButtons.filled(context, context.tokens.areaHealth),
              onPressed: () => _levelUp(context),
              icon: const Icon(Icons.arrow_upward_rounded),
              label: Text(l10n.healthActivityLevelUpButton(level + 1)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          OutlinedButton.icon(
            style: AreaButtons.outlined(context, context.tokens.areaHealth),
            onPressed: () => context.push(Routes.activityNew),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.healthLogActivity),
          ),
        ],
      ),
    );
  }
}

/// The latest activity sessions, newest first, each tinted by intensity.
class _RecentSessions extends StatelessWidget {
  const _RecentSessions({required this.controller, required this.onDelete});

  final HealthController controller;
  final ValueChanged<ActivityLog> onDelete;

  static const int _shown = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final sessions = controller.recentActivities.value;
    final small = Theme.of(context).textTheme.bodySmall!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(l10n.healthRecentSessions),
        if (sessions.isEmpty)
          HealthInviteTile(
            message: l10n.healthNoActivity,
            action: l10n.healthLogActivity,
            onTap: () => context.push(Routes.activityNew),
          )
        else
          TileList(
            children: [
              for (final s in sessions.take(_shown))
                LoggedTile(
                  key: ValueKey(s.uid),
                  leading: AreaIconTile.icon(
                    icon: s.type.icon,
                    color: s.intensity.colorIn(t),
                  ),
                  title: s.label,
                  subtitle: Text(
                    l10n.healthActivitySessionSummary(
                      s.durationMinutes,
                      s.intensity.title,
                      s.date.toDateTime(),
                    ),
                    style: small.copyWith(color: t.text2),
                  ),
                  onDelete: () => onDelete(s),
                ),
            ],
          ),
      ],
    );
  }
}
