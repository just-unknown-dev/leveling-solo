import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../habits/state/habits_controller.dart';
import '../data/rewards_repository.dart';
import '../data/unlock.dart';
import 'coalesced_task.dart';
import 'rewards_controller.dart';

/// Achievements and the profile titles they grant.
///
/// Achievements are judged on [AchievementFacts] derived from records (the
/// XP ledger, habit streaks, reward records), re-evaluated shortly after the
/// ledger or the reward records change. Earning one stores an unlock record
/// (deterministic uid, so it pays its motes once across devices). Unlocks
/// are add-only: they stay even if the facts later drop.
class AchievementsController {
  AchievementsController({
    required RewardsRepository repository,
    required XpEngine xp,
    required RewardsController rewards,
    required HabitsController habits,
    required Clock clock,
    required KvService kv,
    required String Function() ownerUid,
    SyncService? sync,
    ValueListenable<int>? dataEpoch,
    MotePolicy policy = MotePolicy.v1,
    AchievementCatalog catalog = AchievementCatalog.v1,
    Duration debounce = const Duration(milliseconds: 300),
  }) : _repo = repository,
       _xp = xp,
       _rewards = rewards,
       _habits = habits,
       _clock = clock,
       _kv = kv,
       _ownerUid = ownerUid,
       _sync = sync,
       _dataEpoch = dataEpoch,
       _policy = policy,
       _catalog = catalog,
       _debounce = debounce {
    _xp.revision.addListener(_schedule);
    _repo.revision.addListener(_schedule);
  }

  final RewardsRepository _repo;
  final XpEngine _xp;
  final RewardsController _rewards;
  final HabitsController _habits;
  final Clock _clock;
  final KvService _kv;
  final String Function() _ownerUid;
  final SyncService? _sync;
  final ValueListenable<int>? _dataEpoch;
  final MotePolicy _policy;
  final AchievementCatalog _catalog;
  final Duration _debounce;

  /// Achievement unlock records, oldest first.
  final Signal<List<Unlock>> unlocked = Signal<List<Unlock>>([]);
  final Signal<Set<AchievementId>> earnedIds = Signal<Set<AchievementId>>({});

  /// Earned achievements that grant a title, in catalog order.
  final Signal<List<AchievementId>> titles = Signal<List<AchievementId>>([]);

  /// The title shown under the user's name (only an earned one).
  final Signal<AchievementId?> selectedTitle = Signal<AchievementId?>(null);

  /// Unlocked by the latest evaluations on this device, for a toast; cleared
  /// by [acknowledge]. Progress that existed before this session (the first
  /// evaluation after loading) unlocks silently.
  final Signal<List<AchievementId>> justUnlocked = Signal<List<AchievementId>>(
    [],
  );

  /// The facts of the latest evaluation (for progress bars).
  final Signal<AchievementFacts> facts = Signal<AchievementFacts>(
    const AchievementFacts(),
  );

  late final CoalescedTask _evaluator = CoalescedTask(_evaluate);
  Timer? _timer;
  bool _loaded = false;
  bool _primed = false;
  int? _loadedEpoch;

  AchievementCatalog get catalog => _catalog;

  /// Progress of [def] toward its target with the latest facts.
  int progressOf(AchievementDef def) => def.progress(facts.value);

  bool isEarned(AchievementId id) => earnedIds.value.contains(id);

  /// Whether local data was wiped since the last [load] (writes must wait
  /// for the reload).
  bool get _stale {
    final epoch = _dataEpoch;
    return epoch != null && epoch.value != _loadedEpoch;
  }

  /// Reads the unlocks and selected title. The first load (and the first
  /// after local data was wiped) also evaluates silently, recording what was
  /// already earned without announcing it. Load after the habits and rewards
  /// controllers, whose data the facts use.
  Future<void> load() async {
    final epoch = _dataEpoch?.value;
    if (!_loaded || epoch != _loadedEpoch) {
      _primed = false;
      justUnlocked.value = const [];
    }
    _loadedEpoch = epoch;
    _loaded = true;
    await _refresh();
    if (!_primed) await evaluate();
  }

  /// Judges the achievements now (normally scheduled automatically).
  Future<void> evaluate() => _evaluator();

  void acknowledge() => justUnlocked.value = const [];

  /// Shows [id]'s title under the user's name (null: no title). Returns
  /// false when [id] is not an earned title.
  Future<bool> setTitle(AchievementId? id) async {
    if (id != null && !titles.value.contains(id)) return false;
    await _kv.writeString(StorageKeys.profileTitle, id?.name ?? '');
    selectedTitle.value = id;
    _push();
    return true;
  }

  void dispose() {
    _timer?.cancel();
    _xp.revision.removeListener(_schedule);
    _repo.revision.removeListener(_schedule);
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(
      _debounce,
      () => runInBackground(evaluate(), 'AchievementsController'),
    );
  }

  Future<void> _evaluate() async {
    if (!_loaded || _stale) return;
    final announce = _primed;
    final unlocks = await _repo.unlocks();
    final sessions = await _repo.allSessions();
    await _rewards.load();
    final current = AchievementFacts.fromLedger(
      _xp.allEntries,
      level: _xp.progress.value.level,
      bestHabitStreak: _bestHabitStreak(),
      bossesDefeated: unlocks.where((u) => u.isBoss).length,
      rewardedPlays: sessions.length,
      purchases: _rewards.balance.value.owned.length,
    );
    facts.value = current;

    final have = {
      for (final u in unlocks)
        if (u.isAchievement) u.ref,
    };
    final added = <AchievementId>[];
    for (final id in _catalog.earned(current)) {
      if (have.contains(id.name)) continue;
      final def = _catalog.byId(id.name);
      if (def == null || _stale) continue;
      final stored = await _repo.addUnlock(
        Unlock.achievement(
          ref: id.name,
          motes: _policy.achievementReward(def.tier),
          date: _clock.today(),
          ownerUid: _ownerUid(),
          nowIso: _clock.nowUtcIso(),
        ),
      );
      if (stored) added.add(id);
    }
    _primed = true;

    if (added.isNotEmpty) {
      await _rewards.load();
      _push();
      if (announce) {
        justUnlocked.value = [
          ...justUnlocked.value,
          for (final id in added)
            if (!justUnlocked.value.contains(id)) id,
        ];
      }
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    final rows = [
      for (final u in await _repo.unlocks())
        if (u.isAchievement) u,
    ];
    final earned = {for (final u in rows) ?AchievementId.tryParse(u.ref)};
    final earnedTitles = [
      for (final def in _catalog.defs)
        if (def.grantsTitle && earned.contains(def.id)) def.id,
    ];
    final stored = AchievementId.tryParse(
      await _kv.readString(StorageKeys.profileTitle),
    );
    unlocked.value = rows;
    earnedIds.value = earned;
    titles.value = earnedTitles;
    selectedTitle.value = earnedTitles.contains(stored) ? stored : null;
  }

  int _bestHabitStreak() => _habits.stats.value.values.fold(
    0,
    (best, stats) => math.max(best, stats.longestStreak),
  );

  void _push() {
    final sync = _sync;
    if (sync != null) unawaited(sync.pushAll());
  }
}
