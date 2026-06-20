import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads currency modifiers from assets/data/finances/currency.json and
/// resolves a progression modifier for a display currency symbol.
class FinanceCurrencyService {
  static const String _path = 'assets/data/finances/currency.json';

  Map<String, double> _modifierByCode = const {};
  bool _loaded = false;

  bool get isLoaded => _loaded;

  Future<void> load() async {
    try {
      final jsonString = await rootBundle.loadString(_path);
      final root = jsonDecode(jsonString);
      if (root is! Map<String, dynamic>) {
        _modifierByCode = const {};
        _loaded = true;
        return;
      }
      final currencies = root['currencies'];
      if (currencies is! List) {
        _modifierByCode = const {};
        _loaded = true;
        return;
      }

      final map = <String, double>{};
      for (final item in currencies) {
        if (item is! Map) continue;
        final codeRaw = item['code'];
        final modRaw = item['finance_level_modifier'];
        if (codeRaw is! String || modRaw is! num) continue;
        final code = codeRaw.trim().toUpperCase();
        if (code.isEmpty) continue;
        map[code] = modRaw.toDouble();
      }
      _modifierByCode = map;
      _loaded = true;
    } catch (_) {
      _modifierByCode = const {};
      _loaded = true;
    }
  }

  /// Returns a modifier for [symbol], defaulting to 1.0 when unresolved.
  double modifierForSymbol(String symbol) {
    final trimmed = symbol.trim();
    if (trimmed.isEmpty) return 1.0;
    final code = _symbolToPrimaryCode[trimmed];
    if (code == null) return 1.0;
    return _modifierByCode[code] ?? 1.0;
  }

  static const Map<String, String> _symbolToPrimaryCode = {
    r'$': 'USD',
    '€': 'EUR',
    '£': 'GBP',
    '₹': 'INR',
    '¥': 'JPY',
    '₩': 'KRW',
    '₽': 'RUB',
    r'R$': 'BRL',
    'CHF': 'CHF',
    'kr': 'SEK',
    'zł': 'PLN',
    '₺': 'TRY',
    '฿': 'THB',
    '₫': 'VND',
    '₴': 'UAH',
    'Kč': 'CZK',
    'Ft': 'HUF',
    'lei': 'RON',
    'лв': 'BGN',
    'Rp': 'IDR',
    'د.إ': 'AED',
    '﷼': 'SAR',
  };
}
