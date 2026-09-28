import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

import '../data/saved_meal.dart';
import 'food/food_model.dart';
import 'health_framework.dart';

/// Which days a change to the meal plan applies to.
enum MealPlanScope {
  /// The repeating weekly plan: every week on that weekday.
  everyWeek,

  /// Only the one date (a one-day change on top of the weekly plan).
  thisDay,
}

/// Where a day's planned meal comes from.
enum PlanSource {
  /// The repeating weekly plan.
  weekly,

  /// A one-day change for that date.
  day,
}

/// Meal types in the order they are eaten: "next meal", day views and
/// reminders follow it.
const List<MealType> mealsInEatingOrder = [
  MealType.breakfast,
  MealType.lunch,
  MealType.snack,
  MealType.dinner,
];

/// Limits shared by the controller, the repository and firestore.rules.
abstract final class MealPlanLimits {
  /// Saved week templates a user can keep.
  static const int maxTemplates = 30;

  /// Template and grocery item names.
  static const int maxNameLength = 80;

  /// A grocery item's amount text ("2 kg", "1 pack").
  static const int maxAmountLength = 40;

  /// Encoded items of one planned meal (the saved-meal limit).
  static const int maxItemsLength = 8000;

  /// Encoded meals of one week template.
  static const int maxTemplateLength = 60000;
}

/// One meal planned on a date.
@immutable
class PlannedMeal {
  const PlannedMeal({
    required this.date,
    required this.mealType,
    required this.items,
    required this.source,
  });

  final LocalDate date;
  final MealType mealType;

  /// What is planned, as snapshots (food id, amount and values), never
  /// empty. Turn them into plate items with `MealPlanController.platesFor`
  /// once the food library is loaded.
  final List<SavedMealItem> items;
  final PlanSource source;

  /// Planned values (from the snapshots).
  Nutrients get totals => Nutrients.sum([for (final i in items) i.nutrients]);
}

/// Everything planned on one date.
@immutable
class DayPlan {
  const DayPlan({
    required this.date,
    this.meals = const {},
    this.changed = const {},
  });

  final LocalDate date;

  /// Planned meals by type; types with nothing planned are absent.
  final Map<MealType, PlannedMeal> meals;

  /// Meal types with a one-day change on this date, including meals cleared
  /// for just this day (absent from [meals]).
  final Set<MealType> changed;

  bool get isEmpty => meals.isEmpty;

  /// Planned meals in eating order.
  List<PlannedMeal> get ordered => [
    for (final type in mealsInEatingOrder) ?meals[type],
  ];

  /// Planned values for the whole day.
  Nutrients get totals =>
      Nutrients.sum([for (final m in meals.values) m.totals]);
}

/// Today's plan against today's log (the "Eat as planned" quest).
@immutable
class PlanProgress {
  const PlanProgress({
    this.planned = const {},
    this.logged = const {},
    this.next,
  });

  static const PlanProgress none = PlanProgress();

  /// Meal types planned today.
  final Set<MealType> planned;

  /// Planned types that have a logged meal of that type today (any food
  /// entry of that type counts, as planned or changed).
  final Set<MealType> logged;

  /// The first planned type still to log, in eating order.
  final MealType? next;

  bool get hasPlan => planned.isNotEmpty;
  bool get done => hasPlan && logged.containsAll(planned);

  @override
  bool operator ==(Object other) =>
      other is PlanProgress &&
      setEquals(other.planned, planned) &&
      setEquals(other.logged, logged) &&
      other.next == next;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(planned),
    Object.hashAllUnordered(logged),
    next,
  );
}

/// A saved week, to apply to the weekly plan later.
@immutable
class PlanTemplate {
  const PlanTemplate({
    required this.uid,
    required this.name,
    required this.mealCount,
    required this.updatedAt,
  });

  final String uid;
  final String name;

  /// Planned meals in the week it holds.
  final int mealCount;
  final DateTime updatedAt;
}

/// Sections of the grocery list.
enum GrocerySection {
  /// Foods bought as they are: fruit, milk, bread, paneer, eggs.
  buy,

  /// Dishes to cook, with how often they are planned.
  cook,

  /// Lines the user added.
  mine,
}

/// How much of a bought food a week needs: a count of a measure ("6"
/// bananas, "12 slices") or a weight or volume.
@immutable
class GroceryAmount {
  const GroceryAmount.count(double this.qty, FoodUnitKind this.unit)
    : grams = 0,
      liquid = false;

  const GroceryAmount.weight(this.grams, {this.liquid = false})
    : qty = null,
      unit = null;

  /// Pieces of [unit] (rounded up), for counted foods.
  final double? qty;
  final FoodUnitKind? unit;

  /// Grams (or millilitres when [liquid]), for everything else.
  final double grams;
  final bool liquid;

  bool get isCount => unit != null;

  /// Stable text of the amount, stored when a line is ticked so a later
  /// change to the plan shows the line unticked again.
  String get key => isCount
      ? 'n:${qty!.toStringAsFixed(1)}:${unit!.id}'
      : '${liquid ? 'ml' : 'g'}:${grams.round()}';

  @override
  bool operator ==(Object other) => other is GroceryAmount && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// One line of the grocery list.
@immutable
class GroceryLine {
  const GroceryLine({
    required this.key,
    required this.section,
    required this.name,
    this.foodId,
    this.amount,
    this.times = 0,
    this.note,
    this.checked = false,
    this.uid,
  });

  /// Stable key within the week: `f:<foodId>` (a food), `b:<name>` (bought
  /// as another item, like eggs), `q:<name>` (a quick item) or `c:<uuid>`
  /// (the user's own line).
  final String key;
  final GrocerySection section;

  /// Food name, "Eggs", or the user's text. Never translated.
  final String name;
  final String? foodId;

  /// For [GrocerySection.buy]: how much the week needs.
  final GroceryAmount? amount;

  /// For [GrocerySection.cook]: how many planned meals include it.
  final int times;

  /// For [GrocerySection.mine]: the amount the user typed, if any.
  final String? note;
  final bool checked;

  /// The stored record behind the line (ticked or the user's own), if any.
  final String? uid;
}

/// The grocery list of one week, from [from] (today, or the Monday of a
/// later week) to Sunday.
@immutable
class GroceryList {
  const GroceryList({
    required this.week,
    required this.from,
    this.buy = const [],
    this.cook = const [],
    this.mine = const [],
  });

  final IsoWeek week;
  final LocalDate from;
  final List<GroceryLine> buy;
  final List<GroceryLine> cook;
  final List<GroceryLine> mine;

  LocalDate get to => week.sunday;
  bool get isEmpty => buy.isEmpty && cook.isEmpty && mine.isEmpty;
}

/// The effective plan of [date] from its weekday's meals in the weekly plan
/// ([weekly]) and the date's one-day changes ([dayChanges]).
///
/// A one-day change replaces the weekly meal; a change to an empty list
/// clears the meal for that day (it is in [DayPlan.changed] but not in
/// [DayPlan.meals]). Meals without a change follow the weekly plan; an
/// empty weekly meal counts as nothing planned.
DayPlan resolveDayPlan(
  LocalDate date, {
  Map<MealType, List<SavedMealItem>> weekly = const {},
  Map<MealType, List<SavedMealItem>> dayChanges = const {},
}) {
  final meals = <MealType, PlannedMeal>{};
  final changed = <MealType>{};
  for (final type in MealType.values) {
    final change = dayChanges[type];
    if (change != null) {
      changed.add(type);
      if (change.isNotEmpty) {
        meals[type] = PlannedMeal(
          date: date,
          mealType: type,
          items: List.unmodifiable(change),
          source: PlanSource.day,
        );
      }
      continue;
    }
    final base = weekly[type];
    if (base != null && base.isNotEmpty) {
      meals[type] = PlannedMeal(
        date: date,
        mealType: type,
        items: List.unmodifiable(base),
        source: PlanSource.weekly,
      );
    }
  }
  return DayPlan(
    date: date,
    meals: Map.unmodifiable(meals),
    changed: Set.unmodifiable(changed),
  );
}
