import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../features/auth/auth_controller.dart';
import '../../firebase/firebase_bootstrap.dart';
import '../../services/connectivity_service.dart';

/// A single document to mirror to Firestore, produced by a [SyncableRepository].
class SyncPush {
  SyncPush({
    required this.collection,
    required this.docId,
    required this.data,
    required this.markSynced,
  });

  /// Firestore subcollection name under `users/{uid}/...`.
  final String collection;

  /// Stable document id (the local row id as a string).
  final String docId;

  /// Serialized row data.
  final Map<String, dynamic> data;

  /// Marks the local row as synced once the push succeeds.
  final Future<void> Function() markSynced;
}

/// A repository whose unsynced rows can be mirrored to Firestore.
abstract interface class SyncableRepository {
  /// Returns the documents currently flagged for sync (`synced = false`).
  Future<List<SyncPush>> collectPending();
}

/// Mirrors local data to Firestore under `users/{uid}/...` subcollections.
///
/// The local just_database is always the source of truth; this service pushes
/// rows flagged `synced = false` when Firebase is configured and the device is
/// online. It is a no-op otherwise, so callers can fire it unconditionally.
class SyncService {
  SyncService({
    required List<SyncableRepository> repositories,
    required AuthController auth,
    required ConnectivityService connectivity,
  }) : _repositories = repositories,
       _auth = auth,
       _connectivity = connectivity;

  final List<SyncableRepository> _repositories;
  final AuthController _auth;
  final ConnectivityService _connectivity;

  bool _busy = false;

  bool get _canSync =>
      FirebaseBootstrap.isReady && _connectivity.isOnline.value;

  CollectionReference<Map<String, dynamic>> _userCollection(String name) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(_auth.uid)
          .collection(name);

  /// Pushes all unsynced rows from every registered repository to Firestore.
  Future<void> pushAll() async {
    if (!_canSync || _busy) return;
    _busy = true;
    try {
      for (final repo in _repositories) {
        final pending = await repo.collectPending();
        for (final push in pending) {
          await _userCollection(
            push.collection,
          ).doc(push.docId).set(push.data, SetOptions(merge: true));
          await push.markSynced();
        }
      }
    } catch (e) {
      debugPrint('SyncService.pushAll failed (will retry later): $e');
    } finally {
      _busy = false;
    }
  }

  /// Hook for connectivity changes — flush pending writes when back online.
  void start() {
    _connectivity.isOnline.addListener(() {
      if (_connectivity.isOnline.value) pushAll();
    });
  }
}
