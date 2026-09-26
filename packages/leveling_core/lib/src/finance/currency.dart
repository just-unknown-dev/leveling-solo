/// ISO 4217 minor-unit exponents (digits after the decimal point).
abstract final class CurrencyUnits {
  static const Map<String, int> _nonDefault = {
    // Zero-decimal currencies.
    'BIF': 0, 'CLP': 0, 'DJF': 0, 'GNF': 0, 'ISK': 0, 'JPY': 0, 'KMF': 0, //
    'KRW': 0, 'PYG': 0, 'RWF': 0, 'UGX': 0, 'UYI': 0, 'VND': 0, 'VUV': 0,
    'XAF': 0, 'XOF': 0, 'XPF': 0,
    // Three-decimal currencies.
    'BHD': 3, 'IQD': 3, 'JOD': 3, 'KWD': 3, 'LYD': 3, 'OMR': 3, 'TND': 3,
    // Unidad de Fomento.
    'CLF': 4,
  };

  /// Digits after the decimal point for [currencyCode] (2 unless listed).
  static int minorDigits(String currencyCode) =>
      _nonDefault[currencyCode.toUpperCase()] ?? 2;

  static int _scale(String currencyCode) {
    var scale = 1;
    for (var i = 0; i < minorDigits(currencyCode); i++) {
      scale *= 10;
    }
    return scale;
  }
}

/// An exact amount of money stored in integer minor units (paise, cents, ...).
///
/// Avoids floating-point drift in sums and cap checks.
class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);

  factory Money.fromMajor(double major, String currency) =>
      Money((major * CurrencyUnits._scale(currency)).round(), currency);

  /// Largest accepted amount (in major units) to keep arithmetic safe.
  static const int maxMajor = 1000000000000;

  final int minor;

  /// ISO 4217 code, e.g. `INR`.
  final String currency;

  double get major => minor / CurrencyUnits._scale(currency);

  bool get isZero => minor == 0;
  bool get isPositive => minor > 0;

  /// Parses user input such as `1,00,000.50`, `1 234.5` or `99`.
  ///
  /// Grouping separators (commas, spaces, apostrophes, underscores) are
  /// ignored and `.` is the decimal separator. Returns `null` for malformed
  /// input, for more decimals than [currency] allows, or above [maxMajor].
  static Money? tryParse(String input, String currency) {
    final cleaned = input.trim().replaceAll(RegExp(r"[\s,_']"), '');
    final match = RegExp(r'^(\d+)(?:\.(\d*))?$').firstMatch(cleaned);
    if (match == null) return null;
    final whole = match.group(1)!;
    final fraction = match.group(2) ?? '';
    final digits = CurrencyUnits.minorDigits(currency);
    if (fraction.length > digits) return null;
    final wholeValue = int.tryParse(whole);
    if (wholeValue == null || wholeValue > maxMajor) return null;
    final fractionValue = fraction.isEmpty
        ? 0
        : int.parse(fraction.padRight(digits, '0'));
    return Money(
      wholeValue * CurrencyUnits._scale(currency) + fractionValue,
      currency.toUpperCase(),
    );
  }

  Money operator +(Money other) {
    _checkSameCurrency(other);
    return Money(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _checkSameCurrency(other);
    return Money(minor - other.minor, currency);
  }

  void _checkSameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Currency mismatch: $currency vs ${other.currency}');
    }
  }

  /// Plain decimal string without grouping, e.g. `1234.50` (INR) or `1234` (JPY).
  String toPlainString() {
    final digits = CurrencyUnits.minorDigits(currency);
    if (digits == 0) return minor.toString();
    final scale = CurrencyUnits._scale(currency);
    final sign = minor < 0 ? '-' : '';
    final abs = minor.abs();
    return '$sign${abs ~/ scale}.${(abs % scale).toString().padLeft(digits, '0')}';
  }

  @override
  int compareTo(Money other) {
    _checkSameCurrency(other);
    return minor.compareTo(other.minor);
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '${toPlainString()} $currency';
}
