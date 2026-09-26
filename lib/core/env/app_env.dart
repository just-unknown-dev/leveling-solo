import 'package:flutter/foundation.dart';

/// Central access point for compile-time environment configuration.
///
/// Values come from `--dart-define-from-file=env/<profile>.json` (see
/// `env/`), so nothing is bundled as an asset and the same mechanism works on
/// Android and web. When `APP_ENV` is not provided, release builds resolve to
/// PROD and every other build mode to DEV.
abstract final class AppEnv {
  static const String profileDev = 'DEV';
  static const String profileUat = 'UAT';
  static const String profileProd = 'PROD';

  static const String _compileTimeProfile = String.fromEnvironment('APP_ENV');

  static const bool _compileTimeFirebaseEnabled = bool.fromEnvironment(
    'FIREBASE_ENABLED',
    defaultValue: true,
  );

  /// Active profile: DEV, UAT or PROD.
  static String get appEnv => _normalizeProfile(_compileTimeProfile);

  static bool get isProd => appEnv == profileProd;

  static bool get firebaseEnabled => _compileTimeFirebaseEnabled;

  /// OAuth "web client" id for Google Sign-In on Android. Optional: when empty
  /// the value generated from google-services.json is used.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// reCAPTCHA v3 site key for App Check on the web. Optional: web App Check
  /// stays off while it is empty.
  static const String recaptchaSiteKey = String.fromEnvironment(
    'RECAPTCHA_SITE_KEY',
  );

  static String _normalizeProfile(String raw) {
    final value = raw.trim().toUpperCase();
    if (value == profileDev) return profileDev;
    if (value == profileUat) return profileUat;
    if (value == profileProd) return profileProd;
    return kReleaseMode ? profileProd : profileDev;
  }
}
