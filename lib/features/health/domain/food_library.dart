import '../../../l10n/l10n.dart';

/// A region/cuisine grouping used to filter the built-in food list.
enum FoodRegion {
  global,
  southAsian,
  eastAsian,
  mediterranean;

  String get title => switch (this) {
    FoodRegion.global => L10n.current.healthRegionGlobal,
    FoodRegion.southAsian => L10n.current.healthRegionSouthAsian,
    FoodRegion.eastAsian => L10n.current.healthRegionEastAsian,
    FoodRegion.mediterranean => L10n.current.healthRegionMediterranean,
  };
}

/// A curated reference food with per-serving macros.
class FoodItem {
  const FoodItem({
    required this.name,
    required this.calories,
    required this.protein,
    this.carbs = 0,
    this.fat = 0,
    this.serving = '1 serving',
    this.region = FoodRegion.global,
  });

  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String serving;
  final FoodRegion region;
}

/// A small, offline, curated food database to speed up logging. It is not
/// exhaustive — users can always add a manual entry with custom macros.
abstract final class FoodLibrary {
  static const List<FoodItem> items = [
    // --- Global staples ---
    FoodItem(
      name: 'Boiled egg',
      calories: 78,
      protein: 6,
      carbs: 1,
      fat: 5,
      serving: '1 large',
    ),
    FoodItem(
      name: 'Chicken breast',
      calories: 165,
      protein: 31,
      carbs: 0,
      fat: 4,
      serving: '100 g',
    ),
    FoodItem(
      name: 'Greek yogurt',
      calories: 100,
      protein: 17,
      carbs: 6,
      fat: 1,
      serving: '170 g',
    ),
    FoodItem(
      name: 'Banana',
      calories: 105,
      protein: 1,
      carbs: 27,
      fat: 0,
      serving: '1 medium',
    ),
    FoodItem(
      name: 'Apple',
      calories: 95,
      protein: 0,
      carbs: 25,
      fat: 0,
      serving: '1 medium',
    ),
    FoodItem(
      name: 'Oatmeal',
      calories: 150,
      protein: 5,
      carbs: 27,
      fat: 3,
      serving: '1 cup cooked',
    ),
    FoodItem(
      name: 'Almonds',
      calories: 164,
      protein: 6,
      carbs: 6,
      fat: 14,
      serving: '28 g',
    ),
    FoodItem(
      name: 'Whey protein shake',
      calories: 120,
      protein: 24,
      carbs: 3,
      fat: 2,
      serving: '1 scoop',
    ),
    FoodItem(
      name: 'Avocado',
      calories: 240,
      protein: 3,
      carbs: 12,
      fat: 22,
      serving: '1 medium',
    ),
    FoodItem(
      name: 'Salmon',
      calories: 208,
      protein: 20,
      carbs: 0,
      fat: 13,
      serving: '100 g',
    ),
    FoodItem(
      name: 'Brown rice',
      calories: 215,
      protein: 5,
      carbs: 45,
      fat: 2,
      serving: '1 cup cooked',
    ),
    FoodItem(
      name: 'Peanut butter',
      calories: 188,
      protein: 8,
      carbs: 6,
      fat: 16,
      serving: '2 tbsp',
    ),
    // --- South Asian ---
    FoodItem(
      name: 'Roti (whole wheat)',
      calories: 120,
      protein: 3,
      carbs: 18,
      fat: 3,
      serving: '1 roti',
      region: FoodRegion.southAsian,
    ),
    FoodItem(
      name: 'Dal (lentil curry)',
      calories: 180,
      protein: 12,
      carbs: 25,
      fat: 4,
      serving: '1 cup',
      region: FoodRegion.southAsian,
    ),
    FoodItem(
      name: 'Paneer',
      calories: 265,
      protein: 18,
      carbs: 4,
      fat: 21,
      serving: '100 g',
      region: FoodRegion.southAsian,
    ),
    FoodItem(
      name: 'Chana masala',
      calories: 210,
      protein: 11,
      carbs: 30,
      fat: 6,
      serving: '1 cup',
      region: FoodRegion.southAsian,
    ),
    FoodItem(
      name: 'Idli',
      calories: 58,
      protein: 2,
      carbs: 12,
      fat: 0,
      serving: '1 piece',
      region: FoodRegion.southAsian,
    ),
    FoodItem(
      name: 'Chicken tikka',
      calories: 175,
      protein: 25,
      carbs: 3,
      fat: 7,
      serving: '100 g',
      region: FoodRegion.southAsian,
    ),
    // --- East Asian ---
    FoodItem(
      name: 'Steamed white rice',
      calories: 205,
      protein: 4,
      carbs: 45,
      fat: 0,
      serving: '1 cup',
      region: FoodRegion.eastAsian,
    ),
    FoodItem(
      name: 'Tofu',
      calories: 144,
      protein: 16,
      carbs: 3,
      fat: 9,
      serving: '150 g',
      region: FoodRegion.eastAsian,
    ),
    FoodItem(
      name: 'Edamame',
      calories: 120,
      protein: 11,
      carbs: 10,
      fat: 5,
      serving: '1 cup',
      region: FoodRegion.eastAsian,
    ),
    FoodItem(
      name: 'Miso soup',
      calories: 40,
      protein: 3,
      carbs: 4,
      fat: 1,
      serving: '1 bowl',
      region: FoodRegion.eastAsian,
    ),
    FoodItem(
      name: 'Salmon sushi (2 pcs)',
      calories: 90,
      protein: 6,
      carbs: 12,
      fat: 2,
      serving: '2 pieces',
      region: FoodRegion.eastAsian,
    ),
    // --- Mediterranean ---
    FoodItem(
      name: 'Hummus',
      calories: 166,
      protein: 8,
      carbs: 14,
      fat: 10,
      serving: '100 g',
      region: FoodRegion.mediterranean,
    ),
    FoodItem(
      name: 'Falafel',
      calories: 333,
      protein: 13,
      carbs: 32,
      fat: 18,
      serving: '100 g',
      region: FoodRegion.mediterranean,
    ),
    FoodItem(
      name: 'Feta cheese',
      calories: 75,
      protein: 4,
      carbs: 1,
      fat: 6,
      serving: '28 g',
      region: FoodRegion.mediterranean,
    ),
    FoodItem(
      name: 'Olive oil',
      calories: 119,
      protein: 0,
      carbs: 0,
      fat: 14,
      serving: '1 tbsp',
      region: FoodRegion.mediterranean,
    ),
    FoodItem(
      name: 'Grilled halloumi',
      calories: 110,
      protein: 7,
      carbs: 1,
      fat: 9,
      serving: '30 g',
      region: FoodRegion.mediterranean,
    ),
  ];

  /// Case-insensitive name search. Empty query returns the full list.
  static List<FoodItem> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((f) => f.name.toLowerCase().contains(q)).toList();
  }

  /// All items within a given [region].
  static List<FoodItem> byRegion(FoodRegion region) =>
      items.where((f) => f.region == region).toList();

  /// Regions in the order a speaker of [languageCode] most likely wants
  /// them: their own cuisine first (Hindi: South Asian; Chinese, Japanese,
  /// Korean: East Asian), otherwise Global, then the rest in enum order.
  static List<FoodRegion> regionOrder(String languageCode) {
    final first = switch (languageCode) {
      'hi' => FoodRegion.southAsian,
      'zh' || 'ja' || 'ko' => FoodRegion.eastAsian,
      _ => FoodRegion.global,
    };
    return [first, ...FoodRegion.values.where((r) => r != first)];
  }

  /// [search] results for [query], limited to [region] when given and
  /// grouped by [regionOrder] for [languageCode].
  static List<FoodItem> browse({
    String query = '',
    FoodRegion? region,
    String languageCode = 'en',
  }) {
    final matches = search(query);
    return [
      for (final r in regionOrder(languageCode))
        if (region == null || region == r)
          ...matches.where((f) => f.region == r),
    ];
  }
}
