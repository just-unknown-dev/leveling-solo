import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/domain/food/food_catalog.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';

const _libraryPath = 'assets/data/health/foods.json';

Map<String, Object?> _libraryJson() =>
    jsonDecode(File(_libraryPath).readAsStringSync()) as Map<String, Object?>;

/// Serves [files] by asset key, like the app bundle would.
class _TextBundle extends AssetBundle {
  _TextBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(files[key]!));

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      files[key]!;
}

void main() {
  late FoodCatalog catalog;

  setUpAll(() => catalog = FoodCatalog.fromJson(_libraryJson()));

  List<String> ids(Iterable<FoodDef> foods) => [for (final f in foods) f.id];

  /// Ids of the foods failing [ok], with [why] for each, for failure messages.
  List<String> offenders(
    bool Function(FoodDef food) ok, [
    String Function(FoodDef food)? why,
  ]) => [
    for (final f in catalog.all)
      if (!ok(f)) why == null ? f.id : '${f.id} (${why(f)})',
  ];

  group('library data', () {
    test('has about 350 foods, mostly Indian', () {
      final all = catalog.all;
      expect(all.length, greaterThanOrEqualTo(340));
      final indian = all.where((f) => f.category != FoodCategory.global);
      expect(indian.length / all.length, greaterThanOrEqualTo(0.7));
      for (final category in FoodCategory.values) {
        expect(catalog.inCategory(category), isNotEmpty, reason: category.name);
      }
    });

    test('ids are unique snake_case', () {
      final snake = RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$');
      expect(offenders((f) => snake.hasMatch(f.id)), isEmpty);
      expect(ids(catalog.all).toSet().length, catalog.all.length);
    });

    test('names are unique; aliases are non-empty strings', () {
      final seen = <String>{};
      final repeated = [
        for (final f in catalog.all)
          if (!seen.add(f.name.toLowerCase())) f.name,
      ];
      expect(repeated, isEmpty, reason: 'names repeated: $repeated');
      expect(offenders((f) => f.name.trim().isNotEmpty), isEmpty);
      expect(
        offenders((f) => f.aliases.every((a) => a.trim().isNotEmpty)),
        isEmpty,
      );
    });

    test('values are in sane ranges and fibre is part of carbs', () {
      bool sane(FoodDef f) {
        final n = f.per100;
        return n.kcal >= 0 &&
            n.kcal <= 900 &&
            [n.protein, n.carbs, n.fat, n.fiber].every((v) => v >= 0) &&
            n.protein + n.carbs + n.fat <= 101 &&
            n.fiber <= n.carbs;
      }

      expect(offenders(sane, (f) => '${f.per100}'), isEmpty);
    });

    test('energy matches the macros', () {
      // 4 kcal/g protein and digestible carbs, 2 for fibre, 9 for fat.
      double expected(Nutrients n) =>
          4 * n.protein + 4 * (n.carbs - n.fiber) + 2 * n.fiber + 9 * n.fat;
      bool close(FoodDef f) {
        final want = expected(f.per100);
        final tolerance = want * 0.15 < 20 ? 20 : want * 0.15;
        return (f.per100.kcal - want).abs() <= tolerance;
      }

      final off = offenders(
        close,
        (f) =>
            'kcal ${f.per100.kcal} vs ${expected(f.per100).toStringAsFixed(0)}',
      );
      expect(off, isEmpty, reason: 'energy off for: ${off.join(', ')}');
    });

    test('fats are near 900 kcal and water-rich foods are light', () {
      for (final id in ['ghee', 'cooking_oil']) {
        expect(catalog.byId(id)!.per100.kcal, inInclusiveRange(850, 900));
      }
      for (final id in [
        'cucumber',
        'watermelon',
        'chaas',
        'coconut_water',
        'black_coffee',
        'green_tea',
        'rasam',
      ]) {
        expect(catalog.byId(id)!.per100.kcal, lessThan(50), reason: id);
      }
    });

    test('unit weights are plausible', () {
      const roomy = {FoodUnitKind.bowl, FoodUnitKind.plate, FoodUnitKind.glass};
      bool plausible(FoodDef f) => f.units.every(
        (u) => u.grams > 0 && u.grams <= (roomy.contains(u.kind) ? 700 : 600),
      );
      expect(
        offenders(
          plausible,
          (f) =>
              [for (final u in f.units) '${u.kind.name} ${u.grams}'].join(', '),
        ),
        isEmpty,
      );
    });

    test('every food can be weighed and offers its default unit', () {
      bool ok(FoodDef f) =>
          f.units.any((u) => u.kind.isWeight && u.grams == 1) &&
          f.unit(f.defaultUnit) != null &&
          f.defaultQty > 0;
      expect(offenders(ok), isEmpty);
    });

    test('drinks are measured in ml, everything else in grams', () {
      bool ok(FoodDef f) {
        final drink = f.category == FoodCategory.drinks;
        return f.unit(drink ? FoodUnitKind.ml : FoodUnitKind.gram) != null &&
            f.unit(drink ? FoodUnitKind.gram : FoodUnitKind.ml) == null;
      }

      expect(offenders(ok), isEmpty);
    });

    test('sizes come all three, small < medium < large', () {
      bool ok(FoodDef f) {
        final s = f.unit(FoodUnitKind.small)?.grams;
        final m = f.unit(FoodUnitKind.medium)?.grams;
        final l = f.unit(FoodUnitKind.large)?.grams;
        if (s == null && m == null && l == null) return true;
        return s != null && m != null && l != null && s < m && m < l;
      }

      expect(offenders(ok), isEmpty);
    });

    test('loose foods default to 100 g; whole foods to one piece', () {
      // Units a food is eaten "one of" (a medium apple, a slice, a cup).
      const countable = {
        FoodUnitKind.medium,
        FoodUnitKind.piece,
        FoodUnitKind.slice,
        FoodUnitKind.cup,
        FoodUnitKind.glass,
        FoodUnitKind.scoop,
      };
      bool ok(FoodDef f) => f.defaultUnit.isWeight
          ? f.defaultQty == 100
          : countable.contains(f.defaultUnit) && f.defaultQty == 1;
      expect(
        offenders(ok, (f) => '${f.defaultQty} ${f.defaultUnit.name}'),
        isEmpty,
      );
      expect(catalog.byId('poha')!.defaultMeasure, FoodUnit.gram);
      expect(catalog.byId('dal_tadka')!.defaultQty, 100);
    });

    test('staples eaten whole default to one medium or one piece', () {
      void expectDefault(String id, FoodUnitKind unit) {
        final food = catalog.byId(id)!;
        expect(food.defaultUnit, unit, reason: id);
        expect(food.defaultQty, 1, reason: id);
      }

      expectDefault('apple', FoodUnitKind.medium);
      expectDefault('banana', FoodUnitKind.medium);
      expectDefault('roti', FoodUnitKind.medium);
      expectDefault('boiled_egg', FoodUnitKind.medium);
      expectDefault('idli', FoodUnitKind.piece);
      expectDefault('samosa', FoodUnitKind.medium);
      expect(catalog.byId('roti')!.unit(FoodUnitKind.medium)!.grams, 40);
      expect(catalog.byId('boiled_egg')!.unit(FoodUnitKind.medium)!.grams, 50);

      final apple = PlateItem.of(catalog.byId('apple')!);
      expect(apple.grams, 180);
      expect(
        apple.nutrients.kcal,
        closeTo(catalog.byId('apple')!.per100.kcal * 1.8, 1e-9),
      );
    });

    test('every food is veg, egg or non-veg', () {
      expect(offenders((f) => f.diet != null), isEmpty);
      int count(FoodDiet diet) =>
          catalog.all.where((f) => f.diet == diet).length;
      expect(count(FoodDiet.veg), greaterThan(300));
      expect(count(FoodDiet.egg), greaterThanOrEqualTo(15));
      expect(count(FoodDiet.nonveg), greaterThanOrEqualTo(40));

      // Meat and fish by name are never marked veg or egg; "egg" dishes
      // are egg.
      final meat = RegExp(
        r'chicken|mutton|fish|prawn|keema|pork|salmon|tuna|steak|pepperoni',
      );
      expect(
        offenders((f) => !meat.hasMatch(f.id) || f.diet == FoodDiet.nonveg),
        isEmpty,
      );
      final egg = RegExp(r'(^|_)eggs?(_|$)|omelette');
      expect(
        offenders((f) => !egg.hasMatch(f.id) || f.diet == FoodDiet.egg),
        isEmpty,
      );
    });

    test('pinned diets and grocery kinds', () {
      void expectFood(String id, FoodDiet diet, [FoodBuy? buy]) {
        final f = catalog.byId(id)!;
        expect(f.diet, diet, reason: id);
        expect(f.buy, buy, reason: '$id buy');
      }

      expectFood('rajma', FoodDiet.veg);
      expectFood('jeera_rice', FoodDiet.veg);
      expectFood('paneer_tikka', FoodDiet.veg);
      expectFood('pizza', FoodDiet.veg);
      expectFood('chai', FoodDiet.veg); // made in a kitchen: to cook
      expectFood('chicken_curry', FoodDiet.nonveg);
      expectFood('fish_curry', FoodDiet.nonveg);
      expectFood('pepperoni_pizza', FoodDiet.nonveg);
      expectFood('egg_curry', FoodDiet.egg);
      expectFood('cake', FoodDiet.egg, const FoodBuy());
      expectFood('mayonnaise', FoodDiet.egg, const FoodBuy());
      expectFood('banana', FoodDiet.veg, const FoodBuy());
      expectFood('milk', FoodDiet.veg, const FoodBuy());
      expectFood('paneer', FoodDiet.veg, const FoodBuy());
      expectFood('boiled_egg', FoodDiet.egg, const FoodBuy(as: 'Eggs'));
      expectFood('omelette', FoodDiet.egg, const FoodBuy(as: 'Eggs', each: 2));
    });

    test('only egg dishes are bought as another item: eggs', () {
      final asOther = [
        for (final f in catalog.all)
          if (f.buy?.as != null) f,
      ];
      expect(asOther, isNotEmpty);
      for (final f in asOther) {
        expect(f.diet, FoodDiet.egg, reason: f.id);
        expect(f.buy!.as, 'Eggs', reason: f.id);
        expect(f.buy!.each, inInclusiveRange(1, 3), reason: f.id);
      }
      final bought = catalog.all.where((f) => f.buy != null).length;
      expect(bought, inInclusiveRange(100, 200));
    });
  });

  group('loader', () {
    Map<String, Object?> food([Map<String, Object?> changes = const {}]) => {
      'id': 'test_food',
      'name': 'Test food',
      'aliases': ['tf'],
      'category': 'snacks',
      'diet': 'veg',
      'per100': {'kcal': 250, 'protein': 5, 'carbs': 30, 'fat': 12, 'fiber': 2},
      ...changes,
    };
    Map<String, Object?> doc(List<Map<String, Object?>> foods) => {
      'version': 1,
      'foods': foods,
    };

    test('adds grams and a 100 g default', () {
      final f = FoodCatalog.fromJson(doc([food()])).byId('test_food')!;
      expect(f.units, [FoodUnit.gram]);
      expect(f.defaultUnit, FoodUnitKind.gram);
      expect(f.defaultQty, 100);
      expect(f.source, FoodSource.library);
      expect(
        f.per100,
        const Nutrients(kcal: 250, protein: 5, carbs: 30, fat: 12, fiber: 2),
      );
    });

    test('reads units and the default; drinks get ml', () {
      final c = FoodCatalog.fromJson(
        doc([
          food({
            'units': [
              {'kind': 'small', 'grams': 30},
              {'kind': 'medium', 'grams': 60},
              {'kind': 'large', 'grams': 90},
            ],
            'default': {'unit': 'medium', 'qty': 1},
          }),
          food({
            'id': 'test_drink',
            'name': 'Test drink',
            'category': 'drinks',
            'units': [
              {'kind': 'glass', 'grams': 250},
            ],
          }),
        ]),
      );
      final f = c.byId('test_food')!;
      expect(f.units.map((u) => u.kind), [
        FoodUnitKind.small,
        FoodUnitKind.medium,
        FoodUnitKind.large,
        FoodUnitKind.gram,
      ]);
      expect(f.defaultMeasure, const FoodUnit(FoodUnitKind.medium, 60));
      final d = c.byId('test_drink')!;
      expect(d.units, [const FoodUnit(FoodUnitKind.glass, 250), FoodUnit.ml]);
      expect(d.defaultMeasure, FoodUnit.ml);
      expect(c.inCategory(FoodCategory.drinks), [d]);
    });

    test('reads the diet and how a food is bought', () {
      final c = FoodCatalog.fromJson(
        doc([
          food(),
          food({
            'id': 'test_egg',
            'name': 'Test egg',
            'diet': 'egg',
            'buy': {'as': ' Eggs ', 'each': 2},
          }),
          food({
            'id': 'test_fruit',
            'name': 'Test fruit',
            'diet': 'nonveg',
            'buy': true,
          }),
        ]),
      );
      expect(c.byId('test_food')!.diet, FoodDiet.veg);
      expect(c.byId('test_food')!.buy, isNull);
      expect(c.byId('test_egg')!.diet, FoodDiet.egg);
      expect(c.byId('test_egg')!.buy, const FoodBuy(as: 'Eggs', each: 2));
      expect(c.byId('test_fruit')!.diet, FoodDiet.nonveg);
      expect(c.byId('test_fruit')!.buy, const FoodBuy());
    });

    test('rejects a missing or unknown diet and a bad "buy"', () {
      void rejects(Map<String, Object?> f, String mentions) => expect(
        () => FoodCatalog.fromJson(doc([f])),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            allOf(contains('"test_food"'), contains(mentions)),
          ),
        ),
      );

      rejects(food()..remove('diet'), '"diet"');
      rejects(food({'diet': 'vegan'}), '"diet"');
      rejects(food({'diet': 1}), '"diet"');
      for (final buy in <Object?>[
        false,
        'yes',
        1,
        <String, Object?>{},
        {'as': '', 'each': 1},
        {'as': 'x' * 41, 'each': 1},
        {'as': 'Eggs'},
        {'as': 'Eggs', 'each': 0},
        {'as': 'Eggs', 'each': -1},
        {'as': 'Eggs', 'each': 13},
        {'as': 'Eggs', 'each': '2'},
        {'as': 'Eggs', 'each': 2, 'unit': 'piece'},
      ]) {
        rejects(food({'buy': buy}), '"buy"');
      }
      // The limits themselves are fine.
      final edge = FoodCatalog.fromJson(
        doc([
          food({
            'buy': {'as': 'x' * 40, 'each': 12},
          }),
        ]),
      );
      expect(edge.byId('test_food')!.buy!.each, 12);
    });

    test('rejects bad data with a FormatException that says what', () {
      void rejects(Map<String, Object?> json, String mentions) {
        expect(
          () => FoodCatalog.fromJson(json),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains(mentions),
            ),
          ),
        );
      }

      rejects({'version': 1}, '"foods"');
      rejects(
        doc([
          food({'id': 'Bad Id'}),
        ]),
        'snake_case',
      );
      rejects(doc([food(), food()]), 'repeats id "test_food"');
      rejects(
        doc([
          food({'name': ' '}),
        ]),
        '"name"',
      );
      rejects(
        doc([
          food({
            'aliases': ['ok', ''],
          }),
        ]),
        'aliases',
      );
      rejects(
        doc([
          food({'category': 'dessert'}),
        ]),
        'category',
      );
      rejects(
        doc([
          food({
            'per100': {
              'kcal': 10,
              'protein': -1,
              'carbs': 1,
              'fat': 0,
              'fiber': 0,
            },
          }),
        ]),
        'per100.protein',
      );
      rejects(
        doc([
          food({
            'per100': {
              'kcal': 10,
              'protein': 0,
              'carbs': 1,
              'fat': 0,
              'fiber': 2,
            },
          }),
        ]),
        'fibre',
      );
      rejects(
        doc([
          food({
            'units': [
              {'kind': 'handful', 'grams': 30},
            ],
          }),
        ]),
        'handful',
      );
      rejects(
        doc([
          food({
            'units': [
              {'kind': 'gram', 'grams': 1},
            ],
          }),
        ]),
        'implied',
      );
      rejects(
        doc([
          food({
            'units': [
              {'kind': 'piece', 'grams': 0},
            ],
          }),
        ]),
        'grams',
      );
      rejects(
        doc([
          food({
            'default': {'unit': 'piece', 'qty': 1},
          }),
        ]),
        'default unit',
      );
      rejects(
        doc([
          food({
            'units': [
              {'kind': 'small', 'grams': 30},
              {'kind': 'large', 'grams': 90},
            ],
          }),
        ]),
        'small < medium < large',
      );
    });

    test('load reads the bundled asset', () async {
      final bundle = _TextBundle({
        FoodCatalog.assetPath: File(_libraryPath).readAsStringSync(),
      });
      final loaded = await FoodCatalog.load(bundle);
      expect(loaded.all.length, catalog.all.length);
      expect(loaded.byId('poha')!.name, 'Poha');

      final broken = _TextBundle({FoodCatalog.assetPath: '{"foods": ['});
      await expectLater(
        FoodCatalog.load(broken),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('search', () {
    FoodDef custom(
      String name, {
      FoodCategory category = FoodCategory.breakfast,
    }) => FoodDef(
      id: 'custom:${name.toLowerCase()}',
      name: name,
      category: category,
      per100: const Nutrients(
        kcal: 150,
        protein: 3,
        carbs: 25,
        fat: 4,
        fiber: 1,
      ),
      source: FoodSource.custom,
    );

    test('a word of the name: "paratha" finds Aloo paratha', () {
      final found = ids(catalog.search('paratha'));
      expect(found.first, 'paratha');
      expect(
        found,
        containsAll(['aloo_paratha', 'gobi_paratha', 'lachha_paratha']),
      );
    });

    test('aliases: "chawal" finds rice dishes', () {
      final found = ids(catalog.search('chawal'));
      expect(found.first, 'rice');
      expect(
        found,
        containsAll([
          'jeera_rice',
          'brown_rice',
          'curd_rice',
          'lemon_rice',
          'dal_chawal',
          'rajma_chawal',
        ]),
      );
    });

    test('Devanagari aliases: "पोहा" finds Poha', () {
      expect(ids(catalog.search('पोहा')).first, 'poha');
      expect(ids(catalog.search('रोटी')).first, 'roti');
    });

    test('Devanagari nukta matches however it was typed', () {
      // ड़ as one code point, and as ड + nukta.
      expect(ids(catalog.search('खिचड़ी')), contains('khichdi'));
      expect(ids(catalog.search('खिचड़ी')), contains('khichdi'));
    });

    test('"dosa" puts plain Dosa before Masala dosa', () {
      final found = ids(catalog.search('dosa'));
      expect(found.first, 'dosa');
      expect(found.indexOf('dosa'), lessThan(found.indexOf('masala_dosa')));
    });

    test('ignores case, spaces, hyphens and accents', () {
      expect(ids(catalog.search('  Dal-tadka ')).first, 'dal_tadka');
      expect(ids(catalog.search('DAL   TADKA')).first, 'dal_tadka');
      expect(ids(catalog.search('Café Latte')).first, 'latte');
      expect(ids(catalog.search('cafe latte')).first, 'latte');
    });

    test('exact aliases outrank partial names', () {
      expect(ids(catalog.search('dahi')).first, 'curd');
      expect(ids(catalog.search('tea')).first, 'chai');
      expect(ids(catalog.search('golgappe')).first, 'pani_puri');
    });

    test('loose matches: several words, no spaces, doubled letters', () {
      expect(
        ids(catalog.search('dosa mysore')),
        contains('mysore_masala_dosa'),
      );
      expect(
        ids(catalog.search('butter masala')),
        contains('paneer_butter_masala'),
      );
      expect(ids(catalog.search('panipuri')), contains('pani_puri'));
      expect(ids(catalog.search('paaani puri')).first, 'pani_puri');
      expect(ids(catalog.search('berries')), contains('strawberries'));
      expect(catalog.search('xyzzy'), isEmpty);
    });

    test('loose matches stay within words', () {
      // Not "masaLA DOsa", nor "sTEAmed rice".
      expect(ids(catalog.search('ladoo')), isNot(contains('masala_dosa')));
      expect(ids(catalog.search('salad')), isNot(contains('masala_dosa')));
      expect(ids(catalog.search('tea')), isNot(contains('rice')));
    });

    test('whole words first: "dal" puts Dal fry before Dalia', () {
      final found = ids(catalog.search('dal'));
      expect(found.first, 'dal_tadka');
      expect(found.indexOf('dal_fry'), lessThan(found.indexOf('dalia')));
    });

    test('filters by category', () {
      final south = catalog.search(
        'masala',
        category: FoodCategory.southIndian,
      );
      expect(south, isNotEmpty);
      expect(
        south.every((f) => f.category == FoodCategory.southIndian),
        isTrue,
      );
      expect(ids(south), contains('masala_dosa'));
      expect(ids(south), isNot(contains('chole')));

      expect(
        catalog.search('', category: FoodCategory.drinks, limit: 0),
        catalog.inCategory(FoodCategory.drinks),
      );
    });

    test('an empty query lists foods in file order, up to the limit', () {
      expect(catalog.search('   ', limit: 0), catalog.all);
      expect(catalog.search('', limit: 5), catalog.all.take(5).toList());
      final many = catalog.search('ma', limit: 0);
      expect(many.length, greaterThan(60));
      expect(catalog.search('ma'), many.take(60).toList());
      expect(catalog.search('ma', limit: 3), many.take(3).toList());
    });

    test("the user's foods rank first on an equal match", () {
      final mine = custom('Poha');
      final found = catalog.search('poha', extra: [mine]);
      expect(found.first, mine);
      expect(found[1].id, 'poha');

      // A weaker match of the user's still comes after a better library one.
      final special = custom('Special masala poha');
      final ranked = catalog.search('poha', extra: [special]);
      expect(ranked.first.id, 'poha');
      expect(ranked, contains(special));

      // Empty queries list the user's foods first, and the category applies.
      final snack = custom('Trail mix', category: FoodCategory.snacks);
      expect(catalog.search('', extra: [mine, snack]).take(2).toList(), [
        mine,
        snack,
      ]);
      expect(
        catalog
            .search('', category: FoodCategory.snacks, extra: [mine, snack])
            .first,
        snack,
      );
    });

    group('diet filter', () {
      final veg = FoodCatalog.dietFilter(FoodDiet.veg);
      final egg = FoodCatalog.dietFilter(FoodDiet.egg);

      test('hides library foods and counts what it hid', () {
        final everything = catalog.find('curry', limit: 0);
        expect(everything.hidden, 0);
        expect(ids(everything.foods), contains('chicken_curry'));

        final kept = catalog.find('curry', where: veg, limit: 0);
        expect(kept.foods, isNotEmpty);
        expect(kept.foods.every((f) => f.diet == FoodDiet.veg), isTrue);
        expect(ids(kept.foods), isNot(contains('chicken_curry')));
        expect(kept.hidden, everything.foods.length - kept.foods.length);
        expect(kept.hidden, greaterThan(3));

        // The count ignores the limit; search() gives the same foods.
        expect(catalog.find('curry', where: veg, limit: 1).hidden, kept.hidden);
        expect(catalog.search('curry', where: veg, limit: 0), kept.foods);

        // Egg eaters see egg dishes but not meat or fish.
        final eggs = ids(catalog.find('curry', where: egg, limit: 0).foods);
        expect(eggs, contains('egg_curry'));
        expect(eggs, isNot(contains('fish_curry')));
      });

      test('an empty query hides them too, on every shelf', () {
        bool isVeg(FoodDef f) => f.diet == FoodDiet.veg;
        final all = catalog.find('', where: veg, limit: 0);
        expect(all.foods, catalog.all.where(isVeg).toList());
        expect(all.hidden, catalog.all.length - all.foods.length);

        final curries = catalog.inCategory(FoodCategory.curries);
        final shelf = catalog.find(
          '',
          category: FoodCategory.curries,
          where: veg,
          limit: 0,
        );
        expect(shelf.foods, curries.where(isVeg).toList());
        expect(shelf.hidden, curries.length - shelf.foods.length);
        expect(shelf.hidden, greaterThan(10));
      });

      test("the user's own foods are never filtered", () {
        final mine = custom('Chicken curry special');
        final found = catalog.find(
          'chicken',
          extra: [mine],
          where: (_) => false,
        );
        expect(found.foods, [mine]);
        expect(found.hidden, greaterThan(5));
        expect(
          catalog.find('', extra: [mine], where: (_) => false, limit: 0).foods,
          [mine],
        );
        // Foods without a diet pass the diet filter.
        expect(veg!(mine), isTrue);
      });

      test('follows the preference', () {
        expect(FoodCatalog.dietFilter(null), isNull);
        final nonveg = FoodCatalog.dietFilter(FoodDiet.nonveg)!;
        final chicken = catalog.byId('chicken_curry')!;
        final omelette = catalog.byId('omelette')!;
        expect(nonveg(chicken), isTrue);
        expect(egg!(chicken), isFalse);
        expect(egg(omelette), isTrue);
        expect(veg!(omelette), isFalse);
        expect(veg(catalog.byId('rajma')!), isTrue);
      });
    });

    test('normalize folds text for comparison', () {
      expect(FoodCatalog.normalize('  Dal-Tadka  '), 'dal tadka');
      expect(FoodCatalog.normalize("Bull's eye (fried)"), 'bulls eye fried');
      expect(FoodCatalog.normalize('Crème Brûlée'), 'creme brulee');
      expect(FoodCatalog.normalize('पोहा'), 'पोहा');
      expect(FoodCatalog.normalize(''), '');
    });
  });
}
