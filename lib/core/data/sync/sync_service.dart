import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../database/app_database.dart';
import '../storage/kv_service.dart';
import '../storage/storage_keys.dart';
import 'sync_remote.dart';
import 'syncable.dart';

export 'syncable.dart';

enum SyncState { off, offline, idle, syncing, error }

/// What a batch of downloaded changes touched.
class SyncChanges {
  const SyncChanges({
    this.xpDates = const {},
    this.collections = const {},
    this.settings = false,
  });

  /// Days whose XP must be re-derived.
  final Set<LocalDate> xpDates;
  final Set<String> collections;

  /// Whether synced settings changed.
  final bool settings;
}

/// Two-way sync between the local database and the cloud (`users/{uid}/…`).
///
/// * **Push:** every row with `synced = false` (edits and tombstones) is
///   uploaded in batches. A row edited during the upload stays pending
///   (see `SyncTable.pending`).
/// * **Pull:** each collection is watched for documents newer than a per-user
///   cursor (server time), merged locally with last-writer-wins on
///   `updated_at`, and the touched days' XP is re-derived.
/// * **Settings:** synced key-value settings travel in the profile document
///   and merge field by field.
///
/// Sync runs only with a cloud session and a connection; otherwise all writes
/// stay in the local outbox and upload later.
class SyncService {
  SyncService({
    required List<SyncableRepository> repositories,
    required SyncRemote? remote,
    required ValueListenable<String?> cloudUid,
    required ValueListenable<bool> online,
    required KvService kv,
    required AppDatabase database,
    required String env,
    Future<void> Function(String uid)? onBeforeConnect,
    Future<void> Function(SyncChanges changes)? onRemoteChanges,
    Duration writeTimeout = const Duration(seconds: 30),
  }) : _repositories = repositories,
       _remote = remote,
       _cloudUid = cloudUid,
       _online = online,
       _kv = kv,
       _db = database,
       _env = env,
       _onBeforeConnect = onBeforeConnect,
       _onRemoteChanges = onRemoteChanges,
       _writeTimeout = writeTimeout;

  static const int _batchSize = 400;

  final List<SyncableRepository> _repositories;
  final SyncRemote? _remote;
  final ValueListenable<String?> _cloudUid;
  final ValueListenable<bool> _online;
  final KvService _kv;

  /// Holds pull cursors (`app_meta`), so wiping local data resets them.
  final AppDatabase _db;
  final String _env;
  final Future<void> Function(String uid)? _onBeforeConnect;
  final Future<void> Function(SyncChanges changes)? _onRemoteChanges;
  final Duration _writeTimeout;

  final Signal<SyncState> state = Signal<SyncState>(SyncState.off);
  final Signal<DateTime?> lastSyncedAt = Signal<DateTime?>(null);
  final Signal<String?> lastError = Signal<String?>(null);

  String? _uid;
  bool _suspended = false;
  bool _started = false;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  Future<void> _queue = Future.value();
  Future<void> _connecting = Future.value();
  bool _pushing = false;
  bool _pushAgain = false;

  bool get _canSync =>
      !_suspended &&
      _remote != null &&
      _cloudUid.value != null &&
      _online.value;

  /// Every collection any repository syncs (used for account deletion).
  Iterable<String> get _allCollections => {
    for (final repo in _repositories) ...repo.pullCollections,
    'xp_ledger',
  };

  void start() {
    if (_started) return;
    _started = true;
    _cloudUid.addListener(_reconnect);
    _online.addListener(_reconnect);
    _reconnect();
  }

  Future<void> stop() async {
    _cloudUid.removeListener(_reconnect);
    _online.removeListener(_reconnect);
    _started = false;
    await _disconnect();
  }

  /// Pauses sync (e.g. while local data is wiped on sign-out).
  Future<void> suspend() async {
    _suspended = true;
    await _connecting;
    await _disconnect();
    await _queue;
  }

  void resume() {
    _suspended = false;
    _reconnect();
  }

  void _reconnect() {
    final target = _canSync ? _cloudUid.value : null;
    if (target == _uid) {
      if (target != null) unawaited(pushAll());
      return;
    }
    _connecting = _connecting.then((_) => _switchTo(target));
  }

  Future<void> _switchTo(String? uid) async {
    await _disconnect();
    _uid = uid;
    if (uid == null) {
      state.value = _remote == null ? SyncState.off : SyncState.offline;
      return;
    }
    await _onBeforeConnect?.call(uid);
    if (_uid != uid) return;
    for (final repo in _repositories) {
      for (final collection in repo.pullCollections) {
        final cursor = await _readCursor(uid, collection);
        _subscriptions.add(
          _remote!
              .watch(uid, collection, afterMillis: cursor)
              .listen(
                (docs) =>
                    _enqueue(() => _applyDocs(uid, repo, collection, docs)),
                onError: _recordError,
              ),
        );
      }
    }
    _subscriptions.add(
      _remote!
          .watchProfile(uid)
          .listen(
            (doc) => _enqueue(() => _applyProfile(uid, doc)),
            onError: _recordError,
          ),
    );
    await pushAll();
  }

  Future<void> _disconnect() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
    _uid = null;
  }

  String _cursorKey(String uid, String collection) =>
      'sync.cursor.$uid.$collection';

  Future<int> _readCursor(String uid, String collection) async =>
      int.tryParse(await _db.readMeta(_cursorKey(uid, collection)) ?? '') ?? 0;

  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) => task()).catchError(_recordError);
  }

  void _recordError(Object error, [StackTrace? stack]) {
    debugPrint('SyncService: $error');
    lastError.value = '$error';
    state.value = SyncState.error;
  }

  /// Uploads every pending row and changed setting. Safe to call often:
  /// concurrent calls are coalesced into one follow-up run.
  Future<void> pushAll() async {
    if (!_canSync || _uid == null) return;
    if (_pushing) {
      _pushAgain = true;
      return;
    }
    _pushing = true;
    state.value = SyncState.syncing;
    try {
      do {
        _pushAgain = false;
        final uid = _uid;
        if (uid == null) break;
        await _pushOnce(uid);
      } while (_pushAgain && _canSync);
      lastError.value = null;
      lastSyncedAt.value = DateTime.now();
      state.value = SyncState.idle;
    } catch (e, st) {
      _recordError(e, st);
    } finally {
      _pushing = false;
    }
  }

  Future<void> _pushOnce(String uid) async {
    Object? firstError;
    StackTrace? firstStack;
    for (final repo in _repositories) {
      final byCollection = <String, List<SyncPush>>{};
      for (final push in await repo.collectPending()) {
        byCollection.putIfAbsent(push.collection, () => []).add(push);
      }
      for (final entry in byCollection.entries) {
        for (var i = 0; i < entry.value.length; i += _batchSize) {
          final chunk = entry.value.sublist(
            i,
            math.min(i + _batchSize, entry.value.length),
          );
          try {
            await _remote!
                .write(uid, entry.key, chunk, env: _env)
                .timeout(_writeTimeout);
            for (final push in chunk) {
              await push.markSynced();
            }
          } catch (e, st) {
            // This chunk stays pending; the others still upload.
            if (firstError == null) {
              firstError = e;
              firstStack = st;
            }
          }
        }
      }
    }

    if (await _kv.takeSettingsDirty()) {
      try {
        final settings = await _kv.syncedSettings();
        await _remote!
            .mergeProfile(uid, {
              'settings': {
                for (final entry in settings.entries)
                  entry.key: {'v': entry.value.value, 't': entry.value.stamp},
              },
              'env': _env,
            })
            .timeout(_writeTimeout);
      } catch (e, st) {
        await _kv.markSettingsDirty();
        if (firstError == null) {
          firstError = e;
          firstStack = st;
        }
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStack!);
    }
  }

  Future<void> _applyDocs(
    String uid,
    SyncableRepository repo,
    String collection,
    List<RemoteDoc> docs,
  ) async {
    if (uid != _uid || docs.isEmpty) return;
    final dates = <LocalDate>{};
    var applied = false;
    var cursor = await _readCursor(uid, collection);
    for (final doc in docs) {
      final touched = await repo.applyRemote(collection, doc.data);
      if (touched != null) {
        applied = true;
        dates.addAll(touched);
      }
      cursor = math.max(cursor, doc.serverMillis);
    }
    await _db.writeMeta(_cursorKey(uid, collection), '$cursor');
    if (applied) {
      await _onRemoteChanges?.call(
        SyncChanges(xpDates: dates, collections: {collection}),
      );
    }
  }

  Future<void> _applyProfile(String uid, Map<String, dynamic>? doc) async {
    if (uid != _uid || doc == null) return;
    final settings = doc['settings'];
    if (settings is! Map) return;
    var changed = false;
    for (final key in StorageKeys.syncedSettings) {
      final remote = settings[key];
      if (remote is! Map || remote['v'] == null || remote['t'] is! String) {
        continue;
      }
      final remoteStamp = remote['t'] as String;
      final localStamp = await _kv.settingStamp(key);
      if (localStamp == null || compareStamps(remoteStamp, localStamp) > 0) {
        await _kv.applyRemoteSetting(key, '${remote['v']}', remoteStamp);
        changed = true;
      }
    }
    if (changed) {
      await _onRemoteChanges?.call(const SyncChanges(settings: true));
    }
  }

  /// Deletes all of [uid]'s cloud data (account deletion).
  Future<void> deleteRemoteData(String uid) async {
    final remote = _remote;
    if (remote == null) return;
    await remote.deleteUserData(uid, _allCollections);
  }

  /// Waits until connection switches and queued downloads have finished.
  Future<void> settle() async {
    await _connecting;
    await _queue;
  }
}
