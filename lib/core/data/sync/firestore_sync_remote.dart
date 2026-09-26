import 'package:cloud_firestore/cloud_firestore.dart';

import 'sync_remote.dart';
import 'syncable.dart';

/// [SyncRemote] backed by Cloud Firestore.
///
/// Layout: `users/{uid}/{collection}/{docId}` plus `users/{uid}/profile/main`.
/// Every write carries `server_updated_at` (server time, drives pull cursors)
/// and `env` (DEV/UAT/PROD, so non-production data can be excluded later).
class FirestoreSyncRemote implements SyncRemote {
  FirestoreSyncRemote([FirebaseFirestore? firestore])
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String _serverStamp = 'server_updated_at';

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
    String name,
  ) => _db.collection('users').doc(uid).collection(name);

  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _collection(uid, 'profile').doc('main');

  @override
  Future<void> write(
    String uid,
    String collection,
    List<SyncPush> docs, {
    required String env,
  }) async {
    final batch = _db.batch();
    final target = _collection(uid, collection);
    for (final doc in docs) {
      batch.set(target.doc(doc.docId), {
        ...doc.data,
        _serverStamp: FieldValue.serverTimestamp(),
        'env': env,
      });
    }
    await batch.commit();
  }

  @override
  Stream<List<RemoteDoc>> watch(
    String uid,
    String collection, {
    required int afterMillis,
  }) => _collection(uid, collection)
      .where(
        _serverStamp,
        isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(afterMillis),
      )
      .orderBy(_serverStamp)
      .snapshots()
      .map(
        (snapshot) => [
          for (final change in snapshot.docChanges)
            if (change.type != DocumentChangeType.removed)
              ?_remoteDoc(change.doc),
        ],
      );

  RemoteDoc? _remoteDoc(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    final stamp = data?[_serverStamp];
    // Local, not yet acknowledged writes have no server time: skip them.
    if (data == null || stamp is! Timestamp) return null;
    return RemoteDoc(
      id: snapshot.id,
      data: {...data}..remove(_serverStamp),
      serverMillis: stamp.millisecondsSinceEpoch,
    );
  }

  @override
  Stream<Map<String, dynamic>?> watchProfile(String uid) =>
      _profile(uid).snapshots().map((snapshot) => snapshot.data());

  @override
  Future<void> mergeProfile(String uid, Map<String, dynamic> fields) =>
      _profile(uid).set({
        ...fields,
        _serverStamp: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  @override
  Future<void> deleteUserData(String uid, Iterable<String> collections) async {
    for (final name in [...collections, 'profile']) {
      final ref = _collection(uid, name);
      while (true) {
        final page = await ref.limit(400).get();
        if (page.docs.isEmpty) break;
        final batch = _db.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    }
    await _db.collection('users').doc(uid).delete();
  }
}
