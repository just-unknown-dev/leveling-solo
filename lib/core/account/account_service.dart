import '../../features/auth/auth_controller.dart';
import '../data/sync/sync_service.dart';
import '../leveling/xp_engine.dart';
import '../services/notification_service.dart';
import 'local_data_scope.dart';

/// Account actions that span auth, sync and local data: sign-out and
/// account deletion (a Play Store requirement for apps with accounts).
class AccountService {
  AccountService({
    required AuthController auth,
    required SyncService sync,
    required LocalDataScope scope,
    required XpEngine xp,
    required NotificationService notifications,
    required Future<void> Function() reloadAll,
  }) : _auth = auth,
       _sync = sync,
       _scope = scope,
       _xp = xp,
       _notifications = notifications,
       _reloadAll = reloadAll;

  final AuthController _auth;
  final SyncService _sync;
  final LocalDataScope _scope;
  final XpEngine _xp;
  final NotificationService _notifications;
  final Future<void> Function() _reloadAll;

  /// Uploads what it can, removes this account's data from the device and
  /// starts a fresh guest session. Data stays in the account in the cloud.
  Future<void> signOut() async {
    await _sync.pushAll();
    await _sync.suspend();
    try {
      await _clearDevice();
      await _auth.signOut();
    } finally {
      _sync.resume();
    }
    await _reloadAll();
  }

  /// Permanently deletes the account and all its data, in the cloud and on
  /// this device. Named accounts must confirm identity first: email accounts
  /// pass their [password], Google accounts sign in again.
  ///
  /// Returns false (and changes nothing) if confirmation or deletion fails;
  /// [AuthController.errorMessage] then explains why.
  Future<bool> deleteAccount({String? password}) async {
    if (_auth.hasAccount && !await _auth.reauthenticate(password: password)) {
      return false;
    }
    final uid = _auth.uid;
    await _sync.suspend();
    try {
      if (_auth.hasCloudSession) {
        await _sync.deleteRemoteData(uid);
        if (!await _auth.deleteFirebaseUser()) return false;
      }
      await _clearDevice();
      await _auth.signOut();
    } finally {
      _sync.resume();
    }
    await _reloadAll();
    return true;
  }

  Future<void> _clearDevice() async {
    await _notifications.cancelAll();
    await _scope.wipe();
    await _xp.load();
  }
}
