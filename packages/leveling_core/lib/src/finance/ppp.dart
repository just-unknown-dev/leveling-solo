import 'currency.dart';
import 'ppp_table.g.dart';

/// Converts money to and from INR purchasing-power parity (INR-PPP).
///
/// INR-PPP answers "how many rupees buy in India what this amount buys at
/// home", so finance targets defined in rupees scale fairly to every currency.
class PppTable {
  const PppTable(this._inrPerUnit);

  /// Table generated from World Bank data (see tool/generate_ppp_table.dart).
  static const PppTable standard = PppTable(kPppInrPerUnit);

  final Map<String, double> _inrPerUnit;

  bool supports(String currency) =>
      _inrPerUnit.containsKey(currency.toUpperCase());

  /// INR-PPP per unit of [currency]. Unknown currencies are treated as INR.
  double inrPerUnit(String currency) =>
      _inrPerUnit[currency.toUpperCase()] ?? 1.0;

  double toInr(Money money) => money.major * inrPerUnit(money.currency);

  /// Converts an INR-PPP amount into [currency].
  Money fromInr(double inr, String currency) =>
      Money.fromMajor(inr / inrPerUnit(currency), currency.toUpperCase());
}
