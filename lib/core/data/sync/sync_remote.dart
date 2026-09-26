import 'syncable.dart';

/// A document received from the cloud.
class RemoteDoc {
  const RemoteDoc({
    required this.id,
    required this.data,
    required this.serverMillis,
  });

  final String id;
  final Map<String, dynamic> data;

  /// Server-assigned write time (ms since epoch); drives the pull cursor.
  final int serverMillis;
}

/// The cloud side of sync. Firestore in the app ([FirestoreSyncRemote]); an
/// in-memory fake in tests, so two simulated devices can share one "server".
abstract interface class SyncRemote {
  /// Writes [docs] to `users/{uid}/{collection}`, stamping each with a server
  /// timestamp and [env]. Completes when the server has accepted them.
  Future<void> write(
    String uid,
    String collection,
    List<SyncPush> docs, {
    required String env,
  });

  /// Documents of `users/{uid}/{collection}` written after [afterMillis],
  /// first as a batch of everything newer, then live as they change.
  Stream<List<RemoteDoc>> watch(
    String uid,
    String collection, {
    required int afterMillis,
  });

  /// The profile document holding synced settings.
  Stream<Map<String, dynamic>?> watchProfile(String uid);

  /// Merges [fields] into the profile document.
  Future<void> mergeProfile(String uid, Map<String, dynamic> fields);

  /// Deletes every document the user owns (account deletion).
  Future<void> deleteUserData(String uid, Iterable<String> collections);
}
