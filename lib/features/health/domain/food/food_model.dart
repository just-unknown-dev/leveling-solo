import 'package:flutter/foundation.dart';

/// Energy and macros of an amount of food. Grams except [kcal].
@immutable
class Nutrients {
  const Nutrients({
    this.kcal = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber = 0,
  });

  static const Nutrients zero = Nutrients();

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  /// These values (per 100 g) for [grams] of food.
  Nutrients forGrams(double grams) => scaled(grams / 100);

  Nutrients scaled(double factor) => Nutrients(
    kcal: kcal * factor,
    protein: protein * factor,
    carbs: carbs * factor,
    fat: fat * factor,
    fiber: fiber * factor,
  );

  Nutrients operator +(Nutrients other) => Nutrients(
    kcal: kcal + other.kcal,
    protein: protein + other.protein,
    carbs: carbs + other.carbs,
    fat: fat + other.fat,
    fiber: fiber + other.fiber,
  );

  static Nutrients sum(Iterable<Nutrients> all) =>
      all.fold(zero, (total, n) => total + n);

  @override
  bool operator ==(Object other) =>
      other is Nutrients &&
      other.kcal == kcal &&
      other.protein == protein &&
      other.carbs == carbs &&
      other.fat == fat &&
      other.fiber == fiber;

  @override
  int get hashCode => Object.hash(kcal, protein, carbs, fat, fiber);

  @override
  String toString() =>
      'Nutrients(kcal: $kcal, protein: $protein, carbs: $carbs, '
      'fat: $fat, fiber: $fiber)';
}

/// How an amount of food is measured. Every food can be measured in
/// [gram]s; the others are offered where natural, each with its own weight
/// for that food ([FoodUnit.grams]).
enum FoodUnitKind {
  gram,

  /// Millilitres, for drinks (weighed as 1 ml = 1 g).
  ml,

  /// Sizes of foods eaten whole (an apple, an egg).
  small,
  medium,
  large,

  /// One of something: a roti, an idli, a dosa, a samosa.
  piece,

  /// Indian household measures.
  katori,
  bowl,
  plate,
  cup,
  glass,
  tbsp,
  tsp,
  slice,
  scoop;

  /// Stable id used in data files and stored entries.
  String get id => name;

  static FoodUnitKind? fromId(String? id) {
    for (final kind in values) {
      if (kind.name == id) return kind;
    }
    return null;
  }

  /// Weighed directly: the amount is a number of grams or millilitres.
  bool get isWeight => this == gram || this == ml;

  /// A size of a food eaten whole (small, medium or large).
  bool get isSize => this == small || this == medium || this == large;
}

/// One way to measure a food: [grams] per one [kind] (1 for grams/ml).
@immutable
class FoodUnit {
  const FoodUnit(this.kind, this.grams);

  static const FoodUnit gram = FoodUnit(FoodUnitKind.gram, 1);
  static const FoodUnit ml = FoodUnit(FoodUnitKind.ml, 1);

  final FoodUnitKind kind;
  final double grams;

  @override
  bool operator ==(Object other) =>
      other is FoodUnit && other.kind == kind && other.grams == grams;

  @override
  int get hashCode => Object.hash(kind, grams);
}

/// Shelves of the food library (and filters in the add-food screen).
enum FoodCategory {
  breakfast,
  breadsRice,
  dals,
  curries,
  southIndian,
  snacks,
  sweets,
  drinks,
  fruitsVeg,
  protein,
  global;

  static FoodCategory? fromId(String? id) {
    for (final c in values) {
      if (c.name == id) return c;
    }
    return null;
  }
}

/// Where a food comes from.
enum FoodSource {
  /// The built-in library (assets/data/health/foods.json).
  library,

  /// One the user created (synced across their devices).
  custom,
}

/// A food that can be logged: values per 100 g and the ways to measure it.
@immutable
class FoodDef {
  const FoodDef({
    required this.id,
    required this.name,
    required this.per100,
    this.aliases = const [],
    this.category = FoodCategory.global,
    this.units = const [FoodUnit.gram],
    this.defaultUnit = FoodUnitKind.gram,
    this.defaultQty = 100,
    this.source = FoodSource.library,
  });

  /// Library ids are stable slugs (`poha`, `aloo_paratha`); custom foods
  /// use `custom:<uid>`.
  final String id;
  final String name;

  /// Other names people search for: Hindi words, spellings, script.
  final List<String> aliases;
  final FoodCategory category;

  /// Values for 100 g (or 100 ml) of the food as eaten.
  final Nutrients per100;

  /// The ways to measure it; always includes grams or millilitres.
  final List<FoodUnit> units;

  /// The unit and amount offered first: 100 g, or 1 medium / 1 piece.
  final FoodUnitKind defaultUnit;
  final double defaultQty;
  final FoodSource source;

  /// The measure for [kind], if this food offers it.
  FoodUnit? unit(FoodUnitKind kind) {
    for (final u in units) {
      if (u.kind == kind) return u;
    }
    return null;
  }

  FoodUnit get defaultMeasure =>
      unit(defaultUnit) ?? (units.isEmpty ? FoodUnit.gram : units.first);
}

/// One food on the plate being logged, with its amount.
@immutable
class PlateItem {
  const PlateItem._({
    required this.name,
    required this.unit,
    required this.qty,
    required this.grams,
    required this.nutrients,
    this.food,
  });

  /// [qty] of [unit] (defaults to the food's default measure).
  factory PlateItem.of(FoodDef food, {FoodUnit? unit, double? qty}) {
    final measure = unit ?? food.defaultMeasure;
    final amount = qty ?? (unit == null ? food.defaultQty : 1);
    final grams = measure.grams * amount;
    return PlateItem._(
      food: food,
      name: food.name,
      unit: measure,
      qty: amount,
      grams: grams,
      nutrients: food.per100.forGrams(grams),
    );
  }

  /// A one-off entry with values typed in (no library food behind it).
  factory PlateItem.quick({
    required String name,
    required Nutrients nutrients,
  }) => PlateItem._(
    name: name,
    unit: FoodUnit.gram,
    qty: 0,
    grams: 0,
    nutrients: nutrients,
  );

  /// The library or custom food, or null for a quick entry.
  final FoodDef? food;
  final String name;
  final FoodUnit unit;
  final double qty;

  /// Total weight eaten (0 for a quick entry).
  final double grams;
  final Nutrients nutrients;

  bool get isQuick => food == null;

  /// The same food with another amount.
  PlateItem withAmount(FoodUnit unit, double qty) {
    final f = food;
    if (f == null) return this;
    return PlateItem.of(f, unit: unit, qty: qty);
  }
}
