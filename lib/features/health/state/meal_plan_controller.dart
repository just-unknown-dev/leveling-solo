import 'dart:async';

import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../data/grocery_item.dart';
import '../data/meal_plan_repository.dart';
import '../data/meal_plan_slot.dart';
import '../data/meal_plan_template.dart';
import '../domain/food/food_catalog.dart';
import '../domain/food/food_model.dart';
import '../domain/grocery.dart';
import '../domain/health_framework.dart';
import '../domain/meal_plan.dart';
import 'food_catalog_store.dart';
import 'health_controller.dart';

export '../domain/meal_plan.dart';

/// The weekly meal plan, its one-day changes, saved week templates, the
/// grocery list and the diet preference. Nothing here earns XP: a planned
/// meal earns what any meal earns once it is logged.
///
/// CONTRACT: the public API below is what the UI builds on. Builder A owns
/// the implementation (and may add private members or constructor
/// parameters); signatures and documented behaviour stay as written.
///
/// Storage: each planned meal is a synced slot (see [MealPlanSlot]) of the
/// weekly plan (`w1`..`w7`) or of a date (`d<date>`); planned items are
/// snapshots ([SavedMealItem]) that turn into plate items only once the food
/// library has loaded ([platesFor]).
class MealPlanController {
  MealPlanController({
    required MealPlanRepository repository,
    required HealthController health,
    required FoodCatalogStore foods,
    required KvService kv,
    required Clock clock,
    required UuidV7 uuid,
    required String Function() ownerUid,
    SyncService? sync,
    Signal<LocalDate>? today,
  }) : _repo = repository,
       _health = health,
       _foods = foods,
       _kv = kv,
       _clock = clock,
       _uuid = uuid,
       _ownerUid = ownerUid,
       _sync = sync,
       today = today ?? Signal<LocalDate>(clock.today());

  final MealPlanRepository _repo;
  final HealthController _health;
  final FoodCatalogStore _foods;
  final KvService _kv;
  final Clock _clock;
  final UuidV7 _uuid;
  final String Function() _ownerUid;
  final SyncService? _sync;

  /// The app's current date ([AppLifecycleWatcher.today] in the app), which
  /// [todayPlan] and [todayProgress] follow as the day rolls over.
  final Signal<LocalDate> today;

  /// Any change to the plan, templates or grocery ticks (for widgets that
  /// read [dayPlan], [templates] or [groceryFor]).
  final Signal<int> revision = Signal<int>(0);

  /// Saved week templates, newest first.
  final Signal<List<PlanTemplate>> templates = Signal<List<PlanTemplate>>(
    const [],
  );

  /// The diet preference: library foods that don't fit it are hidden in
  /// search and the planner. `null` shows every food.
  final Signal<FoodDiet?> diet = Signal<FoodDiet?>(null);

  /// Live slots by uid (weekly meals and one-day changes).
  final Signal<Map<String, MealPlanSlot>> _slots =
      Signal<Map<String, MealPlanSlot>>(const {});

  late final Computed<DayPlan> _todayPlan = Computed(
    () => dayPlan(today.value),
  );

  late final Computed<PlanProgress> _todayProgress = Computed(() {
    final plan = todayPlan.value;
    final entries = _health.todayFood.value;
    if (plan.isEmpty) return PlanProgress.none;
    // Any entry of a planned type counts, as planned or changed (not the
    // meal group's type: a meal can mix types after edits).
    final eaten = {
      for (final entry in entries)
        if (entry.date == plan.date) entry.mealType,
    };
    final planned = plan.meals.keys.toSet();
    final logged = planned.intersection(eaten);
    return PlanProgress(
      planned: Set.unmodifiable(planned),
      logged: Set.unmodifiable(logged),
      next: plan.ordered
          .map((m) => m.mealType)
          .where((type) => !logged.contains(type))
          .firstOrNull,
    );
  });

  /// Today's plan; follows the day as it rolls over.
  Computed<DayPlan> get todayPlan => _todayPlan;

  /// Today's plan against today's food log.
  Computed<PlanProgress> get todayProgress => _todayProgress;

  LocalDate get _todayDate => _clock.today();

  /// Reads plan, templates, grocery items and the diet preference.
  Future<void> load() async {
    final slots = await _repo.liveSlots();
    final rows = await _repo.templates();
    final dietId = await _kv.readString(StorageKeys.healthDiet);
    _slots.value = Map.unmodifiable({for (final s in slots) s.uid: s});
    templates.value = _templatesOf(rows);
    diet.value = FoodDiet.fromId(dietId);
    revision.value++;
  }

  /// Whether anything is planned in the weekly plan or on a date from today
  /// on (for empty states).
  bool get hasPlan {
    final today = _todayDate;
    return _slots.value.values.any((slot) {
      if (slot.items.isEmpty) return false;
      final date = slot.date;
      return slot.isWeekly || (date != null && !date.isBefore(today));
    });
  }

  /// The effective plan of [date]: a one-day change for a meal replaces the
  /// weekly plan's meal (a change to nothing clears it for that day).
  DayPlan dayPlan(LocalDate date) {
    final slots = _slots.value;
    final weeklyKey = MealPlanSlot.weeklyKey(date.weekday);
    final dayKey = MealPlanSlot.dayKey(date);
    return resolveDayPlan(
      date,
      weekly: {
        for (final meal in MealType.values)
          if (slots[MealPlanSlot.uidFor(weeklyKey, meal)] case final slot?)
            meal: slot.items,
      },
      dayChanges: {
        for (final meal in MealType.values)
          if (slots[MealPlanSlot.uidFor(dayKey, meal)] case final slot?)
            meal: slot.items,
      },
    );
  }

  /// The effective plans of the seven days of [week], Monday first.
  List<DayPlan> weekPlan(IsoWeek week) => [
    for (var i = 0; i < 7; i++) dayPlan(week.monday.addDays(i)),
  ];

  // --- Editing ---

  /// Plans [items] as [meal] on [date]. [MealPlanScope.everyWeek] writes the
  /// weekly plan for that weekday and drops [date]'s one-day change for the
  /// meal (so the edit shows); [MealPlanScope.thisDay] writes a one-day
  /// change. Empty [items] clears the meal (see [clearMeal]). Dates before
  /// today are read-only (throws [StateError]).
  Future<void> setMeal(
    LocalDate date,
    MealType meal,
    List<PlateItem> items,
    MealPlanScope scope,
  ) async {
    _checkEditable(date);
    if (items.isEmpty) {
      await clearMeal(date, meal, scope);
      return;
    }
    final snapshot = [for (final item in items) SavedMealItem.fromPlate(item)];
    // Validate before any write, so a failure changes nothing.
    MealPlanRepository.checkItems(snapshot);
    final now = _clock.nowUtcIso();
    switch (scope) {
      case MealPlanScope.everyWeek:
        await _writeSlot(
          MealPlanSlot.weeklyKey(date.weekday),
          meal,
          snapshot,
          now,
        );
        await _repo.deleteSlot(_dayUid(date, meal), now);
      case MealPlanScope.thisDay:
        await _writeSlot(MealPlanSlot.dayKey(date), meal, snapshot, now);
    }
    await _afterPlanChange();
  }

  /// Clears [meal] on [date]: from the weekly plan, or for that day only.
  /// Returns an undo that puts back exactly what was there.
  ///
  /// From the weekly plan it also drops [date]'s one-day change for the
  /// meal (so the day shows it cleared); for that day only it writes a
  /// change to nothing (skipped when nothing is planned).
  Future<Future<void> Function()> clearMeal(
    LocalDate date,
    MealType meal,
    MealPlanScope scope,
  ) async {
    _checkEditable(date);
    return _clear(date, [meal], scope);
  }

  /// Clears every meal of [date] (weekly plan or that day only); returns an
  /// undo.
  Future<Future<void> Function()> clearDay(
    LocalDate date,
    MealPlanScope scope,
  ) async {
    _checkEditable(date);
    return _clear(date, MealType.values, scope);
  }

  Future<Future<void> Function()> _clear(
    LocalDate date,
    Iterable<MealType> meals,
    MealPlanScope scope,
  ) async {
    final now = _clock.nowUtcIso();
    final plan = dayPlan(date);
    // Every touched slot as it was (null: absent or tombstoned).
    final before = <String, MealPlanSlot?>{};
    for (final meal in meals) {
      switch (scope) {
        case MealPlanScope.everyWeek:
          for (final uid in [
            _weeklyUid(date.weekday, meal),
            _dayUid(date, meal),
          ]) {
            final live = await _repo.slot(uid);
            if (live == null) continue;
            before[uid] = live;
            await _repo.deleteSlot(uid, now);
          }
        case MealPlanScope.thisDay:
          if (!plan.meals.containsKey(meal)) continue;
          final uid = _dayUid(date, meal);
          before[uid] = await _repo.slot(uid);
          await _writeSlot(MealPlanSlot.dayKey(date), meal, const [], now);
      }
    }
    if (before.isEmpty) return () async {};
    await _afterPlanChange();
    return () => _putBack(before);
  }

  /// Restores slots to [before]: live ones are saved again (reviving or
  /// overwriting), absent ones are deleted.
  Future<void> _putBack(Map<String, MealPlanSlot?> before) async {
    final now = _clock.nowUtcIso();
    for (final MapEntry(key: uid, value: slot) in before.entries) {
      if (slot == null) {
        await _repo.deleteSlot(uid, now);
      } else {
        await _repo.saveSlot(slot.withMeta(updatedAt: now, clearDeleted: true));
      }
    }
    await _afterPlanChange();
  }

  /// Drops [date]'s one-day changes (all meals, or just [meal]) so the day
  /// follows the weekly plan again.
  Future<void> resetDay(LocalDate date, {MealType? meal}) async {
    _checkEditable(date);
    final now = _clock.nowUtcIso();
    var changed = false;
    for (final type in meal == null ? MealType.values : [meal]) {
      final uid = _dayUid(date, type);
      if (await _repo.slot(uid) == null) continue;
      await _repo.deleteSlot(uid, now);
      changed = true;
    }
    if (changed) await _afterPlanChange();
  }

  /// Copies [from]'s plan (every meal, or just [only]) onto [targets],
  /// replacing what they had: with [MealPlanScope.everyWeek] onto the
  /// targets' weekdays in the weekly plan, otherwise as one-day changes.
  /// Meals [from] lacks are cleared on the targets (whole-day copy only).
  ///
  /// Like [setMeal], an every-week copy drops the targets' one-day changes
  /// for the copied meals. Targets before today throw [StateError] (and
  /// nothing is copied).
  Future<void> copyDay(
    LocalDate from,
    Iterable<LocalDate> targets,
    MealPlanScope scope, {
    MealType? only,
  }) async {
    final dates = targets.toSet().toList()..sort();
    dates.forEach(_checkEditable);
    if (dates.isEmpty) return;
    final source = dayPlan(from);
    final meals = only == null ? MealType.values : [only];
    final now = _clock.nowUtcIso();
    for (final target in dates) {
      final current = dayPlan(target);
      for (final meal in meals) {
        final items = source.meals[meal]?.items;
        if (items == null && only != null) continue;
        switch (scope) {
          case MealPlanScope.everyWeek:
            if (items != null) {
              await _writeSlot(
                MealPlanSlot.weeklyKey(target.weekday),
                meal,
                items,
                now,
              );
            } else {
              await _repo.deleteSlot(_weeklyUid(target.weekday, meal), now);
            }
            await _repo.deleteSlot(_dayUid(target, meal), now);
          case MealPlanScope.thisDay:
            if (items != null) {
              await _writeSlot(MealPlanSlot.dayKey(target), meal, items, now);
            } else if (current.meals.containsKey(meal)) {
              await _writeSlot(
                MealPlanSlot.dayKey(target),
                meal,
                const [],
                now,
              );
            }
        }
      }
    }
    await _afterPlanChange();
  }

  // --- Templates ---

  /// Saves the effective plan of [week] (weekly plan plus that week's
  /// one-day changes) as a template. Throws [ArgumentError] for a bad name
  /// or when [MealPlanLimits.maxTemplates] is reached.
  Future<PlanTemplate> saveWeekAsTemplate(String name, IsoWeek week) async {
    final cleaned = name.trim();
    MealPlanRepository.checkName(cleaned);
    final live = await _repo.templates();
    if (live.length >= MealPlanLimits.maxTemplates) {
      throw ArgumentError(
        'At most ${MealPlanLimits.maxTemplates} templates can be saved',
      );
    }
    final slots = <int, Map<MealType, List<SavedMealItem>>>{
      for (final day in weekPlan(week))
        if (!day.isEmpty)
          day.date.weekday: {
            for (final meal in day.ordered) meal.mealType: meal.items,
          },
    };
    final now = _clock.nowUtcIso();
    final saved = await _repo.saveTemplate(
      MealPlanTemplate(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        name: cleaned,
        slots: slots,
      ),
    );
    await _afterTemplateChange();
    return _templateOf(saved);
  }

  /// Replaces the weekly plan with template [uid]. With [resetChangedDays],
  /// one-day changes from today on are dropped too.
  ///
  /// Weekly meals the template lacks are cleared. Throws [StateError] when
  /// the template does not exist.
  Future<void> applyTemplate(String uid, {bool resetChangedDays = true}) async {
    final template = await _repo.template(uid);
    if (template == null) throw StateError('No template $uid');
    final now = _clock.nowUtcIso();
    for (var weekday = 1; weekday <= 7; weekday++) {
      for (final meal in MealType.values) {
        final items = template.slots[weekday]?[meal];
        if (items != null && items.isNotEmpty) {
          await _writeSlot(MealPlanSlot.weeklyKey(weekday), meal, items, now);
        } else {
          await _repo.deleteSlot(_weeklyUid(weekday, meal), now);
        }
      }
    }
    if (resetChangedDays) {
      final today = _todayDate;
      for (final slot in await _repo.liveSlots()) {
        final date = slot.date;
        if (date != null && !date.isBefore(today)) {
          await _repo.deleteSlot(slot.uid, now);
        }
      }
    }
    await _afterPlanChange();
  }

  /// Renames template [uid]. Throws [ArgumentError] for a bad name and
  /// [StateError] when the template does not exist.
  Future<void> renameTemplate(String uid, String name) async {
    final cleaned = name.trim();
    MealPlanRepository.checkName(cleaned);
    final template = await _repo.template(uid);
    if (template == null) throw StateError('No template $uid');
    if (template.name == cleaned) return;
    await _repo.saveTemplate(
      template.renamed(cleaned, updatedAt: _clock.nowUtcIso()),
    );
    await _afterTemplateChange();
  }

  /// Deletes template [uid] (undo with [restoreTemplate]).
  Future<void> deleteTemplate(String uid) async {
    await _repo.deleteTemplate(uid, _clock.nowUtcIso());
    await _afterTemplateChange();
  }

  /// Undoes [deleteTemplate]. Throws [ArgumentError] when
  /// [MealPlanLimits.maxTemplates] live templates exist meanwhile.
  Future<void> restoreTemplate(String uid) async {
    final live = await _repo.templates();
    if (live.any((t) => t.uid == uid)) return;
    if (live.length >= MealPlanLimits.maxTemplates) {
      throw ArgumentError(
        'At most ${MealPlanLimits.maxTemplates} templates can be saved',
      );
    }
    if (await _repo.restoreTemplate(uid, _clock.nowUtcIso())) {
      await _afterTemplateChange();
    }
  }

  // --- Logging ---

  /// [meal]'s planned items as plate items, rebuilt from the current food
  /// library (waits for it to load, so food ids are never lost).
  ///
  /// Library and custom foods give current values in the planned unit and
  /// quantity; items whose food is gone become quick items with the
  /// planned values. Should the library fail to load, items keep their food
  /// id and planned values (a food rebuilt from the snapshot).
  Future<List<PlateItem>> platesFor(PlannedMeal meal) async {
    final catalog = await _foods.ensureLoaded();
    final loaded = _foods.isLoaded;
    return [
      for (final item in meal.items)
        item.toPlate(
          item.foodId == null ? null : _food(catalog, item, loaded: loaded),
        ),
    ];
  }

  FoodDef? _food(
    FoodCatalog catalog,
    SavedMealItem item, {
    required bool loaded,
  }) {
    final id = item.foodId!;
    final found = catalog.byId(id) ?? _health.customFood(id);
    if (found != null || loaded) return found;
    return _snapshotFood(item);
  }

  /// A food carrying [item]'s own planned values (only while the library is
  /// unavailable), so logging keeps the food id and amount.
  static FoodDef? _snapshotFood(SavedMealItem item) {
    final id = item.foodId;
    if (id == null || item.grams <= 0) return null;
    final unit = item.unit ?? FoodUnitKind.gram;
    final base = unit == FoodUnitKind.ml ? FoodUnit.ml : FoodUnit.gram;
    final measure = unit.isWeight || item.qty <= 0
        ? base
        : FoodUnit(unit, item.grams / item.qty);
    return FoodDef(
      id: id,
      name: item.name,
      per100: item.nutrients.scaled(100 / item.grams),
      units: [base, if (measure != base) measure],
      defaultUnit: measure.kind,
      defaultQty: measure == base ? item.grams : item.qty,
    );
  }

  /// Logs today's planned [meal] as planned (one meal log, as [meal]).
  /// Returns the new meal id (for undo via `HealthController.deleteMeal`).
  /// Throws [StateError] when nothing is planned for [meal] today.
  Future<String> logPlanned(MealType meal) async {
    final date = _todayDate;
    final planned = dayPlan(date).meals[meal];
    if (planned == null) {
      throw StateError('Nothing planned for ${meal.name} on $date');
    }
    final plates = await platesFor(planned);
    return _health.logPlate(plates, mealType: meal, date: date);
  }

  // --- Grocery ---

  /// The week to shop for: this week, or next week on Saturday and Sunday.
  IsoWeek get shoppingWeek {
    final today = _todayDate;
    final week = IsoWeek.of(today);
    return today.weekday >= DateTime.saturday ? week.next : week;
  }

  /// The grocery list of [week] (from today when [week] is the current
  /// week). Waits for the food library.
  Future<GroceryList> groceryFor(IsoWeek week) async {
    final catalog = await _foods.ensureLoaded();
    final today = _todayDate;
    final from = week.monday.isBefore(today) ? today : week.monday;
    final days = [
      for (var d = from; !d.isAfter(week.sunday); d = d.addDays(1)) dayPlan(d),
    ];
    return Grocery.build(
      week: week,
      from: from,
      days: days,
      lookup: (id) => catalog.byId(id) ?? _health.customFood(id),
      stored: await _repo.groceryItems(week.key),
    );
  }

  /// Ticks or unticks [line] of [week]'s list.
  ///
  /// A derived line's tick remembers its amount, so a later change to the
  /// plan shows the line unticked again.
  Future<void> setGroceryChecked(
    IsoWeek week,
    GroceryLine line,
    bool checked,
  ) async {
    final uid = GroceryItem.uidFor(week.key, line.key);
    final existing = await _repo.groceryItem(uid, includeDeleted: true);
    final now = _clock.nowUtcIso();
    if (line.section == GrocerySection.mine) {
      // The user's own line: only while it exists.
      if (existing == null || existing.isDeleted) return;
      await _repo.saveGroceryItem(
        existing.withChecked(checked, updatedAt: now),
      );
    } else {
      await _repo.saveGroceryItem(
        GroceryItem(
          uid: uid,
          ownerUid: existing?.ownerUid ?? _ownerUid(),
          createdAt: existing?.createdAt ?? now,
          updatedAt: now,
          week: week.key,
          lineKey: line.key,
          amount: line.amount?.key,
          checked: checked,
        ),
      );
    }
    _afterGroceryChange();
  }

  /// Adds a line of the user's own to [week]'s list.
  ///
  /// Throws [ArgumentError] for a blank or too long name
  /// ([MealPlanLimits.maxNameLength]) or amount
  /// ([MealPlanLimits.maxAmountLength]).
  Future<void> addGroceryItem(
    IsoWeek week,
    String name, {
    String? amount,
  }) async {
    final cleaned = name.trim();
    MealPlanRepository.checkName(cleaned);
    final note = amount?.trim();
    final lineKey = Grocery.userKey(_uuid.next());
    final now = _clock.nowUtcIso();
    await _repo.saveGroceryItem(
      GroceryItem(
        uid: GroceryItem.uidFor(week.key, lineKey),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        week: week.key,
        lineKey: lineKey,
        name: cleaned,
        amount: note == null || note.isEmpty ? null : note,
      ),
    );
    _afterGroceryChange();
  }

  /// Removes one of the user's own lines; returns an undo.
  Future<Future<void> Function()> deleteGroceryItem(String uid) async {
    if (await _repo.groceryItem(uid) == null) return () async {};
    await _repo.deleteGroceryItem(uid, _clock.nowUtcIso());
    _afterGroceryChange();
    return () async {
      if (await _repo.restoreGroceryItem(uid, _clock.nowUtcIso())) {
        _afterGroceryChange();
      }
    };
  }

  // --- Diet ---

  /// Sets (or clears, with `null`) the diet preference. Synced.
  ///
  /// Clearing stores an empty value rather than deleting the setting, so
  /// the change reaches the user's other devices too.
  Future<void> setDiet(FoodDiet? diet) async {
    this.diet.value = diet;
    await _kv.writeString(StorageKeys.healthDiet, diet?.id ?? '');
    _push();
  }

  // --- Internals ---

  void _checkEditable(LocalDate date) {
    if (date.isBefore(_todayDate)) {
      throw StateError('Days before today are read-only ($date)');
    }
  }

  static String _weeklyUid(int weekday, MealType meal) =>
      MealPlanSlot.uidFor(MealPlanSlot.weeklyKey(weekday), meal);

  static String _dayUid(LocalDate date, MealType meal) =>
      MealPlanSlot.uidFor(MealPlanSlot.dayKey(date), meal);

  /// Writes (or revives) the slot of [meal] under [key].
  Future<void> _writeSlot(
    String key,
    MealType meal,
    List<SavedMealItem> items,
    String now,
  ) async {
    final uid = MealPlanSlot.uidFor(key, meal);
    final existing = await _repo.slot(uid, includeDeleted: true);
    await _repo.saveSlot(
      MealPlanSlot(
        uid: uid,
        ownerUid: existing?.ownerUid ?? _ownerUid(),
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
        key: key,
        mealType: meal,
        items: List.unmodifiable(items),
      ),
    );
  }

  Future<void> _afterPlanChange() async {
    final slots = await _repo.liveSlots();
    _slots.value = Map.unmodifiable({for (final s in slots) s.uid: s});
    revision.value++;
    _push();
  }

  Future<void> _afterTemplateChange() async {
    templates.value = _templatesOf(await _repo.templates());
    revision.value++;
    _push();
  }

  void _afterGroceryChange() {
    revision.value++;
    _push();
  }

  void _push() {
    final sync = _sync;
    if (sync != null) unawaited(sync.pushAll());
  }

  static List<PlanTemplate> _templatesOf(List<MealPlanTemplate> rows) {
    final sorted = [...rows]
      ..sort((a, b) {
        final byCreated = b.createdAt.compareTo(a.createdAt);
        return byCreated != 0 ? byCreated : b.uid.compareTo(a.uid);
      });
    return List.unmodifiable(sorted.map(_templateOf));
  }

  static PlanTemplate _templateOf(MealPlanTemplate row) => PlanTemplate(
    uid: row.uid,
    name: row.name,
    mealCount: row.mealCount,
    updatedAt: DateTime.tryParse(row.updatedAt) ?? DateTime(1970),
  );
}
