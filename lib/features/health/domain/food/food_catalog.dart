import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'food_model.dart';

/// The built-in food library: foods with values per 100 g (100 ml for
/// drinks) and the household units they are eaten in, read from
/// [assetPath].
///
/// Everything is in memory; [search] ranks a few hundred foods per keystroke
/// without any index beyond the normalised names built once here.
class FoodCatalog {
  FoodCatalog._(List<FoodDef> foods)
    : all = List.unmodifiable(foods),
      _byId = {for (final f in foods) f.id: f},
      _byCategory = {
        for (final c in FoodCategory.values)
          c: List.unmodifiable([
            for (final f in foods)
              if (f.category == c) f,
          ]),
      },
      _entries = [
        for (var i = 0; i < foods.length; i++)
          _Entry(foods[i], order: i, custom: false),
      ];

  /// A catalog with no foods (before the library has loaded, or in tests).
  factory FoodCatalog.empty() => FoodCatalog._(const []);

  /// Reads the library from its JSON form (see [assetPath]):
  ///
  /// ```json
  /// {"version": 1, "foods": [{"id": "idli", "name": "Idli",
  ///   "aliases": ["idly", "इडली"], "category": "southIndian",
  ///   "diet": "veg",
  ///   "per100": {"kcal": 126, "protein": 4.3, "carbs": 27, "fat": 0.5,
  ///              "fiber": 1.6},
  ///   "units": [{"kind": "piece", "grams": 40}],
  ///   "default": {"unit": "piece", "qty": 1}}]}
  /// ```
  ///
  /// Every food has a "diet" (veg, egg or nonveg). Foods bought as they are
  /// have `"buy": true`, or `"buy": {"as": "Eggs", "each": 2}` when bought
  /// as another item (this many per piece); cooked dishes have none.
  /// Grams (millilitres for drinks) are implied and appended to every food's
  /// units; a missing "default" means 100 of them. Throws a
  /// [FormatException] naming the food and field on bad data.
  factory FoodCatalog.fromJson(Map<String, Object?> json) {
    final version = json['version'];
    if (version != null && version is! int) {
      throw const FormatException('foods.json: "version" must be an integer');
    }
    final list = json['foods'];
    if (list is! List<Object?>) {
      throw const FormatException('foods.json: "foods" must be a list');
    }
    final foods = <FoodDef>[];
    final ids = <String>{};
    for (var i = 0; i < list.length; i++) {
      final raw = list[i];
      if (raw is! Map<String, Object?>) {
        throw FormatException('foods.json: foods[$i] must be an object');
      }
      final food = _parseFood(raw, i);
      if (!ids.add(food.id)) {
        throw FormatException('foods.json: foods[$i] repeats id "${food.id}"');
      }
      foods.add(food);
    }
    return FoodCatalog._(foods);
  }

  /// Where the library lives in the app bundle.
  static const String assetPath = 'assets/data/health/foods.json';

  /// Loads and validates the bundled library.
  static Future<FoodCatalog> load(AssetBundle bundle) async {
    final text = await bundle.loadString(assetPath);
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException catch (e) {
      throw FormatException('foods.json: not valid JSON (${e.message})');
    }
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('foods.json: expected a JSON object');
    }
    return FoodCatalog.fromJson(decoded);
  }

  /// Every food, in file order (grouped by category).
  final List<FoodDef> all;

  final Map<String, FoodDef> _byId;
  final Map<FoodCategory, List<FoodDef>> _byCategory;
  final List<_Entry> _entries;

  FoodDef? byId(String id) => _byId[id];

  /// The foods on one shelf, in file order.
  List<FoodDef> inCategory(FoodCategory category) =>
      _byCategory[category] ?? const [];

  /// Foods matching [query], best first, at most [limit] (all when
  /// [limit] < 1).
  ///
  /// Ranking: exact name, exact alias, name prefix, a word of the name
  /// starting with the query ("paratha" → "Aloo paratha"; with several
  /// words, each one), alias prefix (of the alias or one of its words),
  /// then a substring (inside words for 4+ letters: "berr" →
  /// "Strawberries"; or ignoring spaces and doubled letters from a word
  /// start: "paanipuri" → "Pani puri"). Ties go to [extra] foods (the
  /// user's own), then whole-word matches ("dal" → "Dal fry" before
  /// "Dalia"), then shorter names, then file order.
  ///
  /// Matching ignores case, accents, punctuation and extra spaces or
  /// hyphens, and works on Devanagari aliases (पोहा). An empty query lists
  /// the [extra] foods, then the library, in order. [category] filters
  /// both; [where] filters library foods only (the diet preference, see
  /// [dietFilter]), never [extra] ones. [find] also says how many [where]
  /// hid.
  List<FoodDef> search(
    String query, {
    FoodCategory? category,
    int limit = 60,
    Iterable<FoodDef> extra = const [],
    bool Function(FoodDef food)? where,
  }) => find(
    query,
    category: category,
    limit: limit,
    extra: extra,
    where: where,
  ).foods;

  /// [search], with how many library foods matching [query] (and
  /// [category]) were left out by [where], however many [limit] keeps.
  FoodSearchResult find(
    String query, {
    FoodCategory? category,
    int limit = 60,
    Iterable<FoodDef> extra = const [],
    bool Function(FoodDef food)? where,
  }) {
    final own = [
      for (final f in extra)
        if (category == null || f.category == category) f,
    ];
    final extras = [
      for (var i = 0; i < own.length; i++)
        _Entry(own[i], order: i, custom: true),
    ];
    final library = category == null
        ? _entries
        : [
            for (final e in _entries)
              if (e.food.category == category) e,
          ];
    bool hides(_Entry e) => where != null && !where(e.food);
    var hidden = 0;
    final q = normalize(query);
    if (q.isEmpty) {
      final foods = [for (final e in extras) e.food];
      for (final e in library) {
        if (hides(e)) {
          hidden++;
        } else {
          foods.add(e.food);
        }
      }
      return FoodSearchResult(
        limit < 1 || foods.length <= limit ? foods : foods.sublist(0, limit),
        hidden: hidden,
      );
    }

    final match = _Query(q);
    final hits = <_Hit>[];
    for (final e in extras.followedBy(library)) {
      final rank = e.rank(match);
      if (rank == null) continue;
      if (!e.custom && hides(e)) {
        hidden++;
        continue;
      }
      hits.add(_Hit(e, rank, whole: e.wholeWords(match)));
    }
    hits.sort(_Hit.compare);
    final take = limit < 1 || hits.length <= limit ? hits.length : limit;
    return FoodSearchResult([
      for (var i = 0; i < take; i++) hits[i].entry.food,
    ], hidden: hidden);
  }

  /// A [search] filter for the diet [preference]: library foods that fit it
  /// ([FoodDiet.allowedFor]); foods without a diet always pass. Null (no
  /// filter) when there is no preference.
  static bool Function(FoodDef food)? dietFilter(FoodDiet? preference) =>
      preference == null
      ? null
      : (food) => food.diet?.allowedFor(preference) ?? true;

  /// The form names and queries are compared in: lower case, accents and
  /// Devanagari nukta dropped, apostrophes removed, anything but letters and
  /// digits (hyphens, brackets, commas) turned into single spaces, trimmed.
  static String normalize(String text) {
    final out = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
      if (_dropped(rune)) continue;
      final folded = _fold[rune];
      if (folded != null) {
        out.write(folded);
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString().replaceAll(_separators, ' ').trim();
  }

  static bool _dropped(int rune) =>
      (rune >= 0x300 && rune <= 0x36F) || // combining accents
      rune == 0x93C || // Devanagari nukta
      rune == 0x27 || // apostrophes: "bull's eye" = "bulls eye"
      rune == 0x2018 ||
      rune == 0x2019 ||
      rune == 0x60 ||
      rune == 0xB4;

  static final RegExp _separators = RegExp(
    r'[^\p{L}\p{M}\p{N}]+',
    unicode: true,
  );

  static final Map<int, String> _fold = _buildFold();

  static Map<int, String> _buildFold() {
    const latin = {
      'a': 'àáâãäåāăą',
      'c': 'çćĉċč',
      'd': 'ďđ',
      'e': 'èéêëēĕėęě',
      'g': 'ĝğġģ',
      'h': 'ĥħ',
      'i': 'ìíîïĩīĭįı',
      'j': 'ĵ',
      'k': 'ķ',
      'l': 'ĺļľŀł',
      'n': 'ñńņňŉ',
      'o': 'òóôõöøōŏő',
      'r': 'ŕŗř',
      's': 'śŝşš',
      't': 'ţťŧ',
      'u': 'ùúûüũūŭůűų',
      'w': 'ŵ',
      'y': 'ýÿŷ',
      'z': 'źżž',
      'ss': 'ß',
      'ae': 'æ',
      'oe': 'œ',
    };
    final map = <int, String>{
      for (final entry in latin.entries)
        for (final rune in entry.value.runes) rune: entry.key,
    };
    // Devanagari letters with a built-in nukta (क़ ज़ ड़ …) → the plain letter,
    // so "खिचड़ी" matches however the ड़ was typed.
    const nukta = {
      0x929: 0x928,
      0x931: 0x930,
      0x934: 0x933,
      0x958: 0x915,
      0x959: 0x916,
      0x95A: 0x917,
      0x95B: 0x91C,
      0x95C: 0x921,
      0x95D: 0x922,
      0x95E: 0x92B,
      0x95F: 0x92F,
    };
    for (final entry in nukta.entries) {
      map[entry.key] = String.fromCharCode(entry.value);
    }
    // Chandrabindu → anusvara (मूँग = मूंग).
    map[0x901] = String.fromCharCode(0x902);
    return map;
  }

  /// [normalized] without spaces and with runs of one letter collapsed
  /// ("paani puri" → "panipuri"), for the loosest substring match.
  static String _compact(String normalized) {
    final out = StringBuffer();
    int? last;
    for (final rune in normalized.runes) {
      if (rune == 0x20 || rune == last) continue;
      out.writeCharCode(rune);
      last = rune;
    }
    return out.toString();
  }

  // ------------------------------------------------------------ parsing

  static final RegExp _idPattern = RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$');

  static const List<String> _nutrientKeys = [
    'kcal',
    'protein',
    'carbs',
    'fat',
    'fiber',
  ];

  static FoodDef _parseFood(Map<String, Object?> raw, int index) {
    final id = raw['id'];
    if (id is! String || !_idPattern.hasMatch(id)) {
      throw FormatException(
        'foods.json: foods[$index] needs an "id" in snake_case, got $id',
      );
    }
    final where = 'foods.json: "$id"';

    final name = raw['name'];
    if (name is! String || name.trim().isEmpty) {
      throw FormatException('$where needs a non-empty "name"');
    }

    final aliasesRaw = raw['aliases'] ?? const <Object?>[];
    if (aliasesRaw is! List<Object?>) {
      throw FormatException('$where: "aliases" must be a list');
    }
    final aliases = <String>[];
    for (final a in aliasesRaw) {
      if (a is! String || a.trim().isEmpty) {
        throw FormatException('$where: aliases must be non-empty strings');
      }
      aliases.add(a.trim());
    }

    final categoryId = raw['category'];
    final category = FoodCategory.fromId(
      categoryId is String ? categoryId : null,
    );
    if (category == null) {
      throw FormatException('$where: unknown "category" $categoryId');
    }

    final per100 = raw['per100'];
    if (per100 is! Map<String, Object?>) {
      throw FormatException('$where needs "per100" values');
    }
    final values = <String, double>{};
    for (final key in _nutrientKeys) {
      final v = per100[key];
      if (v is! num || !v.isFinite || v < 0) {
        throw FormatException(
          '$where: "per100.$key" must be a number ≥ 0, got $v',
        );
      }
      values[key] = v.toDouble();
    }
    if (values['fiber']! > values['carbs']!) {
      throw FormatException('$where: fibre is part of carbs, so ≤ carbs');
    }

    final base = category == FoodCategory.drinks ? FoodUnit.ml : FoodUnit.gram;
    final units = [..._parseUnits(raw['units'], where), base];

    var defaultUnit = base.kind;
    var defaultQty = 100.0;
    final def = raw['default'];
    if (def != null) {
      if (def is! Map<String, Object?>) {
        throw FormatException('$where: "default" must be an object');
      }
      final kindId = def['unit'];
      final kind = FoodUnitKind.fromId(kindId is String ? kindId : null);
      if (kind == null || !units.any((u) => u.kind == kind)) {
        throw FormatException(
          '$where: default unit $kindId is not one of its units',
        );
      }
      final qty = def['qty'];
      if (qty is! num || !qty.isFinite || qty <= 0) {
        throw FormatException('$where: default "qty" must be > 0');
      }
      defaultUnit = kind;
      defaultQty = qty.toDouble();
    }

    final dietId = raw['diet'];
    final diet = FoodDiet.fromId(dietId is String ? dietId : null);
    if (diet == null) {
      throw FormatException(
        '$where needs a "diet" of veg, egg or nonveg, got $dietId',
      );
    }

    return FoodDef(
      id: id,
      name: name.trim(),
      aliases: List.unmodifiable(aliases),
      category: category,
      per100: Nutrients(
        kcal: values['kcal']!,
        protein: values['protein']!,
        carbs: values['carbs']!,
        fat: values['fat']!,
        fiber: values['fiber']!,
      ),
      units: List.unmodifiable(units),
      defaultUnit: defaultUnit,
      defaultQty: defaultQty,
      diet: diet,
      buy: _parseBuy(raw['buy'], where),
    );
  }

  /// Longest "as" name of a food bought as another item ("Eggs").
  static const int maxBuyAsLength = 40;

  /// Most of the other item one piece of a food needs.
  static const double maxBuyEach = 12;

  /// `true` (bought as it is) or `{"as": "Eggs", "each": 2}` (bought as
  /// another item, this many per piece); absent for cooked dishes.
  static FoodBuy? _parseBuy(Object? raw, String where) {
    if (raw == null) return null;
    if (raw == true) return const FoodBuy();
    if (raw is Map<String, Object?>) {
      final as = raw['as'];
      final each = raw['each'];
      final extra = raw.keys.where((k) => k != 'as' && k != 'each');
      if (as is String &&
          as.trim().isNotEmpty &&
          as.trim().length <= maxBuyAsLength &&
          each is num &&
          each.isFinite &&
          each > 0 &&
          each <= maxBuyEach &&
          extra.isEmpty) {
        return FoodBuy(as: as.trim(), each: each.toDouble());
      }
    }
    throw FormatException(
      '$where: "buy" must be true or {"as": a name of 1–$maxBuyAsLength '
      'letters, "each": a number > 0 and ≤ ${maxBuyEach.round()}}, got $raw',
    );
  }

  static List<FoodUnit> _parseUnits(Object? raw, String where) {
    if (raw == null) return const [];
    if (raw is! List<Object?>) {
      throw FormatException('$where: "units" must be a list');
    }
    final units = <FoodUnit>[];
    for (final u in raw) {
      if (u is! Map<String, Object?>) {
        throw FormatException('$where: each unit must be an object');
      }
      final kindId = u['kind'];
      final kind = FoodUnitKind.fromId(kindId is String ? kindId : null);
      if (kind == null) {
        throw FormatException('$where: unknown unit kind $kindId');
      }
      if (kind.isWeight) {
        throw FormatException(
          '$where: "${kind.id}" is implied; list only household units',
        );
      }
      if (units.any((x) => x.kind == kind)) {
        throw FormatException('$where: unit "${kind.id}" is listed twice');
      }
      final grams = u['grams'];
      if (grams is! num || !grams.isFinite || grams <= 0) {
        throw FormatException(
          '$where: unit "${kind.id}" needs "grams" > 0, got $grams',
        );
      }
      units.add(FoodUnit(kind, grams.toDouble()));
    }

    double? weightOf(FoodUnitKind kind) {
      for (final u in units) {
        if (u.kind == kind) return u.grams;
      }
      return null;
    }

    final small = weightOf(FoodUnitKind.small);
    final medium = weightOf(FoodUnitKind.medium);
    final large = weightOf(FoodUnitKind.large);
    final sizes = [small, medium, large].whereType<double>().length;
    if (sizes != 0 && (sizes != 3 || !(small! < medium! && medium < large!))) {
      throw FormatException(
        '$where: sizes come as small < medium < large, all three',
      );
    }
    return units;
  }
}

/// What [FoodCatalog.find] found: the [foods] to show, and how many library
/// foods matching the query its filter [hidden] (for "3 hidden by your
/// diet · Show all").
@immutable
class FoodSearchResult {
  const FoodSearchResult(this.foods, {this.hidden = 0});

  final List<FoodDef> foods;
  final int hidden;
}

/// A query, prepared once per search.
class _Query {
  _Query(this.text)
    : words = text.split(' '),
      padded = ' $text ',
      compact = FoodCatalog._compact(text);

  final String text;
  final List<String> words;

  /// [text] between spaces, to find it as whole words.
  final String padded;
  final String compact;
}

/// A name or alias in comparable form.
class _Key {
  factory _Key(String text) {
    // The compact form, and where each word starts in it.
    final compact = StringBuffer();
    final starts = <int>[];
    int? last;
    var wordStart = true;
    for (final rune in text.runes) {
      if (rune == 0x20) {
        wordStart = true;
        continue;
      }
      if (wordStart) {
        starts.add(rune == last ? compact.length - 1 : compact.length);
        wordStart = false;
      }
      if (rune == last) continue;
      compact.writeCharCode(rune);
      last = rune;
    }
    return _Key._(text, text.split(' '), compact.toString(), starts);
  }

  _Key._(this.text, this.words, this.compact, this.wordStarts)
    : padded = ' $text ';

  final String text;
  final List<String> words;
  final String padded;
  final String compact;
  final List<int> wordStarts;

  bool startsWith(_Query q) => text.startsWith(q.text);

  /// The query starts one of the words ("par" in "aloo paratha"), or, for a
  /// query of several words, each of them starts one of the words
  /// ("dosa mysore" in "mysore masala dosa").
  bool wordPrefix(_Query q) {
    if (text.startsWith(q.text) || text.contains(' ${q.text}')) return true;
    if (q.words.length < 2) return false;
    return q.words.every((qw) => words.any((w) => w.startsWith(qw)));
  }

  /// The query is made of whole words of this ("dal" in "dal fry", not in
  /// "dalia").
  bool wholeWords(_Query q) =>
      padded.contains(q.padded) ||
      (q.words.length > 1 && q.words.every(words.contains));

  /// Anywhere inside a word for queries of 4+ letters ("berr" in
  /// "strawberries"); or, ignoring spaces and doubled letters, from the start
  /// of a word ("paanipuri" in "pani puri", but not "lado" in "masala dosa").
  bool contains(_Query q) {
    if (q.text.length >= 4 && text.contains(q.text)) return true;
    if (q.compact.length < 3) return false;
    for (
      var i = compact.indexOf(q.compact);
      i >= 0;
      i = compact.indexOf(q.compact, i + 1)
    ) {
      if (wordStarts.contains(i)) return true;
    }
    return false;
  }
}

class _Entry {
  _Entry(this.food, {required this.order, required this.custom})
    : name = _Key(FoodCatalog.normalize(food.name)),
      aliases = [
        for (final a in food.aliases)
          if (FoodCatalog.normalize(a) case final n when n.isNotEmpty) _Key(n),
      ];

  final FoodDef food;
  final int order;
  final bool custom;
  final _Key name;
  final List<_Key> aliases;

  /// 0 = best; null = no match. See [FoodCatalog.search].
  int? rank(_Query q) {
    if (name.text == q.text) return 0;
    var aliasPrefix = false;
    for (final a in aliases) {
      if (a.text == q.text) return 1;
      aliasPrefix = aliasPrefix || a.wordPrefix(q);
    }
    if (name.startsWith(q)) return 2;
    if (name.wordPrefix(q)) return 3;
    if (aliasPrefix) return 4;
    if (name.contains(q) || aliases.any((a) => a.contains(q))) return 5;
    return null;
  }

  bool wholeWords(_Query q) =>
      name.wholeWords(q) || aliases.any((a) => a.wholeWords(q));
}

class _Hit {
  _Hit(this.entry, this.rank, {required this.whole});

  final _Entry entry;
  final int rank;

  /// The query matched whole words, not the start of a longer one.
  final bool whole;

  static int compare(_Hit a, _Hit b) {
    var c = a.rank.compareTo(b.rank);
    if (c != 0) return c;
    if (a.entry.custom != b.entry.custom) return a.entry.custom ? -1 : 1;
    if (a.whole != b.whole) return a.whole ? -1 : 1;
    c = a.entry.name.text.length.compareTo(b.entry.name.text.length);
    if (c != 0) return c;
    return a.entry.order.compareTo(b.entry.order);
  }
}
