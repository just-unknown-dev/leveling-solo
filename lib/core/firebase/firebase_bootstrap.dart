import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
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
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      _ready = true;
    } catch (e, st) {
      debugPrint('FirebaseBootstrap: init failed, local-only mode. $e\n$st');
      _ready = false;
    }
  }
}
