import '../../../core/data/config/config_parser.dart';
import '../../../core/data/config/config_registry.dart';

/// Market exchange rates from `assets/data/finances/currency.json`, used only
/// to total transactions logged in different currencies for display.
///
/// Level rules never use these rates: they compare purchasing power via
/// `PppTable` instead.
class FinanceCurrencyService {
  FinanceCurrencyService(this._registry);

  final ConfigRegistry _registry;

  static const String _path = 'assets/data/finances/currency.json';

  /// Shown first in currency pickers (India first, then common currencies).
  static const List<String> featuredCodes = [
    'INR', 'USD', 'EUR', 'GBP', 'AED', 'SGD', 'JPY', 'CNY', 'KRW', //
    'SEK', 'BRL', 'AUD', 'CAD',
  ];

  Map<String, double> _inrPerUnit = const {'INR': 1.0};

  List<String> get codes => (_inrPerUnit.keys.toList()..sort());

  bool supports(String code) => _inrPerUnit.containsKey(code.toUpperCase());

  Future<void> load() async {
    _inrPerUnit = await _registry.preload(
      _path,
      const FunctionConfigParser(_parseRates),
    );
  }

  static Map<String, double> _parseRates(Object? raw) {
    final root = raw as Map<String, dynamic>;
    final rates = <String, double>{'INR': 1.0};
    for (final item
        in (root['currencies'] as List).cast<Map<String, dynamic>>()) {
      final code = (item['code'] as String?)?.trim().toUpperCase();
      final rate = item['inr_per_unit'];
      if (code == null || code.isEmpty || rate is! num || rate <= 0) continue;
      rates[code] = rate.toDouble();
    }
    return rates;
  }

  /// Converts [amount] (major units) from one currency to another at market
  /// rates. Unknown currencies are treated as INR.
  double convert(double amount, {required String from, required String to}) {
    if (from == to) return amount;
    final fromRate = _inrPerUnit[from.toUpperCase()] ?? 1.0;
    final toRate = _inrPerUnit[to.toUpperCase()] ?? 1.0;
    return amount * fromRate / toRate;
  }
}
