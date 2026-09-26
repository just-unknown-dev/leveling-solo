// Regenerates lib/src/finance/ppp_table.g.dart from World Bank data.
//
// Usage (from packages/leveling_core):
//   dart run tool/generate_ppp_table.dart [path/to/currency.json]
//
// Source: World Bank indicator PA.NUS.PRVT.PP — "PPP conversion factor,
// private consumption (LCU per international $)". For every currency in the
// app's currency.json it computes INR-PPP per unit = PPP(India) / PPP(country),
// i.e. how many rupees buy in India what one unit of that currency buys at
// home. Currencies without World Bank data fall back to their market rate
// scaled by the median PPP/market ratio of the currencies that do have data.
import 'dart:convert';
import 'dart:io';

const _indicatorUrl =
    'https://api.worldbank.org/v2/country/all/indicator/PA.NUS.PRVT.PP'
    '?format=json&mrv=5&per_page=2000';

/// Currency unions: priced at the median PPP of their member countries.
const _unions = {
  'EUR': {
    'AT', 'BE', 'BG', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', //
    'IE', 'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PT', 'SI', 'SK',
  },
  'XAF': {'CM', 'CF', 'TD', 'CG', 'GQ', 'GA'},
  'XOF': {'BJ', 'BF', 'CI', 'GW', 'ML', 'NE', 'SN', 'TG'},
  'XCD': {'AG', 'DM', 'GD', 'KN', 'LC', 'VC'},
  'XPF': {'PF', 'NC'},
};

/// Issuing country (ISO2) of currencies that several territories use.
/// currency.json lists users alphabetically, so the first name is not the
/// issuer (USD would otherwise be priced as American Samoa).
const _anchors = {
  'USD': 'US', 'AUD': 'AU', 'CHF': 'CH', 'DKK': 'DK', 'GBP': 'GB', //
  'ILS': 'IL', 'NOK': 'NO', 'NZD': 'NZ', 'ZAR': 'ZA', 'BAM': 'BA',
  'ANG': 'CW',
  // Names with accents or legacy spellings that do not match World Bank's.
  'TRY': 'TR', 'STN': 'ST', 'CDF': 'CD', 'YER': 'YE', 'SOS': 'SO', //
  'CUP': 'CU', 'VES': 'VE',
};

/// Currencies that follow another currency one-to-one (or replaced it).
const _sameAs = {
  'GGP': 'GBP', 'JEP': 'GBP', 'IMP': 'GBP', 'FKP': 'GBP', 'GIP': 'GBP', //
  'SHP': 'GBP', 'CNH': 'CNY', 'HRK': 'EUR', 'BGN': 'EUR',
};

/// currency.json country names that differ from World Bank names.
const _aliases = {
  'south korea': 'korea rep',
  'korea': 'korea rep',
  'russia': 'russian federation',
  'egypt': 'egypt arab rep',
  'iran': 'iran islamic rep',
  'hong kong sar': 'hong kong sar china',
  'hong kong': 'hong kong sar china',
  'macao sar': 'macao sar china',
  'macao': 'macao sar china',
  'turkey': 'turkiye',
  'vietnam': 'viet nam',
  'venezuela': 'venezuela rb',
  'yemen': 'yemen rep',
  'syria': 'syrian arab republic',
  'laos': 'lao pdr',
  'kyrgyzstan': 'kyrgyz republic',
  'slovakia': 'slovak republic',
  'gambia': 'gambia the',
  'bahamas': 'bahamas the',
  'brunei': 'brunei darussalam',
  'trinidad tobago': 'trinidad and tobago',
  'sao tome principe': 'sao tome and principe',
  'sierra leone legacy': 'sierra leone',
};

Future<void> main(List<String> args) async {
  final currencyPath = args.isNotEmpty
      ? args.first
      : '../../assets/data/finances/currency.json';
  final currencies = _loadCurrencies(currencyPath);
  final ppp = await _fetchPpp();

  final india = ppp.byIso2['IN'];
  if (india == null) throw StateError('No PPP value for India');

  final byName = {
    for (final entry in ppp.byIso2.entries) _norm(entry.value.name): entry.key,
  };

  double? medianOf(Set<String> members) {
    final values =
        members.map((c) => ppp.byIso2[c]?.value).whereType<double>().toList()
          ..sort();
    return values.isEmpty ? null : values[values.length ~/ 2];
  }

  double? pppFor(_Currency currency) {
    final union = _unions[currency.code];
    if (union != null) return medianOf(union);
    final anchor = _anchors[currency.code];
    if (anchor != null) return ppp.byIso2[anchor]?.value;
    for (final name in [currency.primaryCountry, ...currency.countryNames]) {
      var key = _norm(name);
      key = _aliases[key] ?? key;
      final iso2 = byName[key];
      if (iso2 != null) return ppp.byIso2[iso2]!.value;
    }
    return null;
  }

  final pppInr = <String, double>{};
  final ratios = <double>[];
  for (final currency in currencies.values) {
    final value = pppFor(currency);
    if (value == null) continue;
    final inrPerUnit = india.value / value;
    pppInr[currency.code] = inrPerUnit;
    if (currency.fxInrPerUnit > 0) {
      ratios.add(inrPerUnit / currency.fxInrPerUnit);
    }
  }
  for (final entry in _sameAs.entries) {
    final target = pppInr[entry.value];
    if (target != null && currencies.containsKey(entry.key)) {
      pppInr[entry.key] = target;
    }
  }

  ratios.sort();
  final medianRatio = ratios[ratios.length ~/ 2];
  final fallback = <String>{};
  for (final currency in currencies.values) {
    if (pppInr.containsKey(currency.code) || currency.fxInrPerUnit <= 0) {
      continue;
    }
    pppInr[currency.code] = currency.fxInrPerUnit * medianRatio;
    fallback.add(currency.code);
  }
  pppInr['INR'] = 1.0;

  final out = File('lib/src/finance/ppp_table.g.dart');
  out.writeAsStringSync(
    _render(pppInr, fallback, india.year, medianRatio, ppp.lastUpdated),
  );
  stdout.writeln(
    'Wrote ${pppInr.length} currencies (${fallback.length} via market-rate '
    'fallback: ${(fallback.toList()..sort()).join(', ')}) to ${out.path}',
  );
}

class _Currency {
  _Currency(
    this.code,
    this.primaryCountry,
    this.countryNames,
    this.fxInrPerUnit,
  );
  final String code;
  final String primaryCountry;
  final List<String> countryNames;
  final double fxInrPerUnit;
}

class _Ppp {
  _Ppp(this.name, this.value, this.year);
  final String name;
  final double value;
  final int year;
}

Map<String, _Currency> _loadCurrencies(String path) {
  var raw = File(path).readAsStringSync();
  if (raw.startsWith('﻿')) raw = raw.substring(1);
  final list = (jsonDecode(raw) as Map<String, dynamic>)['currencies'] as List;
  return {
    for (final item in list.cast<Map<String, dynamic>>())
      (item['code'] as String).toUpperCase(): _Currency(
        (item['code'] as String).toUpperCase(),
        item['primary_country'] as String? ?? '',
        (item['country_names'] as List? ?? const []).cast<String>(),
        (item['inr_per_unit'] as num?)?.toDouble() ?? 0,
      ),
  };
}

Future<({Map<String, _Ppp> byIso2, String lastUpdated})> _fetchPpp() async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(_indicatorUrl));
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('World Bank API returned ${response.statusCode}');
    }
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body) as List;
    final meta = decoded[0] as Map<String, dynamic>;
    final rows = (decoded[1] as List).cast<Map<String, dynamic>>();
    final latest = <String, _Ppp>{};
    for (final row in rows) {
      final value = (row['value'] as num?)?.toDouble();
      final country = row['country'] as Map<String, dynamic>;
      final iso2 = country['id'] as String;
      final year = int.parse(row['date'] as String);
      if (value == null || value <= 0) continue;
      final existing = latest[iso2];
      if (existing == null || existing.year < year) {
        latest[iso2] = _Ppp(country['value'] as String, value, year);
      }
    }
    return (byIso2: latest, lastUpdated: meta['lastupdated'] as String? ?? '');
  } finally {
    client.close();
  }
}

String _norm(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z ]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String _render(
  Map<String, double> table,
  Set<String> fallback,
  int indiaYear,
  double medianRatio,
  String lastUpdated,
) {
  final codes = table.keys.toList()..sort();
  final buffer = StringBuffer()
    ..writeln(
      '// GENERATED by tool/generate_ppp_table.dart. Do not edit by hand.',
    )
    ..writeln('//')
    ..writeln('// World Bank PA.NUS.PRVT.PP (PPP conversion factor, private')
    ..writeln(
      '// consumption), dataset updated $lastUpdated; India value from $indiaYear.',
    )
    ..writeln(
      '// Values: INR purchasing-power equivalent of one unit of each currency.',
    )
    ..writeln(
      '// Market-rate fallback (x${medianRatio.toStringAsFixed(4)}) for: '
      '${(fallback.toList()..sort()).join(', ')}.',
    )
    ..writeln()
    ..writeln('/// INR-PPP per unit of each ISO 4217 currency.')
    ..writeln('const Map<String, double> kPppInrPerUnit = {');
  for (final code in codes) {
    buffer.writeln("  '$code': ${_fmt(table[code]!)},");
  }
  buffer
    ..writeln('};')
    ..writeln()
    ..writeln(
      '/// Currencies priced from market rates because PPP data was missing.',
    )
    ..writeln('const Set<String> kPppFallbackCurrencies = {');
  for (final code in fallback.toList()..sort()) {
    buffer.writeln("  '$code',");
  }
  buffer.writeln('};');
  return buffer.toString();
}

String _fmt(double value) {
  final text = value.toStringAsPrecision(6);
  return text.contains('.') || text.contains('e') ? text : '$text.0';
}
