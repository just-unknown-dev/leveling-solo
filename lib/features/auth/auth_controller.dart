import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:just_signals/just_signals.dart';

import '../../core/data/storage/kv_service.dart';
import '../../core/data/storage/storage_keys.dart';
import '../../core/env/app_env.dart';
import '../../core/firebase/firebase_bootstrap.dart';
import '../../l10n/l10n.dart';
import 'app_user.dart';

/// Handles authentication:
///
/// * **Firebase available** — anonymous sign-in on first launch, upgradeable
///   to email/password or Google while keeping the same uid (account linking).
/// * **Offline / local-only** — a persisted local guest uid, so the rest of
///   the app always has an owner to scope data by.
class AuthController {
  AuthController(this._kv) {
    currentUser.addListener(
      () => cloudUid.value = hasCloudSession ? currentUser.value!.uid : null,
    );
  }

  final KvService _kv;

  /// Upper bound for network sign-in so an offline first launch never hangs
  /// the startup screen.
  static const Duration _signInTimeout = Duration(seconds: 10);

  StreamSubscription<fb.User?>? _authSub;
  bool _googleInitialized = false;

  /// Reactive current user; also used as the router's refresh listenable.
  final Signal<AppUser?> currentUser = Signal<AppUser?>(null);

  /// The Firebase uid while there is a cloud session (drives sync), else null.
  final Signal<String?> cloudUid = Signal<String?>(null);
  final Signal<bool> isBusy = Signal<bool>(false);
  final Signal<String?> errorMessage = Signal<String?>(null);

  bool get _firebaseReady => FirebaseBootstrap.isReady;

  bool get cloudAvailable => _firebaseReady;

  String get uid => currentUser.value?.uid ?? 'local-guest';

  /// Whether the session belongs to a Firebase user (and can be synced).
  bool get hasCloudSession {
    final user = currentUser.value;
    return user != null && !user.isLocal;
  }

  /// A named account (email or Google), as opposed to a guest.
  bool get hasAccount {
    final user = currentUser.value;
    return user != null && !user.isLocal && !user.isAnonymous;
  }

  /// Whether the account signs in with a password, so sensitive actions ask
  /// for it. Google accounts confirm by signing in with Google again.
  bool get usesPassword {
    if (!hasAccount || !_firebaseReady) return false;
    final user = fb.FirebaseAuth.instance.currentUser;
    return user?.providerData.any((p) => p.providerId == 'password') ?? false;
  }

  /// Establishes a session. Called once during bootstrap.
  Future<void> init() async {
    if (_firebaseReady) {
      _authSub = fb.FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          currentUser.value = _mapFirebase(user);
        } else if (currentUser.value?.isLocal != true) {
          // Keep an offline local-guest session instead of bouncing to /auth.
          currentUser.value = null;
        }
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

  Future<void> dispose() async {
    await _authSub?.cancel();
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

  /// Signs in anonymously with Firebase. When that fails (offline first
  /// launch, timeout, misconfiguration) the user continues as a local guest so
  /// the app stays usable; sign-in is retried on the next launch.
  Future<void> signInAnonymously() async {
    if (!_firebaseReady) return _ensureLocalGuest();
    final ok = await _run(() async {
      final cred = await fb.FirebaseAuth.instance.signInAnonymously().timeout(
        _signInTimeout,
      );
      currentUser.value = _mapFirebase(cred.user!);
    });
    if (!ok) await _ensureLocalGuest();
  }

  Future<bool> signInWithEmail(String email, String password) async {
    if (!_requireCloud()) return false;
    return _run(() async {
      final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      currentUser.value = _mapFirebase(cred.user!);
    });
  }

  /// Creates an email/password account. A guest session is upgraded in place
  /// (same uid), so everything logged so far stays attached.
  Future<bool> registerWithEmail(String email, String password) async {
    if (!_requireCloud()) return false;
    return _run(() async {
      final credential = fb.EmailAuthProvider.credential(
        email: email.trim(),
        password: password,
      );
      await _linkOrSignIn(credential);
    });
  }

  /// Signs in with Google. A guest session is upgraded in place; if the
  /// Google account already exists, it is signed in instead and this device's
  /// guest data is merged into it by sync.
  Future<bool> signInWithGoogle() async {
    if (!_requireCloud()) return false;
    return _run(() async {
      if (kIsWeb) {
        final provider = fb.GoogleAuthProvider();
        final current = fb.FirebaseAuth.instance.currentUser;
        fb.UserCredential cred;
        if (current != null && current.isAnonymous) {
          try {
            cred = await current.linkWithPopup(provider);
          } on fb.FirebaseAuthException catch (e) {
            if (e.code != 'credential-already-in-use') rethrow;
            cred = await fb.FirebaseAuth.instance.signInWithPopup(provider);
          }
        } else {
          cred = await fb.FirebaseAuth.instance.signInWithPopup(provider);
        }
        currentUser.value = _mapFirebase(cred.user!);
      } else {
        await _linkOrSignIn(await _googleCredential());
      }
    });
  }

  Future<fb.AuthCredential> _googleCredential() async {
    if (!_googleInitialized) {
      final serverClientId = AppEnv.googleServerClientId;
      await GoogleSignIn.instance.initialize(
        serverClientId: serverClientId.isEmpty ? null : serverClientId,
      );
      _googleInitialized = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    return fb.GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
  }

  Future<void> _linkOrSignIn(fb.AuthCredential credential) async {
    final current = fb.FirebaseAuth.instance.currentUser;
    fb.UserCredential cred;
    if (current != null && current.isAnonymous) {
      try {
        cred = await current.linkWithCredential(credential);
      } on fb.FirebaseAuthException catch (e) {
        if (e.code != 'credential-already-in-use' &&
            e.code != 'email-already-in-use') {
          rethrow;
        }
        cred = await fb.FirebaseAuth.instance.signInWithCredential(
          e.credential ?? credential,
        );
      }
    } else {
      cred = await fb.FirebaseAuth.instance.signInWithCredential(credential);
    }
    currentUser.value = _mapFirebase(cred.user!);
  }

  /// Confirms identity before sensitive actions (account deletion).
  /// Email accounts need their [password]; Google accounts sign in again.
  Future<bool> reauthenticate({String? password}) async {
    final user = fb.FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return _run(() async {
      final providers = user.providerData.map((p) => p.providerId).toSet();
      if (providers.contains('password')) {
        await user.reauthenticateWithCredential(
          fb.EmailAuthProvider.credential(
            email: user.email ?? '',
            password: password ?? '',
          ),
        );
      } else if (providers.contains('google.com')) {
        if (kIsWeb) {
          await user.reauthenticateWithPopup(fb.GoogleAuthProvider());
        } else {
          await user.reauthenticateWithCredential(await _googleCredential());
        }
      }
    });
  }

  /// Deletes the Firebase user (call [reauthenticate] first).
  Future<bool> deleteFirebaseUser() async {
    final user = fb.FirebaseAuth.instance.currentUser;
    if (user == null) return true;
    return _run(() => user.delete());
  }

  /// Ends the session and starts a fresh guest session.
  Future<void> signOut() async {
    if (!_firebaseReady) {
      await _kv.delete(StorageKeys.localUserId);
      currentUser.value = null;
      await _ensureLocalGuest();
      return;
    }
    if (!kIsWeb && _googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
    await fb.FirebaseAuth.instance.signOut();
    currentUser.value = null;
    await signInAnonymously();
  }

  bool _requireCloud() {
    if (_firebaseReady) return true;
    errorMessage.value = L10n.current.authNeedsConnection;
    return false;
  }

  Future<bool> _run(Future<void> Function() action) async {
    isBusy.value = true;
    errorMessage.value = null;
    try {
      await action();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyAuthError(e);
      return false;
    } on GoogleSignInException catch (e) {
      errorMessage.value = e.code == GoogleSignInExceptionCode.canceled
          ? null
          : L10n.current.authGoogleFailed;
      return false;
    } catch (e) {
      errorMessage.value = L10n.current.commonSomethingWrong;
      debugPrint('AuthController: $e');
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  static String _friendlyAuthError(fb.FirebaseAuthException e) {
    final l10n = L10n.current;
    return switch (e.code) {
      'invalid-email' => l10n.authInvalidEmail,
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => l10n.authWrongCredentials,
      'email-already-in-use' => l10n.authEmailInUse,
      'weak-password' => l10n.authWeakPassword,
      'requires-recent-login' => l10n.authRecentLogin,
      'network-request-failed' => l10n.authNetworkFailed,
      'too-many-requests' => l10n.authTooManyRequests,
      _ => e.message ?? l10n.authFailed,
    };
  }

  AppUser _mapFirebase(fb.User user) => AppUser(
    uid: user.uid,
    email: user.email,
    displayName: user.displayName,
    isAnonymous: user.isAnonymous,
    isLocal: false,
  );
}
