import 'dart:ui';

import 'package:intl/intl.dart';

/// Resolves the user's likely local currency from the device locale.
///
/// Uses the locale's default ISO 4217 currency (e.g. `en_IN` → INR), so no
/// location permission or network lookup is needed.
class LocaleCurrencyService {
  /// ISO currency code for the device locale, or `null` when the locale has no
  /// known number format.
  String? detectCurrencyCode() {
    final locale = _deviceLocale();
    if (locale == null) return null;
    final code = NumberFormat.simpleCurrency(locale: locale).currencyName;
    return code == null || code.trim().isEmpty ? null : code.trim();
  }

  String? _deviceLocale() {
    final locale = PlatformDispatcher.instance.locale;
    final candidates = [
      if (locale.countryCode?.isNotEmpty == true)
        '${locale.languageCode}_${locale.countryCode}',
      locale.languageCode,
    ];
    for (final candidate in candidates) {
      if (NumberFormat.localeExists(candidate)) return candidate;
    }
    return null;
  }
}
