import 'package:leveling_core/leveling_core.dart';

/// A single document to upload, produced by a [SyncableRepository].
class SyncPush {
  SyncPush({
    required this.collection,
    required this.docId,
    required this.data,
    required this.markSynced,
  });

  /// Firestore subcollection name under `users/{uid}/...`.
  final String collection;

  /// Stable document id: the row's cross-device uid.
  final String docId;

  /// Serialized row data.
  final Map<String, dynamic> data;

  /// Clears the local outbox flag once the upload succeeded (only if the row
  /// did not change meanwhile).
  final Future<void> Function() markSynced;
}

/// A repository whose rows sync with the cloud.
abstract interface class SyncableRepository {
  /// Rows waiting to be uploaded (`synced = false`), tombstones included.
  Future<List<SyncPush>> collectPending();

  /// Collections to download from the cloud.
  List<String> get pullCollections;

  /// Merges one downloaded document (last writer wins on `updated_at`).
  /// Returns the days whose XP must be re-derived, or `null` when the local
  /// copy was already as new (e.g. the echo of this device's own upload).
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  );
}
