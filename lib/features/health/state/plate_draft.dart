import 'dart:math' as math;

import 'package:just_signals/just_signals.dart';

import '../data/health_repository.dart';
import '../domain/food/food_model.dart';
import '../domain/health_framework.dart';

/// The plate being put together in the add-food flow: its items and the
/// meal it will be logged as. Shared by the search screen and the plate
/// review; nothing is stored until the plate is logged.
class PlateDraft {
  PlateDraft({required MealType mealType})
    : mealType = Signal<MealType>(mealType) {
    // Another meal is a change to the plate, even if later changed back.
    this.mealType.addListener(() => _prefilled = null);
  }

  /// The foods on the plate, in the order they were added.
  final Signal<List<PlateItem>> items = Signal<List<PlateItem>>(const []);
  final Signal<MealType> mealType;

  bool get isEmpty => items.value.isEmpty;
  int get length => items.value.length;

  /// The list [prefill] put on the plate, until the meal changes; null when
  /// never prefilled. Every change to the items assigns a new list.
  List<PlateItem>? _prefilled;

  /// Prefilled (a planned meal) and not changed since: leaving it loses
  /// nothing, so it needs no "Discard?". Any change to the items or the meal
  /// clears it, even one that is later undone by hand.
  bool get pristine => _prefilled != null && identical(items.value, _prefilled);

  /// Starts the plate with [all] (in order, as they are: no merging),
  /// replacing what was on it; the plate is [pristine] until changed.
  void prefill(Iterable<PlateItem> all) {
    final start = List<PlateItem>.unmodifiable(all);
    items.value = start;
    _prefilled = start;
  }

  /// Summed values of everything on the plate.
  Nutrients get totals =>
      Nutrients.sum([for (final item in items.value) item.nutrients]);

  /// Adds [item]. The same food in the same measure joins the item already
  /// on the plate (two rotis make "2 medium", not two rows).
  void add(PlateItem item) {
    final current = items.value;
    final food = item.food;
    if (food != null) {
      for (var i = 0; i < current.length; i++) {
        final other = current[i];
        if (other.food?.id != food.id || other.unit.kind != item.unit.kind) {
          continue;
        }
        final qty = FoodAmounts.clamp(other.unit, other.qty + item.qty);
        items.value = [...current]..[i] = other.withAmount(other.unit, qty);
        return;
      }
    }
    items.value = [...current, item];
  }

  void addAll(Iterable<PlateItem> all) {
    for (final item in all) {
      add(item);
    }
  }

  /// Swaps [old] (the same object that is on the plate) for [next].
  void replace(PlateItem old, PlateItem next) {
    final index = items.value.indexOf(old);
    if (index < 0) return;
    items.value = [...items.value]..[index] = next;
  }

  void remove(PlateItem item) => items.value = [...items.value]..remove(item);

  void clear() => items.value = const [];
}

/// Bounds and steps of food amounts, within what a food entry may store
/// ([HealthRepository]): at most 100 of a counted measure, 5,000 g or ml,
/// and never more than 5,000 g in all.
abstract final class FoodAmounts {
  /// Counted measures (pieces, katoris, sizes) move in halves.
  static const double countStep = 0.5;

  /// Grams and millilitres move in tens.
  static const double weightStep = 10;

  static double min(FoodUnit unit) => unit.kind.isWeight ? 1 : countStep;

  static double max(FoodUnit unit) {
    if (unit.kind.isWeight) return HealthRepository.maxWeightQty;
    final byWeight =
        (HealthRepository.maxGrams / unit.grams / countStep).floor() *
        countStep;
    return math.max(
      countStep,
      math.min(HealthRepository.maxUnitQty, byWeight.toDouble()),
    );
  }

  /// [qty] within [unit]'s bounds; counted measures snap to halves.
  static double clamp(FoodUnit unit, double qty) {
    final snapped = unit.kind.isWeight
        ? qty
        : (qty / countStep).round() * countStep;
    return snapped.clamp(min(unit), max(unit)).toDouble();
  }

  static double _step(FoodUnit unit) =>
      unit.kind.isWeight ? weightStep : countStep;

  /// The next amount up on the step grid ("1½" → "2", "105 g" → "110 g").
  static double stepUp(FoodUnit unit, double qty) {
    final step = _step(unit);
    final next = ((qty / step) + 1e-9).floor() * step + step;
    return next.clamp(min(unit), max(unit)).toDouble();
  }

  /// The next amount down on the step grid ("1½" → "1", "105 g" → "100 g").
  static double stepDown(FoodUnit unit, double qty) {
    final step = _step(unit);
    final next = ((qty / step) - 1e-9).ceil() * step - step;
    return next.clamp(min(unit), max(unit)).toDouble();
  }

  static bool canStepUp(FoodUnit unit, double qty) => qty < max(unit);

  /// Grams stop at one step (10 g) when stepping; typed amounts may go lower.
  static bool canStepDown(FoodUnit unit, double qty) =>
      qty > (unit.kind.isWeight ? weightStep : min(unit));
}
