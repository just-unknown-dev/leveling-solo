import 'package:leveling_core/leveling_core.dart';

import '../data/grocery_item.dart';
import '../data/saved_meal.dart';
import 'food/food_model.dart';
import 'meal_plan.dart';

/// Builds a week's grocery list from its planned days (pure; no storage).
///
/// * **Buy**: foods bought as they are ([FoodDef.buy]), summed over the
///   days: by the food, or by what it is bought as ("Eggs": pieces × each).
///   Foods whose default measure is counted (small, medium, large, piece,
///   slice) add up pieces whatever their size ("Banana × 6"); amounts in
///   other units convert by weight into that measure. Other foods add up
///   grams, or millilitres for drinks. Totals are rounded up
///   ([Grocery.roundUpCount], [Grocery.roundUpWeight]).
/// * **Cook**: dishes (foods without [FoodDef.buy], the user's own foods,
///   foods no longer in the library and quick items), with how many planned
///   meals include them.
/// * **Mine**: the user's own lines ([GroceryItem.isUserLine]).
///
/// A derived line shows ticked when its stored tick was made for the same
/// amount ([GroceryAmount.key]); a changed amount shows it unticked again.
abstract final class Grocery {
  /// Measures counted in pieces on the list.
  static bool isCounted(FoodUnitKind kind) =>
      kind.isSize || kind == FoodUnitKind.piece || kind == FoodUnitKind.slice;

  /// Most characters of a normalised name inside a line key.
  static const int maxKeyNameLength = 60;

  /// The line key of a food bought as itself or cooked (`f:<foodId>`).
  static String foodKey(String foodId) => 'f:$foodId';

  /// The line key of foods bought as [name] (`b:eggs`).
  static String buyAsKey(String name) => 'b:${keyName(name)}';

  /// The line key of a quick item (`q:<name>`).
  static String quickKey(String name) => 'q:${keyName(name)}';

  /// The line key of the user's own line [id] (`c:<uuid>`).
  static String userKey(String id) => '${GroceryItem.userLinePrefix}$id';

  /// [name] as it appears in a line key: lower case, single spaces, no `/`
  /// (a document id separator), at most [maxKeyNameLength] characters.
  static String keyName(String name) {
    final cleaned = name
        .toLowerCase()
        .replaceAll('/', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.length <= maxKeyNameLength
        ? cleaned
        : cleaned.substring(0, maxKeyNameLength).trimRight();
  }

  /// Whole pieces: [count] rounded up (tiny float error ignored).
  static double roundUpCount(double count) {
    if (count <= 0) return 0;
    final whole = (count - 1e-6).ceilToDouble();
    return whole < 1 ? 1 : whole;
  }

  /// Grams or millilitres rounded up to a shopping step: 10 up to 100, then
  /// 50 (so 12 g → 20 g, 1480 ml → 1500 ml).
  static double roundUpWeight(double grams) {
    if (grams <= 0) return 0;
    final step = grams <= 100 ? 10.0 : 50.0;
    return ((grams - 1e-6) / step).ceil() * step;
  }

  /// The list of [week] from [from] to Sunday: [days] are the effective day
  /// plans (days outside that range are ignored), [lookup] finds library
  /// and custom foods by id, and [stored] are the week's live ticks and
  /// lines.
  static GroceryList build({
    required IsoWeek week,
    required LocalDate from,
    required Iterable<DayPlan> days,
    required FoodDef? Function(String id) lookup,
    Iterable<GroceryItem> stored = const [],
  }) {
    final buys = <String, _Buy>{};
    final cooks = <String, _Cook>{};

    void cook(String key, String name, String? foodId, String mealKey) {
      (cooks[key] ??= _Cook(name, foodId)).meals.add(mealKey);
    }

    for (final day in days) {
      if (day.date.isBefore(from) || day.date.isAfter(week.sunday)) continue;
      for (final meal in day.ordered) {
        final mealKey = '${day.date.key}:${meal.mealType.name}';
        for (final item in meal.items) {
          final foodId = item.foodId;
          if (foodId == null) {
            final name = item.name.trim();
            if (keyName(name).isEmpty) continue;
            cook(quickKey(name), name, null, mealKey);
            continue;
          }
          final food = lookup(foodId);
          final buy = food?.buy;
          if (food == null || buy == null) {
            cook(
              foodKey(foodId),
              food?.name ?? item.name.trim(),
              foodId,
              mealKey,
            );
            continue;
          }
          _addBuy(buys, item, food, buy);
        }
      }
    }

    final ticks = {for (final s in stored) s.lineKey: s};

    GroceryLine derived({
      required String key,
      required GrocerySection section,
      required String name,
      String? foodId,
      GroceryAmount? amount,
      int times = 0,
    }) {
      final tick = ticks[key];
      return GroceryLine(
        key: key,
        section: section,
        name: name,
        foodId: foodId,
        amount: amount,
        times: times,
        checked: tick != null && tick.checked && tick.amount == amount?.key,
        uid: tick?.uid,
      );
    }

    final buyLines = [
      for (final MapEntry(:key, value: buy) in buys.entries)
        if (buy.amount case final amount?)
          derived(
            key: key,
            section: GrocerySection.buy,
            name: buy.name,
            foodId: buy.foodId,
            amount: amount,
          ),
    ]..sort((a, b) => _byName(a.name, b.name));

    final cookLines =
        [
          for (final MapEntry(:key, value: dish) in cooks.entries)
            derived(
              key: key,
              section: GrocerySection.cook,
              name: dish.name,
              foodId: dish.foodId,
              times: dish.meals.length,
            ),
        ]..sort((a, b) {
          final byTimes = b.times.compareTo(a.times);
          return byTimes != 0 ? byTimes : _byName(a.name, b.name);
        });

    final mine =
        [
          for (final s in stored)
            if (s.isUserLine) s,
        ]..sort((a, b) {
          final byTime = a.createdAt.compareTo(b.createdAt);
          return byTime != 0 ? byTime : a.uid.compareTo(b.uid);
        });

    return GroceryList(
      week: week,
      from: from,
      buy: List.unmodifiable(buyLines),
      cook: List.unmodifiable(cookLines),
      mine: List.unmodifiable([
        for (final s in mine)
          GroceryLine(
            key: s.lineKey,
            section: GrocerySection.mine,
            name: s.name ?? '',
            note: s.amount,
            checked: s.checked,
            uid: s.uid,
          ),
      ]),
    );
  }

  static void _addBuy(
    Map<String, _Buy> buys,
    SavedMealItem item,
    FoodDef food,
    FoodBuy buy,
  ) {
    // The planned amount in the food's current measures.
    final plate = item.toPlate(food);
    final as = buy.as?.trim();
    if (as != null && as.isNotEmpty) {
      final line = buys[buyAsKey(as)] ??= _Buy.count(as, FoodUnitKind.piece);
      line.count += _pieces(plate, food) * buy.each;
      return;
    }
    final measure = food.defaultMeasure;
    if (isCounted(measure.kind)) {
      final line = buys[foodKey(food.id)] ??= _Buy.count(
        food.name,
        measure.kind,
        foodId: food.id,
      );
      line.count += isCounted(plate.unit.kind)
          ? plate.qty
          : (measure.grams > 0 ? plate.grams / measure.grams : 0);
      return;
    }
    final line = buys[foodKey(food.id)] ??= _Buy.weight(
      food.name,
      liquid: food.unit(FoodUnitKind.ml) != null,
      foodId: food.id,
    );
    line.grams += plate.grams;
  }

  /// How many of [food]'s own measure [plate] holds, the measure
  /// [FoodBuy.each] counts per: the default measure, or the first household
  /// one when the default is a weight ("2 eggs per katori" of bhurji). Sizes
  /// and pieces count as pieces whatever their size; other amounts go by
  /// weight. One when the food has no such measure.
  static double _pieces(PlateItem plate, FoodDef food) {
    final measure = !food.defaultMeasure.kind.isWeight
        ? food.defaultMeasure
        : food.units.where((u) => !u.kind.isWeight).firstOrNull;
    if (measure == null || measure.grams <= 0) return 1;
    final kind = plate.unit.kind;
    if (kind == measure.kind || (isCounted(kind) && isCounted(measure.kind))) {
      return plate.qty;
    }
    return plate.grams / measure.grams;
  }

  static int _byName(String a, String b) =>
      a.toLowerCase().compareTo(b.toLowerCase());
}

/// A "Buy" line being summed.
class _Buy {
  _Buy.count(this.name, FoodUnitKind this.unit, {this.foodId}) : liquid = false;

  _Buy.weight(this.name, {required this.liquid, this.foodId}) : unit = null;

  final String name;
  final String? foodId;
  final FoodUnitKind? unit;
  final bool liquid;
  double count = 0;
  double grams = 0;

  /// The rounded-up amount; null when nothing is needed.
  GroceryAmount? get amount {
    final kind = unit;
    if (kind != null) {
      final pieces = Grocery.roundUpCount(count);
      return pieces > 0 ? GroceryAmount.count(pieces, kind) : null;
    }
    final weight = Grocery.roundUpWeight(grams);
    return weight > 0 ? GroceryAmount.weight(weight, liquid: liquid) : null;
  }
}

/// A "To cook" line being counted: the planned meals that include it.
class _Cook {
  _Cook(this.name, this.foodId);

  final String name;
  final String? foodId;
  final Set<String> meals = {};
}
