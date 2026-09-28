import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import '../domain/meal_plan.dart';
import 'grocery_item.dart';
import 'meal_plan_slot.dart';
import 'meal_plan_template.dart';
import 'saved_meal.dart';

/// The meal plan (weekly meals and one-day changes), week templates and
/// grocery list ticks and lines. Everything syncs; nothing earns XP (a
/// planned meal earns once it is logged, as a food entry).
///
/// Writes are validated against the cloud rules' bounds
/// ([MealPlanLimits]) and throw [ArgumentError] when out of range, because a
/// record the server rejects would stay stuck in the upload queue.
class MealPlanRepository implements SyncableRepository {
  MealPlanRepository(this._appDb);

  /// Most characters of a grocery line key.
  static const int maxLineKeyLength = 80;

  /// Valid ISO week keys (the same pattern as firestore.rules).
  static final RegExp weekPattern = RegExp(r'^[0-9]{4}-W[0-9]{2}$');

  final AppDatabase _appDb;
  final SyncTable<MealPlanSlot> _slots = SyncTable(
    MealPlanSlotTable(),
    collection: 'meal_plan_slots',
  );
  final SyncTable<MealPlanTemplate> _templates = SyncTable(
    MealPlanTemplateTable(),
    collection: 'meal_plan_templates',
  );
  final SyncTable<GroceryItem> _grocery = SyncTable(
    GroceryItemTable(),
    collection: 'grocery_items',
    indexes: [
      ['week'],
    ],
  );

  Future<void> ensureSchema() async {
    await _slots.create(_appDb.db);
    await _templates.create(_appDb.db);
    await _grocery.create(_appDb.db);
  }

  // --- Plan slots ---

  /// Every live slot (weekly meals and one-day changes).
  Future<List<MealPlanSlot>> liveSlots() => _slots.live(_appDb.db);

  Future<MealPlanSlot?> slot(String uid, {bool includeDeleted = false}) =>
      _slots.byUid(_appDb.db, uid, includeDeleted: includeDeleted);

  /// Creates [slot], or overwrites (and revives) the one with its uid.
  Future<MealPlanSlot> saveSlot(MealPlanSlot slot) {
    checkSlot(slot);
    return _slots.upsert(_appDb.db, slot);
  }

  /// Tombstones a slot (no-op when it is not live).
  Future<void> deleteSlot(String uid, String nowIso) =>
      _slots.softDelete(_appDb.db, uid, nowIso);

  // --- Templates ---

  /// Live templates (unordered).
  Future<List<MealPlanTemplate>> templates() => _templates.live(_appDb.db);

  Future<MealPlanTemplate?> template(
    String uid, {
    bool includeDeleted = false,
  }) => _templates.byUid(_appDb.db, uid, includeDeleted: includeDeleted);

  /// Creates [template], or overwrites the one with its uid.
  Future<MealPlanTemplate> saveTemplate(MealPlanTemplate template) {
    checkTemplate(template);
    return _templates.upsert(_appDb.db, template);
  }

  Future<void> deleteTemplate(String uid, String nowIso) =>
      _templates.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteTemplate]. Returns whether a template was restored.
  Future<bool> restoreTemplate(String uid, String nowIso) =>
      _templates.restore(_appDb.db, uid, nowIso);

  // --- Grocery items ---

  /// Live ticks and lines of the ISO week [week] (a `2026-W40` key).
  Future<List<GroceryItem>> groceryItems(String week) =>
      _grocery.live(_appDb.db, where: 'week = ${sqlString(week)}');

  Future<GroceryItem?> groceryItem(String uid, {bool includeDeleted = false}) =>
      _grocery.byUid(_appDb.db, uid, includeDeleted: includeDeleted);

  /// Creates [item], or overwrites (and revives) the one with its uid.
  Future<GroceryItem> saveGroceryItem(GroceryItem item) {
    checkGroceryItem(item);
    return _grocery.upsert(_appDb.db, item);
  }

  Future<void> deleteGroceryItem(String uid, String nowIso) =>
      _grocery.softDelete(_appDb.db, uid, nowIso);

  /// Undoes [deleteGroceryItem]. Returns whether the item was restored.
  Future<bool> restoreGroceryItem(String uid, String nowIso) =>
      _grocery.restore(_appDb.db, uid, nowIso);

  // --- Validation (mirrors firestore.rules) ---

  static void checkSlot(MealPlanSlot slot) {
    _require(MealPlanSlot.keyPattern.hasMatch(slot.key), 'key ${slot.key}');
    _require(
      slot.uid == MealPlanSlot.uidFor(slot.key, slot.mealType),
      'uid ${slot.uid}',
    );
    checkItems(slot.items);
  }

  /// Planned items fit one slot (the saved-meal limit).
  static void checkItems(List<SavedMealItem> items) => _require(
    SavedMeal.encodeItems(items).length <= MealPlanLimits.maxItemsLength,
    'too many items',
  );

  static void checkTemplate(MealPlanTemplate template) {
    checkName(template.name);
    _require(
      MealPlanTemplate.encodeSlots(template.slots).length <=
          MealPlanLimits.maxTemplateLength,
      'template too large',
    );
  }

  /// A template or grocery line name: not blank, at most
  /// [MealPlanLimits.maxNameLength] characters.
  static void checkName(String name) {
    _require(name.trim().isNotEmpty, 'empty name');
    _require(name.length <= MealPlanLimits.maxNameLength, 'name too long');
  }

  static void checkGroceryItem(GroceryItem item) {
    _require(weekPattern.hasMatch(item.week), 'week ${item.week}');
    _require(
      item.lineKey.isNotEmpty && item.lineKey.length <= maxLineKeyLength,
      'line key length',
    );
    _require(!item.lineKey.contains('/'), 'line key ${item.lineKey}');
    _require(
      item.uid == GroceryItem.uidFor(item.week, item.lineKey),
      'uid ${item.uid}',
    );
    final name = item.name;
    if (name != null) {
      _require(name.length <= MealPlanLimits.maxNameLength, 'name too long');
    }
    final amount = item.amount;
    if (amount != null) {
      _require(
        amount.length <= MealPlanLimits.maxAmountLength,
        'amount too long',
      );
    }
  }

  static void _require(bool ok, String message) {
    if (!ok) throw ArgumentError('Invalid meal plan record: $message');
  }

  // --- Sync ---

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'meal_plan_slots': _slots,
    'meal_plan_templates': _templates,
    'grocery_items': _grocery,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  /// Merges a downloaded record. These records never affect XP, so an
  /// applied document reports no XP dates.
  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) async {
    final table = _syncTables[collection];
    if (table == null) return null;
    final applied = await table.applyRemote(_appDb.db, data);
    return applied == null ? null : const {};
  }

  @override
  Future<List<SyncPush>> collectPending() async => [
    ...await _slots.pending(_appDb.db),
    ...await _templates.pending(_appDb.db),
    ...await _grocery.pending(_appDb.db),
  ];
}
