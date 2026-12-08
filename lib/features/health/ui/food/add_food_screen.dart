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
import '../../../../core/game/haptics_service.dart';
import '../../../../core/game/sfx_service.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/game_tile.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../../../shared/widgets/undo_snackbar.dart';
import '../../data/food_entry.dart';
import '../../domain/food/food_catalog.dart';
import '../../domain/food/food_model.dart';
import '../../domain/health_framework.dart';
import '../../state/food_catalog_store.dart';
import '../../state/health_controller.dart';
import '../../state/meal_plan_controller.dart';
import '../../state/plate_draft.dart';
import 'food_amount_sheet.dart';
import 'food_format.dart';
import 'food_widgets.dart';
import 'plate_review_screen.dart';
import 'quick_add_sheet.dart';

/// Add food: search the library (and the user's own foods), re-log recent
/// foods and saved meals, and put together a plate that is logged as one
/// meal. A single food can also be logged on its own ("Log just this").
///
/// The plate stays in a bar at the bottom while there is something on it;
/// leaving with a changed plate asks first. Library foods outside the diet
/// preference are hidden (with a "Show all" for this visit).
///
/// The same screen plans a meal of the meal plan ([AddFoodScreen.plan]):
/// the plate starts as planned and is saved to the plan instead of logged.
class AddFoodScreen extends StatefulWidget {
  /// Logs food. With [fromPlan] the plate starts with today's planned
  /// [meal], ready to adjust and log as that meal.
  const AddFoodScreen({super.key, this.meal, this.fromPlan = false})
    : purpose = FoodPurpose.log,
      date = null;

  /// Plans [meal] on [date]: the plate starts with what is planned and is
  /// saved to the meal plan. Pops with `true` once saved.
  const AddFoodScreen.plan({
    super.key,
    required LocalDate this.date,
    required MealType this.meal,
  }) : purpose = FoodPurpose.plan,
       fromPlan = false;

  /// The meal to log as (or plan); defaults to the one for the time of day.
  final MealType? meal;

  /// Start with today's planned [meal] (logging only).
  final bool fromPlan;
  final FoodPurpose purpose;

  /// The date being planned ([FoodPurpose.plan] only).
  final LocalDate? date;

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  /// Recent foods offered on the start page.
  static const int _recentShown = 6;

  final HealthController _health = JustDi.get<HealthController>();
  final FoodCatalogStore _store = JustDi.get<FoodCatalogStore>();
  final MealPlanController _mealPlan = JustDi.get<MealPlanController>();
  late final PlateDraft _plate = PlateDraft(
    mealType: widget.meal ?? MealType.forTime(JustDi.get<Clock>().now()),
  );
  final TextEditingController _search = TextEditingController();

  String _query = '';

  /// Filters: only the user's own foods, or one shelf (neither = all).
  bool _mine = false;
  FoodCategory? _category;

  /// Library foods outside the diet preference are shown too, for this
  /// visit only.
  bool _showAll = false;

  List<FoodEntry> _recent = const [];
  bool _logging = false;

  /// The last search, reused while only the plate changes.
  Object? _resultsKey;
  FoodSearchResult _results = const FoodSearchResult([]);

  bool get _planning => widget.purpose == FoodPurpose.plan;

  /// The plate starts with a planned meal, whose type then stays fixed.
  bool get _fromPlan => _planning || widget.fromPlan;

  @override
  void initState() {
    super.initState();
    unawaited(_store.ensureLoaded());
    unawaited(_loadRecent());
    if (_fromPlan) unawaited(_prefill());
  }

  /// Puts the planned meal on the plate, rebuilt from the food library.
  Future<void> _prefill() async {
    await _store.ensureLoaded();
    final meal = _plate.mealType.value;
    final day = _planning
        ? _mealPlan.dayPlan(widget.date!)
        : _mealPlan.todayPlan.value;
    final planned = day.meals[meal];
    if (planned == null) return;
    final items = await _mealPlan.platesFor(planned);
    if (!mounted || items.isEmpty) return;
    // Anything added while the plan loaded stays, after the planned foods.
    if (_plate.isEmpty) {
      _plate.prefill(items);
    } else {
      _plate.items.value = [...items, ..._plate.items.value];
    }
  }

  Future<void> _loadRecent() async {
    final recent = await _health.recentFoods(limit: _recentShown);
    if (mounted) setState(() => _recent = recent);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  FoodDef? _lookup(String id) =>
      _store.catalog.value.byId(id) ?? _health.customFood(id);

  /// The diet library foods are filtered by: the preference, unless "Show
  /// all" was chosen.
  FoodDiet? get _diet => _showAll ? null : _mealPlan.diet.value;

  FoodSearchResult _foods({
    required FoodCatalog catalog,
    required List<FoodDef> custom,
    required bool mine,
  }) {
    final query = _query.trim();
    final diet = _diet;
    final key = (catalog, custom, query, mine, _category, diet);
    if (key == _resultsKey) return _results;
    final FoodSearchResult found;
    if (mine) {
      // The user's own foods are never filtered by the diet.
      found = FoodSearchResult([
        for (final f in catalog.search(query, extra: custom, limit: 0))
          if (f.source == FoodSource.custom) f,
      ]);
    } else {
      found = catalog.find(
        query,
        category: _category,
        extra: custom,
        limit: query.isEmpty ? 0 : 60,
        where: FoodCatalog.dietFilter(diet),
      );
    }
    _resultsKey = key;
    return _results = found;
  }

  // --- Actions ---

  void _setFilter({bool mine = false, FoodCategory? category}) => setState(() {
    _mine = mine;
    _category = category;
  });

  void _setShowAll(bool showAll) => setState(() => _showAll = showAll);

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  /// A fresh copy of [item], so each plate row is its own object.
  static PlateItem _copy(PlateItem item) => item.isQuick
      ? PlateItem.quick(name: item.name, nutrients: item.nutrients)
      : item.withAmount(item.unit, item.qty);

  Future<void> _openFood(FoodDef food, {PlateItem? start}) async {
    FocusScope.of(context).unfocus();
    final result = await showFoodAmountSheet(
      context,
      item: start ?? PlateItem.of(food),
      mode: FoodSheetMode.add,
      canEditFood: food.source == FoodSource.custom,
      purpose: widget.purpose,
    );
    if (!mounted || result == null) return;
    switch (result.action) {
      case FoodSheetAction.addToPlate:
        _plate.add(result.item!);
      case FoodSheetAction.logNow:
        await _logNow(result.item!);
      case FoodSheetAction.editFood:
        await context.push<FoodDef>(Routes.customFood(food.id));
      case FoodSheetAction.save || FoodSheetAction.remove:
        break;
    }
  }

  Future<void> _openItem(PlateItem item) => item.isQuick
      ? _quickAdd(start: item)
      : _openFood(item.food!, start: _copy(item));

  Future<void> _quickAdd({PlateItem? start}) async {
    FocusScope.of(context).unfocus();
    final result = await showQuickAddSheet(
      context,
      item: start,
      purpose: widget.purpose,
    );
    if (!mounted || result == null) return;
    switch (result.action) {
      case FoodSheetAction.addToPlate:
        _plate.add(result.item!);
      case FoodSheetAction.logNow:
        await _logNow(result.item!);
      default:
        break;
    }
  }

  Future<void> _createFood() async {
    FocusScope.of(context).unfocus();
    final food = await context.push<FoodDef>(
      Routes.customFoodNew(name: _query.trim()),
    );
    if (food == null || !mounted) return;
    await _openFood(food);
  }

  /// Logs [item] as a meal of its own. With nothing else on the plate that
  /// ends the visit; otherwise the plate stays.
  Future<void> _logNow(PlateItem item) async {
    if (_logging) return;
    _logging = true;
    try {
      final meal = _plate.mealType.value;
      final mealId = await _health.logPlate([item], mealType: meal);
      if (!mounted) return;
      _logged(
        LoggedMeal(mealId: mealId, mealType: meal, kcal: item.nutrients.kcal),
        leave: _plate.isEmpty,
      );
    } finally {
      _logging = false;
    }
  }

  Future<void> _review() async {
    FocusScope.of(context).unfocus();
    final result = await Navigator.of(context).push<Object>(
      MaterialPageRoute(
        builder: (_) => _planning
            ? PlateReviewScreen.plan(draft: _plate, date: widget.date!)
            : PlateReviewScreen(draft: _plate, fixedMeal: _fromPlan),
      ),
    );
    if (!mounted) return;
    switch (result) {
      case final LoggedMeal logged:
        _logged(logged, leave: true);
      case true:
        // Saved to the plan: back to the plan, which shows the change.
        _leave(true);
    }
  }

  /// Leaves the screen, with [result] for whoever opened it.
  void _leave([Object? result]) => Navigator.of(context).pop(result);

  void _logged(LoggedMeal meal, {required bool leave}) {
    final l10n = context.l10n;
    JustDi.get<HapticsService>().light();
    unawaited(JustDi.get<SfxService>().play(Sfx.questDone));
    showUndoSnackBar(
      context,
      message: l10n.foodMealLogged(
        meal.mealType.title,
        l10n.foodCount(meal.kcal),
      ),
      onUndo: () async {
        await _health.deleteMeal(meal.mealId);
      },
    );
    if (!leave) return;
    _plate.clear();
    _leave();
  }

  Future<void> _deleteSavedMeal(SavedMeal meal) async {
    await _health.deleteSavedMeal(meal.uid);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.foodDeleted(meal.name),
      onUndo: () => _health.restoreSavedMeal(meal.uid),
    );
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await confirmDialog(
      context,
      title: _planning ? l10n.foodPlanDiscardTitle : l10n.foodDiscardTitle,
      body: _planning ? l10n.foodPlanDiscardBody : l10n.foodDiscardBody,
      confirmLabel: l10n.foodDiscard,
      destructive: true,
    );
    if (!discard || !mounted) return;
    _plate.clear();
    _leave();
  }

  // --- Layout ---

  @override
  Widget build(BuildContext context) {
    return SignalConsumer(
      signals: [
        _store.catalog,
        _health.customFoods,
        _health.savedMeals,
        _plate.items,
        _plate.mealType,
        _mealPlan.diet,
      ],
      builder: (context, _) => PopScope(
        // An untouched planned plate loses nothing when left.
        canPop: _plate.isEmpty || _plate.pristine,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_confirmDiscard());
        },
        child: Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                // Wide windows keep the page at a readable width in the
                // middle; the list still scrolls edge to edge.
                const page = AppLayout.readable + 2 * AppSpacing.lg;
                Widget readable(Widget child) => box.maxWidth > page
                    ? Center(
                        child: SizedBox(width: page, child: child),
                      )
                    : child;
                return Column(
                  children: [
                    readable(_header(context)),
                    readable(_searchField(context)),
                    const SizedBox(height: 10),
                    readable(_filters(context)),
                    Expanded(child: _list(context, box)),
                    if (!_plate.isEmpty)
                      readable(
                        _PlateBar(
                          count: _plate.length,
                          totals: _plate.totals,
                          onReview: _review,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Back, the meal being logged (tap to change it) over "Add food", and
  /// Quick add. A plate from the plan keeps its meal: no picker. Planning
  /// shows the date and "Plan lunch".
  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final meal = _plate.mealType.value;
    final accent = healthNumberColor(t);
    final hud = _planning
        ? l10n.foodPlanHud(
            meal.title,
            DateFormat.MMMEd().format(widget.date!.toDateTime()),
          )
        : l10n.foodMealToday(meal.title);
    final title = _planning
        ? l10n.foodPlanTitle(meal.name)
        : l10n.healthAddFood;
    final heading = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Long words shrink to fit rather than lose their ends.
          Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: HudLabel(hud, color: accent),
                ),
              ),
              if (!_fromPlan)
                Icon(Icons.expand_more_rounded, size: 16, color: accent),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              title,
              maxLines: 1,
              style: Theme.of(context).textTheme.titleLarge!
                  .copyWith(color: t.text),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 16, 8),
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
            child: _fromPlan
                ? Semantics(header: true, child: heading)
                : PopupMenuButton<MealType>(
                    tooltip: l10n.foodChangeMeal,
                    initialValue: meal,
                    onSelected: (m) => _plate.mealType.value = m,
                    itemBuilder: (context) => [
                      for (final m in MealType.values)
                        PopupMenuItem(
                          value: m,
                          child: Row(
                            children: [
                              Icon(m.icon, size: 20, color: t.text2),
                              const SizedBox(width: AppSpacing.md),
                              Text(m.title),
                            ],
                          ),
                        ),
                    ],
                    child: heading,
                  ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Capped so a long label ("Schnelleintrag") shrinks instead of
          // squeezing the meal picker.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 136),
            child: OutlinedButton(
              onPressed: _quickAdd,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: Theme.of(context).textTheme.labelLarge!
                    .copyWith(fontSize: 13),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.foodQuickAdd, maxLines: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: TextField(
        controller: _search,
        onChanged: (v) => setState(() => _query = v),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: l10n.foodSearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.foodSearchClear,
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
      ),
    );
  }

  Widget _filters(BuildContext context) {
    final l10n = context.l10n;
    final hasMine = _health.customFoods.value.isNotEmpty;
    final mine = _mine && hasMine;
    final chips = [
      HealthFilterChip(
        label: l10n.foodFilterAll,
        selected: !mine && _category == null,
        onSelected: _setFilter,
      ),
      if (hasMine)
        HealthFilterChip(
          label: l10n.foodFilterMine,
          selected: mine,
          onSelected: () => _setFilter(mine: true),
        ),
      for (final c in FoodCategory.values)
        HealthFilterChip(
          label: l10n.foodCategory(c),
          selected: !mine && _category == c,
          onSelected: () => _setFilter(category: c),
        ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            chips[i],
          ],
        ],
      ),
    );
  }

  Widget _list(BuildContext context, BoxConstraints box) {
    final rows = _rows(context);
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: box.centred(
        const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
      ),
      itemCount: rows.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: rows[i],
      ),
    );
  }

  /// The list: my meals and recent foods on the start page, then the
  /// library (or the search results) and a way to create a food.
  List<Widget> _rows(BuildContext context) {
    final l10n = context.l10n;
    final custom = _health.customFoods.value;
    final mine = _mine && custom.isNotEmpty;
    final query = _query.trim();
    final browsing = query.isEmpty;
    final start = browsing && !mine && _category == null;
    final loaded = _store.isLoaded;
    final rows = <Widget>[];

    // While planning, the note on saving a plate (a logging feature) stays
    // out of the way; saved meals themselves are still there to add.
    final savedMeals = _health.savedMeals.value;
    if (start && !(_planning && savedMeals.isEmpty)) {
      rows
        ..add(_SectionLabel(l10n.foodMyMeals, first: true))
        ..add(
          _SavedMeals(
            meals: savedMeals,
            platesOf: (meal) => _health.platesFor(meal, _lookup),
            onAddAll: (meal) => _plate.addAll(_health.platesFor(meal, _lookup)),
            onDelete: _deleteSavedMeal,
          ),
        );
    }
    if (start) {
      final recent = loaded
          ? [for (final e in _recent) _health.plateFor(e, _lookup)]
          : const <PlateItem>[];
      if (recent.isNotEmpty) {
        rows.add(_SectionLabel(l10n.healthRecentFoods));
        for (final (i, item) in recent.indexed) {
          rows.add(
            _FoodTile(
              // Keyed, so a row's "added" tick never jumps to another food.
              key: ValueKey('recent:$i:${item.name}'),
              item: item,
              onOpen: () => _openItem(item),
              onAdd: () => _plate.add(_copy(item)),
            ),
          );
        }
      }
    }

    if (!loaded && !mine) {
      rows.add(const _Loading());
      return rows;
    }
    final found = _foods(
      catalog: _store.catalog.value,
      custom: custom,
      mine: mine,
    );
    final foods = found.foods;
    if (foods.isEmpty && !browsing) {
      rows.add(
        found.hidden > 0
            ? _NoMatches.hidden(
                query: query,
                hidden: found.hidden,
                onShowAll: () => _setShowAll(true),
                onCreate: _createFood,
              )
            : _NoMatches(
                query: query,
                onCreate: _createFood,
                onQuickAdd: _quickAdd,
              ),
      );
      return rows;
    }
    rows.add(
      _SectionLabel(
        !browsing
            ? l10n.foodMatches(foods.length)
            : mine
            ? l10n.foodFilterMine
            : l10n.foodLibraryCount(foods.length),
        first: !start,
      ),
    );
    if (found.hidden > 0) {
      rows.add(
        _DietNote(
          text: l10n.dietHidden(found.hidden),
          action: l10n.dietShowAll,
          onPressed: () => _setShowAll(true),
        ),
      );
    } else if (_showAll && !mine && _mealPlan.diet.value != null) {
      rows.add(
        _DietNote(
          text: l10n.dietShowingAll,
          action: l10n.dietHideAgain,
          onPressed: () => _setShowAll(false),
        ),
      );
    }
    for (final food in foods) {
      rows.add(
        _FoodTile(
          key: ValueKey('food:${food.id}'),
          food: food,
          onOpen: () => _openFood(food),
          onAdd: () => _plate.add(PlateItem.of(food)),
        ),
      );
    }
    rows.add(_CreateFooter(onCreate: _createFood));
    return rows;
  }
}

/// A HUD heading between the sections of the list.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.first = false});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 6),
    child: Semantics(
      header: true,
      child: HudLabel(text, color: context.tokens.text2),
    ),
  );
}

/// A food in the list: its name, usual amount and values, and a round "+"
/// that puts that amount on the plate. Tapping the row opens the amount
/// sheet.
class _FoodTile extends StatelessWidget {
  const _FoodTile({
    super.key,
    this.food,
    this.item,
    required this.onOpen,
    required this.onAdd,
  }) : assert(food != null || item != null);

  /// A library or custom food, shown at its usual amount…
  final FoodDef? food;

  /// …or an item at a given amount (a recent food).
  final PlateItem? item;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final shown = item ?? PlateItem.of(food!);
    final custom = shown.food?.source == FoodSource.custom;

    return GameTile(
      onTap: onOpen,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FoodName(
                  name: shown.name,
                  food: shown.food,
                  style: text.bodyMedium!.copyWith(
                    color: t.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      if (custom)
                        TextSpan(
                          text: '${l10n.foodYours} · ',
                          style: TextStyle(
                            color: healthNumberColor(t),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      TextSpan(text: l10n.foodItemSummary(shown)),
                    ],
                  ),
                  style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FoodAddButton(name: shown.name, onPressed: onAdd),
        ],
      ),
    );
  }
}

/// Saved meals as a row of cards ("+ Add all"), or a note on saving one.
class _SavedMeals extends StatelessWidget {
  const _SavedMeals({
    required this.meals,
    required this.platesOf,
    required this.onAddAll,
    required this.onDelete,
  });

  final List<SavedMeal> meals;
  final List<PlateItem> Function(SavedMeal meal) platesOf;
  final ValueChanged<SavedMeal> onAddAll;
  final ValueChanged<SavedMeal> onDelete;

  static const double _cardWidth = 220;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    if (meals.isEmpty) {
      return GameTile(
        state: GameTileState.invite,
        accent: t.areaHealth,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.foodSavePlateTitle,
              style: text.titleSmall!.copyWith(color: healthNumberColor(t)),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.foodSavePlateBody,
              style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
            ),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < meals.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: _cardWidth,
                child: _SavedMealCard(
                  meal: meals[i],
                  plates: platesOf(meals[i]),
                  onAddAll: () => onAddAll(meals[i]),
                  onDelete: () => onDelete(meals[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _SavedMealAction { delete }

class _SavedMealCard extends StatelessWidget {
  const _SavedMealCard({
    required this.meal,
    required this.plates,
    required this.onAddAll,
    required this.onDelete,
  });

  final SavedMeal meal;
  final List<PlateItem> plates;
  final VoidCallback onAddAll;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final kcal = Nutrients.sum([for (final p in plates) p.nutrients]).kcal;
    final accent = healthNumberColor(t);

    return GameTile(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall!.copyWith(color: t.text),
                  ),
                ),
              ),
              PopupMenuButton<_SavedMealAction>(
                tooltip: l10n.foodOptionsFor(meal.name),
                icon: Icon(Icons.more_vert_rounded, size: 20, color: t.muted),
                style: IconButton.styleFrom(minimumSize: const Size.square(44)),
                onSelected: (_) => onDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _SavedMealAction.delete,
                    child: Text(l10n.foodDeleteSavedMeal),
                  ),
                ],
              ),
            ],
          ),
          Text(
            l10n.foodSavedMealSummary(plates.length, l10n.foodCount(kcal)),
            style: text.bodySmall!.copyWith(fontSize: 12, color: t.muted),
          ),
          const Spacer(),
          Semantics(
            container: true,
            label: l10n.foodAddAllOf(meal.name),
            button: true,
            onTap: onAddAll,
            excludeSemantics: true,
            child: TextButton.icon(
              onPressed: onAddAll,
              style: TextButton.styleFrom(
                foregroundColor: accent,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 44),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.foodAddAll),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Can't find it? Create a food", under the list.
class _CreateFooter extends StatelessWidget {
  const _CreateFooter({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.foodCantFind,
          style: Theme.of(context).textTheme.bodySmall!
              .copyWith(color: t.text2),
        ),
        TextButton(
          onPressed: onCreate,
          style: TextButton.styleFrom(
            foregroundColor: healthNumberColor(t),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(l10n.foodCreateFood),
        ),
      ],
    );
  }
}

/// No search results: create the food, or quick add its values. When the
/// diet preference hid every match ([_NoMatches.hidden]), showing them comes
/// first.
class _NoMatches extends StatelessWidget {
  const _NoMatches({
    required this.query,
    required this.onCreate,
    required VoidCallback this.onQuickAdd,
  }) : hidden = 0,
       onShowAll = null;

  const _NoMatches.hidden({
    required this.query,
    required this.hidden,
    required VoidCallback this.onShowAll,
    required this.onCreate,
  }) : onQuickAdd = null;

  final String query;

  /// Library matches the diet preference hid.
  final int hidden;
  final VoidCallback onCreate;
  final VoidCallback? onQuickAdd;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final filled = FilledButton.styleFrom(
      backgroundColor: t.areaHealth,
      foregroundColor: t.onMana,
      minimumSize: const Size(0, 44),
    );
    final outlined = OutlinedButton.styleFrom(minimumSize: const Size(0, 44));
    final showAll = onShowAll;
    final quickAdd = onQuickAdd;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(
            showAll != null
                ? Icons.filter_alt_off_outlined
                : Icons.search_off_rounded,
            size: 32,
            color: t.muted,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            showAll != null
                ? l10n.dietNoMatchesTitle
                : l10n.foodNoMatches(query),
            textAlign: TextAlign.center,
            style: text.titleSmall!.copyWith(color: t.text),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            showAll != null
                ? l10n.dietNoMatchesBody(hidden, query)
                : l10n.foodNoMatchesBody,
            textAlign: TextAlign.center,
            style: text.bodySmall!.copyWith(color: t.text2),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (showAll != null) ...[
                FilledButton(
                  style: filled,
                  onPressed: showAll,
                  child: Text(l10n.dietShowAll),
                ),
                OutlinedButton(
                  style: outlined,
                  onPressed: onCreate,
                  child: Text(l10n.foodCreateFood),
                ),
              ] else ...[
                FilledButton.icon(
                  style: filled,
                  onPressed: onCreate,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.foodCreateFood),
                ),
                if (quickAdd != null)
                  OutlinedButton(
                    style: outlined,
                    onPressed: quickAdd,
                    child: Text(l10n.foodQuickAdd),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A quiet line about the diet filter with its one action: "3 hidden by
/// your diet · Show all", or "Showing all foods · Hide again".
class _DietNote extends StatelessWidget {
  const _DietNote({
    required this.text,
    required this.action,
    required this.onPressed,
  });

  final String text;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Icon(Icons.filter_list_rounded, size: 16, color: t.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall!
                .copyWith(color: t.text2),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: healthNumberColor(t),
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          child: Text(action),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Center(
      child: CircularProgressIndicator(
        semanticsLabel: context.l10n.foodLoading,
      ),
    ),
  );
}

/// The plate while it has food on it: how many items and their totals, and
/// the way to review and log it. A dark bar in Day; in Night a surface
/// raised toward the health colour, with a health edge.
class _PlateBar extends StatelessWidget {
  const _PlateBar({
    required this.count,
    required this.totals,
    required this.onReview,
  });

  final int count;
  final Nutrients totals;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final night = t.isNight;
    // Day inverts the page (dark bar, light text) and borrows the Night
    // accent for its button, which reads on a dark surface.
    final fill = night ? Color.lerp(t.surface, t.areaHealth, 0.12)! : t.text;
    final ink = night ? t.text : t.bg;
    final ink2 = night ? t.text2 : Color.lerp(t.bg, t.text, 0.22)!;
    final button = night ? t.areaHealth : AppTokens.night.areaHealth;
    final onButton = night ? t.onMana : AppTokens.night.onMana;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(18),
          border: night
              ? Border.all(color: t.areaHealth.withValues(alpha: 0.35))
              : null,
          boxShadow: night
              ? null
              : [
                  BoxShadow(
                    color: t.shadow.withValues(alpha: 0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.foodPlateItems(count),
                        style: Theme.of(context).textTheme.titleSmall!
                            .copyWith(color: ink),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.foodTotals(totals),
                        style: context.textStyles.stat.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: ink2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: button,
                  foregroundColor: onButton,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                onPressed: onReview,
                child: Text(l10n.foodReview),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
