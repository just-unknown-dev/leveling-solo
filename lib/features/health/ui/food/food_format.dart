import 'package:intl/intl.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/food/food_model.dart';

/// Words and numbers of the add-food flow: shelf names, measures ("1½
/// katori", "100 g") and nutrient amounts. Food names come from the data and
/// are never translated.
extension FoodFormat on AppLocalizations {
  String foodCategory(FoodCategory category) => switch (category) {
    FoodCategory.breakfast => foodCategoryBreakfast,
    FoodCategory.breadsRice => foodCategoryBreadsRice,
    FoodCategory.dals => foodCategoryDals,
    FoodCategory.curries => foodCategoryCurries,
    FoodCategory.southIndian => foodCategorySouthIndian,
    FoodCategory.snacks => foodCategorySnacks,
    FoodCategory.sweets => foodCategorySweets,
    FoodCategory.drinks => foodCategoryDrinks,
    FoodCategory.fruitsVeg => foodCategoryFruitsVeg,
    FoodCategory.protein => foodCategoryProtein,
    FoodCategory.global => foodCategoryGlobal,
  };

  /// The HUD line above a food's name: its shelf, or "My food".
  String foodShelf(FoodDef food) => food.source == FoodSource.custom
      ? foodCategoryMine
      : foodCategory(food.category);

  /// The word for [kind] after an amount of [qty] ("katori", "katoris").
  String foodUnitWord(FoodUnitKind kind, double qty) {
    // Plurals follow the whole amount: "½ katori", "1 katori", "1½ katoris".
    final count = qty > 1 ? 2 : 1;
    return switch (kind) {
      FoodUnitKind.gram => foodUnitGram,
      FoodUnitKind.ml => foodUnitMl,
      FoodUnitKind.small => foodUnitSmall(count),
      FoodUnitKind.medium => foodUnitMedium(count),
      FoodUnitKind.large => foodUnitLarge(count),
      FoodUnitKind.piece => foodUnitPiece(count),
      FoodUnitKind.katori => foodUnitKatori(count),
      FoodUnitKind.bowl => foodUnitBowl(count),
      FoodUnitKind.plate => foodUnitPlate(count),
      FoodUnitKind.cup => foodUnitCup(count),
      FoodUnitKind.glass => foodUnitGlass(count),
      FoodUnitKind.tbsp => foodUnitTbsp(count),
      FoodUnitKind.tsp => foodUnitTsp(count),
      FoodUnitKind.slice => foodUnitSlice(count),
      FoodUnitKind.scoop => foodUnitScoop(count),
    };
  }

  /// A measure's name on its own, for chips ("Katori", "Medium").
  String foodUnitName(FoodUnitKind kind) {
    final word = foodUnitWord(kind, 1);
    return word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);
  }

  /// [qty] as shown: whole numbers, halves as "½" ("1½"), grams whole.
  String foodQty(double qty, FoodUnitKind kind) {
    if (kind.isWeight) return _number(qty.roundToDouble(), 0);
    final whole = qty.floor();
    final part = qty - whole;
    if (part.abs() < 0.01) return _number(whole.toDouble(), 0);
    if ((part - 0.5).abs() < 0.01) return whole == 0 ? '½' : '$whole½';
    return _number(qty, 2);
  }

  /// "1½ katori", "100 g".
  String foodAmountOf(FoodUnitKind kind, double qty) =>
      foodAmount(foodQty(qty, kind), foodUnitWord(kind, qty));

  /// The total weight in the food's base measure: "150 g" or "250 ml".
  String foodWeight(double grams, {required bool liquid}) => foodAmountOf(
    liquid ? FoodUnitKind.ml : FoodUnitKind.gram,
    grams.roundToDouble(),
  );

  /// The item's amount: "1 katori", "100 g".
  String foodItemAmount(PlateItem item) =>
      foodAmountOf(item.unit.kind, item.qty);

  /// The amount with its weight for counted measures: "1 medium (80 g)";
  /// just "100 g" for weights.
  String foodItemAmountWithWeight(PlateItem item) {
    final amount = foodItemAmount(item);
    if (item.unit.kind.isWeight) return amount;
    return foodAmountWithWeight(
      amount,
      foodWeight(item.grams, liquid: isLiquid(item.food)),
    );
  }

  /// Grams of a nutrient: one decimal below 10 ("0.6", "2.5"), whole above.
  String foodGrams(double grams) =>
      grams < 9.95 ? _number(grams, 1) : _number(grams.roundToDouble(), 0);

  String foodKcal(double kcal) => commonKcal(kcal.round());

  /// A whole number with the locale's grouping ("1,354").
  String foodCount(num value) =>
      NumberFormat.decimalPattern(localeName).format(value.round());

  /// "612 kcal · 22 g protein · 14 g fibre".
  String foodTotals(Nutrients n) => foodTotalsSummary(
    foodCount(n.kcal),
    foodGrams(n.protein),
    foodGrams(n.fiber),
  );

  /// A food row's subtitle: "1 medium (80 g) · 232 kcal · 5 g protein · 2 g
  /// fibre"; a quick item has no amount.
  String foodItemSummary(PlateItem item) => [
    if (!item.isQuick) foodItemAmountWithWeight(item),
    foodKcal(item.nutrients.kcal),
    foodProteinAmount(foodGrams(item.nutrients.protein)),
    if (item.nutrients.fiber > 0)
      foodFibreAmount(foodGrams(item.nutrients.fiber)),
  ].join(' · ');

  /// "Per 100 g: 290 kcal · 6 g protein · 2.5 g fibre".
  String foodPer100(FoodDef food) {
    final n = food.per100;
    final values = [
      foodKcal(n.kcal),
      foodProteinAmount(foodGrams(n.protein)),
      foodFibreAmount(foodGrams(n.fiber)),
    ].join(' · ');
    return isLiquid(food) ? foodPer100ml(values) : foodPer100g(values);
  }

  String _number(double value, int maxDecimals) {
    final format = NumberFormat.decimalPattern(localeName)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = maxDecimals;
    return format.format(value);
  }
}

/// Measured in millilitres (drinks).
bool isLiquid(FoodDef? food) => food?.unit(FoodUnitKind.ml) != null;

/// The weight measure a food is weighed in: grams, or millilitres for
/// drinks.
FoodUnit baseUnitOf(FoodDef food) =>
    food.unit(FoodUnitKind.ml) ?? food.unit(FoodUnitKind.gram) ?? FoodUnit.gram;
