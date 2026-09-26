import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../data/rewards_repository.dart';
import '../data/unlock.dart';
import 'coalesced_task.dart';
import 'rewards_controller.dart';

/// The weekly boss, damaged by the week's real-life actions.
///
/// The boss is derived from the XP ledger with [deriveBoss] (never stored),
/// so it needs no sync of its own. Defeating it stores one boss unlock per
/// week (deterministic uid), which pays [MotePolicy.bossDefeat] motes once.
/// Fighting the boss never grants XP.
class BossController {
  BossController({
    required XpEngine xp,
    required RewardsRepository repository,
    required RewardsController rewards,
    required Clock clock,
    required KvService kv,
    required String Function() ownerUid,
    SyncService? sync,
    ValueListenable<int>? dataEpoch,
    BossPolicy policy = BossPolicy.v1,
    MotePolicy motePolicy = MotePolicy.v1,
  }) : _xp = xp,
       _repo = repository,
       _rewards = rewards,
       _clock = clock,
       _kv = kv,
       _ownerUid = ownerUid,
       _sync = sync,
       _dataEpoch = dataEpoch,
       _policy = policy,
       _motePolicy = motePolicy {
    _xp.revision.addListener(refresh);
  }

  final XpEngine _xp;
  final RewardsRepository _repo;
  final RewardsController _rewards;
  final Clock _clock;
  final KvService _kv;
  final String Function() _ownerUid;
  final SyncService? _sync;
  final ValueListenable<int>? _dataEpoch;
  final BossPolicy _policy;
  final MotePolicy _motePolicy;

  /// This week's boss.
  late final Signal<BossState> state = Signal<BossState>(
    _derive(IsoWeek.of(_clock.today())),
  );

  /// Last week's boss, for the "you beat it / it escaped" recap.
  late final Signal<BossState> lastWeek = Signal<BossState>(
    _derive(IsoWeek.of(_clock.today()).previous),
  );

  /// This week's hits not yet shown on this device (see [markSeen]).
  final Signal<List<BossHit>> unseenHits = Signal<List<BossHit>>([]);

  late final CoalescedTask _claimer = CoalescedTask(_claimDefeats);
  bool _loaded = false;
  int? _loadedEpoch;
  String? _seenWeek;
  Set<String> _seenIds = {};

  BossPolicy get policy => _policy;

  bool get _stale {
    final epoch = _dataEpoch;
    return epoch != null && epoch.value != _loadedEpoch;
  }

  /// Reads which hits were seen, recomputes both weeks and records any
  /// defeat that has no unlock yet.
  Future<void> load() async {
    _loaded = true;
    _loadedEpoch = _dataEpoch?.value;
    _readSeen(await _kv.readString(StorageKeys.bossSeen));
    _recompute();
    await _claimer();
  }

  /// Recomputes both weeks from the ledger (also after a day change) and
  /// records a new defeat in the background.
  void refresh() {
    _recompute();
    runInBackground(_claimer(), 'BossController');
  }

  /// Marks every current hit as seen on this device.
  Future<void> markSeen() async {
    final current = state.value;
    _seenWeek = current.week.key;
    _seenIds = {for (final hit in current.hits) hit.id};
    await _kv.writeString(
      StorageKeys.bossSeen,
      jsonEncode({'week': _seenWeek, 'ids': _seenIds.toList()}),
    );
    unseenHits.value = const [];
  }

  void dispose() => _xp.revision.removeListener(refresh);

  BossState _derive(IsoWeek week) => deriveBoss(
    week,
    _xp.entriesBetween(week.monday, week.sunday),
    today: _clock.today(),
    policy: _policy,
  );

  void _recompute() {
    final week = IsoWeek.of(_clock.today());
    state.value = _derive(week);
    lastWeek.value = _derive(week.previous);
    final current = state.value;
    final seen = _seenWeek == current.week.key ? _seenIds : const <String>{};
    unseenHits.value = [
      for (final hit in current.hits)
        if (!seen.contains(hit.id)) hit,
    ];
  }

  /// Stores the unlock for a defeated boss of this or last week (e.g. one
  /// defeated offline before the week ended). Idempotent.
  Future<void> _claimDefeats() async {
    if (!_loaded || _stale) return;
    var added = false;
    for (final boss in [state.value, lastWeek.value]) {
      final defeatedOn = boss.defeatedOn;
      if (!boss.defeated || defeatedOn == null || _stale) continue;
      final stored = await _repo.addUnlock(
        Unlock.boss(
          ref: boss.week.key,
          bossId: boss.boss.id.name,
          motes: _motePolicy.bossDefeat,
          date: defeatedOn,
          ownerUid: _ownerUid(),
          nowIso: _clock.nowUtcIso(),
        ),
      );
      added = added || stored;
    }
    if (added) {
      await _rewards.load();
      final sync = _sync;
      if (sync != null) unawaited(sync.pushAll());
    }
  }

  void _readSeen(String? raw) {
    _seenWeek = null;
    _seenIds = {};
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final week = decoded['week'];
      final ids = decoded['ids'];
      if (week is String && ids is List) {
        _seenWeek = week;
        _seenIds = ids.whereType<String>().toSet();
      }
    } on FormatException {
      // Unreadable: treat every hit as unseen.
    }
  }
}
