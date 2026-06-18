import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:just_signals/just_signals.dart';

import '../../core/data/storage/kv_service.dart';
import '../../core/data/storage/storage_keys.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import 'app_user.dart';

/// Handles authentication for both modes:
///
/// * **Firebase configured** — anonymous sign-in on first launch, with optional
///   email/password upgrade. Mirrors [fb.FirebaseAuth] state into [currentUser].
/// * **Local-only** — generates and persists a guest uid via [KvService] so the
///   rest of the app always has a stable user id to scope data by.
class AuthController {
  AuthController(this._kv);

  final KvService _kv;

  /// Reactive current user; also used as the router's refresh listenable.
  final Signal<AppUser?> currentUser = Signal<AppUser?>(null);
  final Signal<bool> isBusy = Signal<bool>(false);
  final Signal<String?> errorMessage = Signal<String?>(null);

  bool get _firebaseReady => FirebaseBootstrap.isReady;

  String get uid => currentUser.value?.uid ?? 'local-guest';

  /// Establishes a session. Called once during bootstrap.
  Future<void> init() async {
    if (_firebaseReady) {
      fb.FirebaseAuth.instance.authStateChanges().listen((user) {
        currentUser.value = user == null ? null : _mapFirebase(user);
      });
      if (fb.FirebaseAuth.instance.currentUser == null) {
        await signInAnonymously();
      } else {
        currentUser.value = _mapFirebase(fb.FirebaseAuth.instance.currentUser!);
      }
    } else {
      await _ensureLocalGuest();
    }
  }

  Future<void> _ensureLocalGuest() async {
    var uid = await _kv.readString(StorageKeys.localUserId);
    if (uid == null) {
      uid =
          'local-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(9999)}';
      await _kv.writeString(StorageKeys.localUserId, uid);
    }
    currentUser.value = AppUser(uid: uid, isAnonymous: true, isLocal: true);
  }

  Future<void> signInAnonymously() async {
    if (!_firebaseReady) return _ensureLocalGuest();
    await _run(() async {
      final cred = await fb.FirebaseAuth.instance.signInAnonymously();
      currentUser.value = _mapFirebase(cred.user!);
    });
  }

  Future<bool> signInWithEmail(String email, String password) async {
    if (!_firebaseReady) {
      errorMessage.value = 'Cloud accounts require Firebase configuration.';
      return false;
    }
    return _run(() async {
      final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      currentUser.value = _mapFirebase(cred.user!);
    });
  }

  /// Upgrades the current anonymous user to an email/password account, keeping
  /// the same uid so existing data stays attached.
  Future<bool> registerWithEmail(String email, String password) async {
    if (!_firebaseReady) {
      errorMessage.value = 'Cloud accounts require Firebase configuration.';
      return false;
    }
    return _run(() async {
      final current = fb.FirebaseAuth.instance.currentUser;
      final credential = fb.EmailAuthProvider.credential(
        email: email.trim(),
        password: password,
      );
      if (current != null && current.isAnonymous) {
        final linked = await current.linkWithCredential(credential);
        currentUser.value = _mapFirebase(linked.user!);
      } else {
        final created = await fb.FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: email.trim(),
              password: password,
            );
        currentUser.value = _mapFirebase(created.user!);
      }
    });
  }

  Future<void> signOut() async {
    if (!_firebaseReady) return;
    await fb.FirebaseAuth.instance.signOut();
    currentUser.value = null;
    await signInAnonymously();
  }

  Future<bool> _run(Future<void> Function() action) async {
    isBusy.value = true;
    errorMessage.value = null;
    try {
      await action();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Authentication failed.';
      return false;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  AppUser _mapFirebase(fb.User user) => AppUser(
    uid: user.uid,
    email: user.email,
    displayName: user.displayName,
    isAnonymous: user.isAnonymous,
    isLocal: false,
  );
}
