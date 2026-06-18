import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

/// Initializes Firebase if configured. Safe to call unconditionally: when the
/// project is not yet configured (or init fails), [isReady] stays `false` and
/// the app degrades to local-only mode.
abstract final class FirebaseBootstrap {
  static bool _ready = false;

  /// Whether Firebase (Auth + Firestore) is available this session.
  static bool get isReady => _ready;

  static Future<void> init() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      debugPrint(
        'FirebaseBootstrap: not configured — running in local-only mode. '
        'Run `flutterfire configure` to enable cloud sync.',
      );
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
