import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_signals/just_signals.dart';

import '../../../app/router/routes.dart';
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/game/game_host.dart';
import '../../../core/leveling/xp_engine.dart';
import 'celebration_moment.dart';

export 'celebration_moment.dart';

/// Decides when a level gain is celebrated, and with which moment.
///
/// It watches [XpEngine.progress] and compares the player level with the
/// last level celebrated on this device for the signed-in account
/// ([StorageKeys.celebrateLevelSeen]):
///
/// * When that baseline is missing (first run, a new account on this
///   device, an app upgrade) it is set silently to the current level once
///   sync has settled, and increases arriving shortly afterwards
///   ([adoptWindow], e.g. late downloads) are absorbed too. Existing users
///   never get replayed cutscenes.
/// * A level increase waits [debounce] (several levels can arrive at once),
///   then becomes ONE moment: [RankUpMoment] when the rank changed,
///   otherwise [LevelUpMoment]. The new baseline is saved right away.
/// * Level drops (revoked XP) are ignored and keep the baseline, so
///   regaining the levels is not celebrated twice.
/// * Moments wait while a game that defers celebrations holds the engine
///   ([GameScene.defersCelebrations]) or while the welcome flow is showing
///   ([location]); moments that wait merge into one.
///
/// The UI shows [pending] and calls [dismiss] when the user closes it.
class CelebrationCoordinator {
  CelebrationCoordinator({
    required XpEngine xp,
    required KvService kv,
    required String Function() ownerUid,
    SyncService? sync,
    GameHost? host,
    Listenable? accountChanges,
    this.debounce = const Duration(milliseconds: 750),
    this.adoptWindow = const Duration(seconds: 5),
    this.syncTimeout = const Duration(seconds: 20),
  }) : _xp = xp,
       _kv = kv,
       _ownerUid = ownerUid,
       _sync = sync,
       _host = host,
       _accountChanges = accountChanges;

  final XpEngine _xp;
  final KvService _kv;
  final String Function() _ownerUid;
  final SyncService? _sync;
  final GameHost? _host;
  final Listenable? _accountChanges;

  /// How long a level increase settles before it is celebrated.
  final Duration debounce;

  /// After a missing baseline was set silently, level increases within this
  /// window are absorbed too (sync downloads that arrive late).
  final Duration adoptWindow;

  /// Longest wait for sync before a missing baseline is set anyway.
  final Duration syncTimeout;

  /// The moment to show now, or null.
  final Signal<CelebrationMoment?> pending = Signal<CelebrationMoment?>(null);

  /// The route path the app shows (fed by the UI); moments wait on
  /// [Routes.welcome].
  final Signal<String?> location = Signal<String?>(null);

  /// Whether moments are waiting for a game or the welcome flow to end.
  final Signal<bool> held = Signal<bool>(false);

  String? _owner;
  int? _baseline;
  bool _absorbing = false;
  bool _started = false;
  bool _disposed = false;
  Timer? _debounceTimer;
  Timer? _absorbTimer;
  CelebrationMoment? _waiting;
  Future<void> _loading = Future.value();

  /// The level last celebrated for the current account (null while it is
  /// being loaded or set).
  int? get baseline => _baseline;

  /// Completes once the current account's baseline is known.
  Future<void> get ready => _loading;

  /// Starts watching. Safe to call more than once.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    _xp.progress.addListener(_onProgress);
    _accountChanges?.addListener(_onAccount);
    _host?.activeScene.addListener(_updateHold);
    location.addListener(_updateHold);
    _updateHold();
    _loading = _loadBaseline();
  }

  /// The user closed the moment in [pending]; shows the next one, if any.
  void dismiss() {
    pending.value = null;
    _flush();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _debounceTimer?.cancel();
    _absorbTimer?.cancel();
    _xp.progress.removeListener(_onProgress);
    _accountChanges?.removeListener(_onAccount);
    _host?.activeScene.removeListener(_updateHold);
    location.removeListener(_updateHold);
  }

  int get _level => _xp.progress.value.level;

  void _onAccount() {
    if (_disposed || _ownerUid() == _owner) return;
    _loading = _loadBaseline();
  }

  void _onProgress() {
    if (_disposed) return;
    if (_ownerUid() != _owner) {
      _loading = _loadBaseline();
      return;
    }
    final baseline = _baseline;
    // Still loading or adopting: the adopted baseline covers this change.
    if (baseline == null) return;
    final level = _level;
    if (_absorbing) {
      if (level > baseline) {
        _baseline = level;
        unawaited(_save(_owner!, level));
      }
      return;
    }
    if (level > baseline) {
      _debounceTimer?.cancel();
      _debounceTimer = Timer(debounce, _emit);
    }
  }

  Future<void> _loadBaseline() async {
    final owner = _ownerUid();
    _owner = owner;
    _baseline = null;
    _debounceTimer?.cancel();
    _absorbTimer?.cancel();
    _absorbing = false;
    // Moments that waited belong to the previous account.
    _waiting = null;

    final stored = await _kv.readInt(StorageKeys.celebrateLevelSeen(owner));
    if (_disposed || _owner != owner) return;
    if (stored != null) {
      _baseline = stored;
      _onProgress();
      return;
    }

    await _settleSync();
    if (_disposed || _owner != owner) return;
    final level = _level;
    _baseline = level;
    await _save(owner, level);
    if (_disposed || _owner != owner) return;
    if (adoptWindow > Duration.zero) {
      _absorbing = true;
      _absorbTimer = Timer(adoptWindow, () => _absorbing = false);
    }
    // Anything that arrived while saving is part of the adopted state.
    if (_level > level) {
      _baseline = _level;
      await _save(owner, _level);
    }
  }

  /// Waits until queued downloads are applied and no upload round runs.
  Future<void> _settleSync() async {
    final sync = _sync;
    if (sync == null) return;
    try {
      await sync.settle().timeout(syncTimeout);
      if (sync.state.value != SyncState.syncing) return;
      final idle = Completer<void>();
      void onState() {
        if (sync.state.value != SyncState.syncing && !idle.isCompleted) {
          idle.complete();
        }
      }

      sync.state.addListener(onState);
      try {
        await idle.future.timeout(syncTimeout);
      } finally {
        sync.state.removeListener(onState);
      }
      await sync.settle().timeout(syncTimeout);
    } on TimeoutException {
      // Adopt what is there; a very slow first download may still show up
      // as a level-up later, which is the lesser evil.
    }
  }

  Future<void> _save(String owner, int level) =>
      _kv.writeInt(StorageKeys.celebrateLevelSeen(owner), level);

  void _emit() {
    _debounceTimer = null;
    final owner = _owner;
    final baseline = _baseline;
    if (_disposed || owner == null || baseline == null) return;
    final level = _level;
    if (level <= baseline) return;
    _baseline = level;
    unawaited(_save(owner, level));
    // Re-arm the old pulse for anything else that listens to it.
    _xp.acknowledgeLevelUp();

    final waiting = _waiting;
    _waiting = waiting == null
        ? CelebrationMoment.between(baseline, level)
        : waiting.extendedTo(level);
    _flush();
  }

  void _updateHold() {
    final scene = _host?.activeScene.value;
    held.value =
        (scene?.defersCelebrations ?? false) ||
        location.value == Routes.welcome;
    _flush();
  }

  void _flush() {
    final waiting = _waiting;
    if (_disposed || waiting == null) return;
    if (pending.value != null || held.value) return;
    _waiting = null;
    pending.value = waiting;
  }
}
