import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Resolves a likely local currency symbol from device location.
///
/// If location is unavailable or denied, it falls back to locale country code.
class CurrencyGeolocationService {
  Future<String?> detectCurrencySymbol() async {
    final locationCode = await _countryCodeFromLocation();
    final locationSymbol = _symbolForCountryCode(locationCode);
    if (locationSymbol != null) return locationSymbol;

    final localeCode = PlatformDispatcher.instance.locale.countryCode;
    return _symbolForCountryCode(localeCode);
  }

  Future<String?> _countryCodeFromLocation() async {
    if (kIsWeb) return null;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      );
      final marks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      return marks.isEmpty ? null : marks.first.isoCountryCode;
    } catch (_) {
      return null;
    }
  }

  String? _symbolForCountryCode(String? countryCode) {
    final code = countryCode?.trim().toUpperCase();
    if (code == null || code.isEmpty) return null;
    return _currencyByCountryCode[code];
  }

  static const Map<String, String> _currencyByCountryCode = {
    'US': r'$',
    'CA': r'$',
    'AU': r'$',
    'NZ': r'$',
    'SG': r'$',
    'HK': r'$',
    'JP': '¥',
    'CN': '¥',
    'GB': '£',
    'IN': '₹',
    'KR': '₩',
    'RU': '₽',
    'BR': r'R$',
    'CH': 'CHF',
    'SE': 'kr',
    'NO': 'kr',
    'DK': 'kr',
    'PL': 'zł',
    'TR': '₺',
    'ZA': 'R',
    'MX': r'$',
    'AR': r'$',
    'CL': r'$',
    'CO': r'$',
    'AE': 'د.إ',
    'SA': '﷼',
    'TH': '฿',
    'VN': '₫',
    'UA': '₴',
    'CZ': 'Kč',
    'HU': 'Ft',
    'RO': 'lei',
    'BG': 'лв',
    'ID': 'Rp',

    // Euro area defaults to euro symbol.
    'AT': '€',
    'BE': '€',
    'CY': '€',
    'DE': '€',
    'EE': '€',
    'ES': '€',
    'FI': '€',
    'FR': '€',
    'GR': '€',
    'HR': '€',
    'IE': '€',
    'IT': '€',
    'LT': '€',
    'LU': '€',
    'LV': '€',
    'MT': '€',
    'NL': '€',
    'PT': '€',
    'SI': '€',
    'SK': '€',
  };
}
