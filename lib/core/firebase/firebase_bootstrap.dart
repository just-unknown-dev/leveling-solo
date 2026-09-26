import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../env/app_env.dart';
import 'firebase_options.dart';

/// Initializes Firebase if configured. Safe to call unconditionally: when the
/// project is not yet configured (or init fails), [isReady] stays `false` and
/// the app degrades to local-only mode.
abstract final class FirebaseBootstrap {
  static bool _ready = false;

  /// Whether Firebase (Auth + Firestore) is available this session.
  static bool get isReady => _ready;

  static Future<void> init() async {
    if (!AppEnv.firebaseEnabled) {
      _ready = false;
      debugPrint('FirebaseBootstrap: disabled by FIREBASE_ENABLED=false');
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // The local database is the offline store and the only outbox, so
      // Firestore's own cache is off: no second queue of pending writes.
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: false,
      );
      await _activateAppCheck();
      _configureCrashlytics();
      _ready = true;
    } catch (e, st) {
      debugPrint('FirebaseBootstrap: init failed, local-only mode. $e\n$st');
      _ready = false;
    }
  }

  static Future<void> _activateAppCheck() async {
    try {
      if (kIsWeb) {
        if (AppEnv.recaptchaSiteKey.isEmpty) return;
        await FirebaseAppCheck.instance.activate(
          webProvider: ReCaptchaV3Provider(AppEnv.recaptchaSiteKey),
        );
      } else {
        await FirebaseAppCheck.instance.activate(
          androidProvider: kReleaseMode
              ? AndroidProvider.playIntegrity
              : AndroidProvider.debug,
          appleProvider: kReleaseMode
              ? AppleProvider.appAttest
              : AppleProvider.debug,
        );
      }
    } catch (e) {
      // App Check is enforced server-side; failing to attest only means
      // requests may be rejected once enforcement is on.
      debugPrint('FirebaseBootstrap: App Check not activated. $e');
    }
  }

  static void _configureCrashlytics() {
    if (kIsWeb) return; // Crashlytics has no web SDK.
    final crashlytics = FirebaseCrashlytics.instance;
    crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }
}
