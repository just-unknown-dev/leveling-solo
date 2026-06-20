import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Central access point for runtime environment variables.
abstract final class AppEnv {
  static const String profileDev = 'DEV';
  static const String profileUat = 'UAT';
  static const String profileProd = 'PROD';

  static bool _loaded = false;
  static String _activeProfile = profileDev;

  static const String _compileTimeProfile = String.fromEnvironment(
    'APP_ENV',
    defaultValue: profileDev,
  );

  /// Loads variables from the profile env file (for example `.env.dev`).
  ///
  /// Selection comes from `--dart-define=APP_ENV=DEV|UAT|PROD`.
  /// Falls back to `.env` when the profile file is missing.
  static Future<void> load() async {
    if (_loaded) return;
    _activeProfile = _normalizeProfile(_compileTimeProfile);
    final profileFile = _fileForProfile(_activeProfile);

    try {
      await dotenv.load(fileName: profileFile);
    } catch (e, st) {
      debugPrint(
        'AppEnv: $profileFile not loaded, trying .env fallback. $e\n$st',
      );
      try {
        await dotenv.load(fileName: '.env');
      } catch (fallbackError, fallbackSt) {
        debugPrint(
          'AppEnv: .env fallback not loaded, using defaults. '
          '$fallbackError\n$fallbackSt',
        );
      }
    }
    _loaded = true;
  }

  static String get appEnv => _getString('APP_ENV', fallback: _activeProfile);

  static bool get firebaseEnabled =>
      _getBool('FIREBASE_ENABLED', fallback: true);

  static String _normalizeProfile(String raw) {
    final value = raw.trim().toUpperCase();
    if (value == profileUat) return profileUat;
    if (value == profileProd) return profileProd;
    return profileDev;
  }

  static String _fileForProfile(String profile) {
    switch (profile) {
      case profileUat:
        return '.env.uat';
      case profileProd:
        return '.env.prod';
      case profileDev:
      default:
        return '.env.dev';
    }
  }

  static String _getString(String key, {required String fallback}) {
    final value = dotenv.env[key]?.trim();
    return (value == null || value.isEmpty) ? fallback : value;
  }

  static bool _getBool(String key, {required bool fallback}) {
    final value = dotenv.env[key]?.trim().toLowerCase();
    if (value == null || value.isEmpty) return fallback;
    if (value == 'true' || value == '1' || value == 'yes' || value == 'on') {
      return true;
    }
    if (value == 'false' || value == '0' || value == 'no' || value == 'off') {
      return false;
    }
    return fallback;
  }
}
