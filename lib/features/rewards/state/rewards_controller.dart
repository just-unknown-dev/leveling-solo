import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../data/game_session.dart';
import '../data/purchase.dart';
import '../data/rewards_repository.dart';
import 'coalesced_task.dart';

/// Why a finished play paid nothing.
enum UnrewardedReason {
  /// The plays unlocked so far are used; finishing another daily quest
  /// unlocks one more (up to the daily maximum).
  noPlaysLeft,

  /// Every rewarded play of the day is used.
  allUsed,
}

/// Outcome of [RewardsController.recordPlay].
class PlayResult {
  const PlayResult({
    required this.rewarded,
    this.motes = 0,
    this.slot,
    this.reason,
  });

  /// Whether the play used a rewarded slot (and was stored).
  final bool rewarded;

  /// Motes it paid (0 when not rewarded).
  final int motes;

  /// Play slot of the day it used (1-based), when rewarded.
  final int? slot;

  /// Why it paid nothing, when not rewarded.
  final UnrewardedReason? reason;
}

/// Outcome of [RewardsController.purchase].
enum PurchaseResult {
  ok,

  /// Not in the shop catalog.
  unknownItem,
  alreadyOwned,

  /// The player's rank is below the item's minimum rank.
  rankLocked,
  notEnough,
}

/// Motes, rewarded mini-game plays, the shop and Pip's cosmetics.
///
/// The balance is never stored: it is derived with [deriveMotes] from the
/// synced play, unlock and purchase records, so every device agrees. A
/// purchase the motes cannot cover (two devices spending the same motes
/// offline) stays recorded but [unfunded]; it becomes owned by itself once
/// enough motes are earned. Nothing here touches XP.
///
/// Equipped accessories and hidden decorations are synced settings.
class RewardsController {
  RewardsController({
    required RewardsRepository repository,
    required XpEngine xp,
    required Clock clock,
    required KvService kv,
    required ValueListenable<int> dailyQuestsDone,
    required String Function() ownerUid,
    SyncService? sync,
    MotePolicy policy = MotePolicy.v1,
    ShopCatalog catalog = ShopCatalog.v1,
    AchievementCatalog achievementCatalog = AchievementCatalog.v1,
  }) : _repo = repository,
       _xp = xp,
       _clock = clock,
       _kv = kv,
       _dailyQuestsDone = dailyQuestsDone,
       _ownerUid = ownerUid,
       _sync = sync,
       _policy = policy,
       _catalog = catalog,
       _achievements = achievementCatalog {
    _repo.revision.addListener(_onRecordsChanged);
    _dailyQuestsDone.addListener(_onDailyQuestsChanged);
  }

  final RewardsRepository _repo;
  final XpEngine _xp;
  final Clock _clock;
  final KvService _kv;
  final ValueListenable<int> _dailyQuestsDone;
  final String Function() _ownerUid;
  final SyncService? _sync;
  final MotePolicy _policy;
  final ShopCatalog _catalog;
  final AchievementCatalog _achievements;

  final Signal<MoteBalance> balance = Signal<MoteBalance>(MoteBalance.empty);

  /// Rewarded plays recorded today (any device), by slot.
  final Signal<List<GameSession>> sessionsToday = Signal<List<GameSession>>([]);
  final Signal<int> playsUsedToday = Signal<int>(0);

  /// Rewarded plays unlocked today by daily quests (0..3).
  late final Signal<int> playsAllowedToday = Signal<int>(_allowedPlays());

  /// Purchases the motes do not cover yet (not owned, not charged).
  final Signal<List<MotePurchase>> unfunded = Signal<List<MotePurchase>>([]);

  /// Owned accessory worn in each slot.
  final Signal<Map<AccessorySlot, ShopItemId>> equipped =
      Signal<Map<AccessorySlot, ShopItemId>>({});

  /// Decorations the user chose to hide from the grove.
  final Signal<Set<ShopItemId>> hiddenDecorations = Signal<Set<ShopItemId>>({});

  late final CoalescedTask _loader = CoalescedTask(_load);
  final SerialQueue _actions = SerialQueue();

  MotePolicy get policy => _policy;
  ShopCatalog get catalog => _catalog;

  /// Spendable motes.
  int get motes => balance.value.balance;

  /// Items bought and paid for.
  Set<ShopItemId> get owned => {
    for (final name in balance.value.owned) ?ShopItemId.tryParse(name),
  };

  bool owns(ShopItemId id) => balance.value.owned.contains(id.name);

  /// Whether [id] was bought but is still waiting for enough motes.
  bool isUnfunded(ShopItemId id) =>
      unfunded.value.any((p) => p.itemId == id.name);

  ShopItem? item(ShopItemId id) => _catalog.byId(id.name);

  /// The player's rank (gates some shop items).
  PlayerRank get rank => PlayerRank.forLevel(_xp.progress.value.level);

  /// Unlocked rewarded plays not used yet today.
  int get playsLeftToday {
    final used = {for (final s in sessionsToday.value) s.slot};
    var left = 0;
    for (var slot = 1; slot <= playsAllowedToday.value; slot++) {
      if (!used.contains(slot)) left++;
    }
    return left;
  }

  /// Owned decorations that are not hidden, in catalog order.
  List<ShopItemId> get visibleDecorations => [
    for (final item in _catalog.items)
      if (item.kind == ShopItemKind.decoration &&
          owns(item.id) &&
          !hiddenDecorations.value.contains(item.id))
        item.id,
  ];

  /// Synced setting holding the accessory worn in [slot].
  static String equipKey(AccessorySlot slot) => switch (slot) {
    AccessorySlot.neck => StorageKeys.pipEquipNeck,
    AccessorySlot.back => StorageKeys.pipEquipBack,
    AccessorySlot.held => StorageKeys.pipEquipHeld,
  };

  /// Re-derives everything from the records and settings. Concurrent calls
  /// coalesce; the returned future completes after a fresh read.
  Future<void> load() => _loader();

  Future<void> _load() async {
    final today = _clock.today();
    final sessions = await _repo.allSessions();
    final unlocks = await _repo.unlocks();
    final purchases = await _repo.purchases();
    final derived = deriveMotes(
      earnings: [
        for (final s in sessions)
          PlayEarning(uid: s.uid, date: s.date, slot: s.slot, motes: s.motes),
        for (final u in unlocks)
          if (u.isAchievement)
            AchievementEarning(uid: u.uid, achievementId: u.ref)
          else if (u.isBoss && IsoWeek.tryParse(u.ref) != null)
            BossEarning(uid: u.uid, week: IsoWeek.tryParse(u.ref)!),
      ],
      purchases: [
        for (final p in purchases)
          MotePurchase(uid: p.uid, itemId: p.itemId, createdAt: p.createdAt),
      ],
      policy: _policy,
      catalog: _catalog,
      achievements: _achievements,
    );
    final todays = [
      for (final s in sessions)
        if (s.date == today) s,
    ];
    final equippedNow = await _readEquipped(derived.owned);
    final hidden = await _readHidden();

    balance.value = derived;
    unfunded.value = derived.unfunded;
    sessionsToday.value = todays;
    playsUsedToday.value = {for (final s in todays) s.slot}.length;
    playsAllowedToday.value = _allowedPlays();
    equipped.value = equippedNow;
    hiddenDecorations.value = hidden;
  }

  /// Records a finished mini-game play ([game] is one of
  /// [GameSession.games]). It pays motes only while today has an unlocked,
  /// unused rewarded play; otherwise nothing is stored.
  Future<PlayResult> recordPlay({
    required String game,
    required int score,
    required int durationSeconds,
  }) => _actions.run(() async {
    if (!GameSession.games.contains(game)) {
      throw ArgumentError.value(game, 'game', 'Unknown game');
    }
    final today = _clock.today();
    final allowed = _allowedPlays();
    playsAllowedToday.value = allowed;
    final used = [for (final s in await _repo.sessionsOn(today)) s.slot];
    final motes = switch (game) {
      GameSession.hop => _policy.hopMotes(score),
      GameSession.firefly => _policy.fireflyMotes(score),
      GameSession.glide => _policy.glideMotes(score),
      GameSession.lantern => _policy.lanternMotes(score),
      _ => _policy.breatheMotes,
    }.clamp(0, RewardsRepository.maxSessionMotes);
    while (true) {
      final slot = nextFreeSlot(used, allowed);
      if (slot == null) {
        return PlayResult(
          rewarded: false,
          reason: allowed >= _policy.maxRewardedPlaysPerDay
              ? UnrewardedReason.allUsed
              : UnrewardedReason.noPlaysLeft,
        );
      }
      final now = _clock.nowUtcIso();
      final stored = await _repo.recordSession(
        GameSession(
          uid: MoteIds.play(today, slot),
          ownerUid: _ownerUid(),
          createdAt: now,
          updatedAt: now,
          game: game,
          date: today,
          slot: slot,
          score: score.clamp(0, RewardsRepository.maxScore),
          motes: motes,
          durationSeconds: durationSeconds.clamp(
            0,
            RewardsRepository.maxDurationSeconds,
          ),
        ),
      );
      if (!stored) {
        // Taken meanwhile (e.g. by a play synced from another device).
        used.add(slot);
        continue;
      }
      await load();
      _push();
      return PlayResult(rewarded: true, motes: motes, slot: slot);
    }
  });

  /// Buys [id] with motes. A newly bought accessory is worn right away when
  /// its slot is empty.
  Future<PurchaseResult> purchase(ShopItemId id) => _actions.run(() async {
    final item = _catalog.byId(id.name);
    if (item == null) return PurchaseResult.unknownItem;
    await load();
    if (owns(id)) return PurchaseResult.alreadyOwned;
    if (!item.availableAt(rank)) return PurchaseResult.rankLocked;
    if (motes < item.price) return PurchaseResult.notEnough;

    final now = _clock.nowUtcIso();
    final added = await _repo.addPurchase(
      Purchase(
        uid: MoteIds.purchase(id.name),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        itemId: id.name,
        price: item.price,
        date: _clock.today(),
      ),
    );
    await load();
    if (added) _push();
    if (!owns(id)) return PurchaseResult.notEnough;

    final slot = item.slot;
    if (item.kind == ShopItemKind.accessory &&
        slot != null &&
        !equipped.value.containsKey(slot)) {
      await _writeEquipped(slot, id);
    }
    return PurchaseResult.ok;
  });

  /// Wears owned accessory [id] in its slot. Returns false when [id] is not
  /// an owned accessory.
  Future<bool> equip(ShopItemId id) async {
    final item = _catalog.byId(id.name);
    final slot = item?.slot;
    if (item == null ||
        item.kind != ShopItemKind.accessory ||
        slot == null ||
        !owns(id)) {
      return false;
    }
    await _writeEquipped(slot, id);
    return true;
  }

  Future<void> unequip(AccessorySlot slot) async {
    // An empty value (rather than a delete) so the change syncs.
    await _kv.writeString(equipKey(slot), '');
    equipped.value = {...equipped.value}..remove(slot);
    _push();
  }

  Future<void> setDecorationHidden(ShopItemId id, bool hidden) async {
    final next = {...hiddenDecorations.value};
    final changed = hidden ? next.add(id) : next.remove(id);
    if (!changed) return;
    final names = [for (final item in next) item.name]..sort();
    await _kv.writeString(StorageKeys.groveHidden, names.join(','));
    hiddenDecorations.value = next;
    _push();
  }

  void dispose() {
    _repo.revision.removeListener(_onRecordsChanged);
    _dailyQuestsDone.removeListener(_onDailyQuestsChanged);
  }

  Future<void> _writeEquipped(AccessorySlot slot, ShopItemId id) async {
    await _kv.writeString(equipKey(slot), id.name);
    equipped.value = {...equipped.value, slot: id};
    _push();
  }

  /// Worn accessories from settings, dropping ones not owned (yet) or not
  /// made for that slot.
  Future<Map<AccessorySlot, ShopItemId>> _readEquipped(
    Set<String> ownedNames,
  ) async {
    final result = <AccessorySlot, ShopItemId>{};
    for (final slot in AccessorySlot.values) {
      final id = ShopItemId.tryParse(await _kv.readString(equipKey(slot)));
      if (id == null || !ownedNames.contains(id.name)) continue;
      if (_catalog.byId(id.name)?.slot != slot) continue;
      result[slot] = id;
    }
    return result;
  }

  Future<Set<ShopItemId>> _readHidden() async {
    final raw = await _kv.readString(StorageKeys.groveHidden) ?? '';
    return {
      for (final name in raw.split(','))
        if (ShopItemId.tryParse(name.trim()) case final id?)
          if (_catalog.byId(id.name)?.kind == ShopItemKind.decoration) id,
    };
  }

  int _allowedPlays() =>
      rewardedPlaysAllowed(_dailyQuestsDone.value, policy: _policy);

  void _onRecordsChanged() => runInBackground(load(), 'RewardsController');

  void _onDailyQuestsChanged() => playsAllowedToday.value = _allowedPlays();

  void _push() {
    final sync = _sync;
    if (sync != null) unawaited(sync.pushAll());
  }
}
