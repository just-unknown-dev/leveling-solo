import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../../l10n/l10n.dart';
import '../../data/saved_meal.dart';
import '../../domain/food/food_model.dart';
import '../../domain/grocery.dart';
import '../../domain/meal_plan.dart';
import '../food/food_format.dart';

/// Words and numbers of the meal plan and the grocery list. Food names come
/// from the data and are never translated; dates and weekday names follow
/// the app's locale.
extension PlanFormat on AppLocalizations {
  /// A planned food in a list of names: "Rajma", or "2 Roti" when it is
  /// eaten in pieces and more (or less) than one is planned.
  String planItemName(SavedMealItem item) {
    final name = item.name.trim();
    final unit = item.unit;
    if (unit == null || !Grocery.isCounted(unit) || item.qty <= 0) return name;
    if ((item.qty - 1).abs() < 0.01) return name;
    return planItemCounted(foodQty(item.qty, unit), name);
  }

  /// "Rajma · Jeera rice · Cucumber".
  String planItemsSummary(Iterable<SavedMealItem> items) =>
      items.map(planItemName).join(' · ');

  /// "28 Sep – 4 Oct": the dates of [week].
  String planWeekRange(IsoWeek week) => planDateRange(
    DateFormat.MMMd().format(week.monday.toDateTime()),
    DateFormat.MMMd().format(week.sunday.toDateTime()),
  );

  /// "Week 40 · 28 Sep – 4 Oct".
  String planWeekTitle(IsoWeek week) =>
      planWeekLabel(week.week, planWeekRange(week));

  /// A weekday's full name ("Monday").
  String planWeekday(LocalDate date) =>
      DateFormat.EEEE().format(date.toDateTime());

  /// How much of a food to buy: "× 6" for pieces and sizes, "12 slices"
  /// for other counted measures, "750 g" / "1.5 kg" by weight and
  /// "750 ml" / "1.5 L" by volume.
  String groceryAmount(GroceryAmount amount) {
    final unit = amount.unit;
    if (unit != null) {
      final qty = amount.qty ?? 0;
      if (unit.isSize || unit == FoodUnitKind.piece) {
        return groceryTimes(foodCount(qty));
      }
      return foodAmountOf(unit, qty);
    }
    final grams = amount.grams;
    if (grams >= 1000) {
      final value = _decimal(grams / 1000);
      return amount.liquid ? groceryLitres(value) : groceryKg(value);
    }
    return foodWeight(grams, liquid: amount.liquid);
  }

  /// [value] with up to two decimals, in the locale's format.
  String _decimal(double value) {
    final format = NumberFormat.decimalPattern(localeName)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 2;
    return format.format(value);
  }
}
