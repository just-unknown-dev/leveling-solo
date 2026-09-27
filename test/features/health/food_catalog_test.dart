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
  });

  group('loader', () {
    Map<String, Object?> food([Map<String, Object?> changes = const {}]) => {
      'id': 'test_food',
      'name': 'Test food',
      'aliases': ['tf'],
      'category': 'snacks',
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

    test('normalize folds text for comparison', () {
      expect(FoodCatalog.normalize('  Dal-Tadka  '), 'dal tadka');
      expect(FoodCatalog.normalize("Bull's eye (fried)"), 'bulls eye fried');
      expect(FoodCatalog.normalize('Crème Brûlée'), 'creme brulee');
      expect(FoodCatalog.normalize('पोहा'), 'पोहा');
      expect(FoodCatalog.normalize(''), '');
    });
  });
}
