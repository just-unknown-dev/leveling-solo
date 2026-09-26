import 'dart:async';

import 'package:leveling_solo/core/data/sync/sync_remote.dart';
import 'package:leveling_solo/core/data/sync/syncable.dart';

/// A shared in-memory "server" for sync tests. Several devices (harnesses)
/// can point at the same instance.
class MemorySyncRemote implements SyncRemote {
  int _serverClock = 0;
  final Map<String, Map<String, ({Map<String, dynamic> data, int ms})>> _docs =
      {};
  final Map<String, Map<String, dynamic>> _profiles = {};
  final StreamController<String> _changes = StreamController.broadcast(
    sync: true,
  );

  /// When true, writes fail (simulates a server outage).
  bool failWrites = false;

  int get documentCount =>
      _docs.values.fold(0, (sum, collection) => sum + collection.length);

  Map<String, dynamic>? document(String uid, String collection, String id) =>
      _docs['$uid/$collection']?[id]?.data;

  /// Documents stored in `users/{uid}/{collection}` (tombstones included).
  int countIn(String uid, String collection) =>
      _docs['$uid/$collection']?.length ?? 0;

  @override
  Future<void> write(
    String uid,
    String collection,
    List<SyncPush> docs, {
    required String env,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (failWrites) throw StateError('server unavailable');
    final key = '$uid/$collection';
    final store = _docs.putIfAbsent(key, () => {});
    for (final doc in docs) {
      store[doc.docId] = (data: {...doc.data, 'env': env}, ms: ++_serverClock);
    }
    _changes.add(key);
  }

  @override
  Stream<List<RemoteDoc>> watch(
    String uid,
    String collection, {
    required int afterMillis,
  }) {
    final key = '$uid/$collection';
    var cursor = afterMillis;
    late StreamController<List<RemoteDoc>> controller;
    StreamSubscription<String>? sub;

    void emitNewer() {
      final newer = [
        for (final entry in (_docs[key] ?? const {}).entries)
          if (entry.value.ms > cursor)
            RemoteDoc(
              id: entry.key,
              data: {...entry.value.data},
              serverMillis: entry.value.ms,
            ),
      ]..sort((a, b) => a.serverMillis.compareTo(b.serverMillis));
      if (newer.isEmpty) return;
      cursor = newer.last.serverMillis;
      controller.add(newer);
    }

    controller = StreamController<List<RemoteDoc>>(
      onListen: () {
        sub = _changes.stream.where((k) => k == key).listen((_) => emitNewer());
        emitNewer();
      },
      onCancel: () async {
        await sub?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    final key = '$uid/profile';
    late StreamController<Map<String, dynamic>?> controller;
    StreamSubscription<String>? sub;
    controller = StreamController<Map<String, dynamic>?>(
      onListen: () {
        sub = _changes.stream
            .where((k) => k == key)
            .listen((_) => controller.add(_profiles[uid]));
        if (_profiles[uid] != null) controller.add(_profiles[uid]);
      },
      onCancel: () async {
        await sub?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> mergeProfile(String uid, Map<String, dynamic> fields) async {
    await Future<void>.delayed(Duration.zero);
    if (failWrites) throw StateError('server unavailable');
    final profile = _profiles.putIfAbsent(uid, () => {});
    for (final entry in fields.entries) {
      final existing = profile[entry.key];
      if (existing is Map && entry.value is Map) {
        profile[entry.key] = {...existing, ...entry.value as Map};
      } else {
        profile[entry.key] = entry.value;
      }
    }
    _changes.add('$uid/profile');
  }

  @override
  Future<void> deleteUserData(String uid, Iterable<String> collections) async {
    _docs.removeWhere((key, _) => key.startsWith('$uid/'));
    _profiles.remove(uid);
  }
}
