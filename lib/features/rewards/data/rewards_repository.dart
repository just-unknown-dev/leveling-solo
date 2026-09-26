import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/app_database.dart';
import '../../../core/data/database/sync_record.dart';
import '../../../core/data/database/sync_table.dart';
import '../../../core/data/sync/sync_service.dart';
import 'game_session.dart';
import 'purchase.dart';
import 'unlock.dart';

/// Data access for the reward loop: mini-game plays, unlocks (achievements
/// and boss defeats) and shop purchases.
///
/// None of these earn XP (the repository is deliberately not an XP source);
/// they only move motes, which controllers derive from these records. Every
/// record has a deterministic uid, so repeating an action — on this device
/// or another — never pays twice.
///
/// Writes are validated against the cloud rules' bounds (see the `max*`
/// constants) and throw [ArgumentError] when out of range, because a record
/// the server rejects would stay stuck in the upload queue.
class RewardsRepository implements SyncableRepository {
  RewardsRepository(this._appDb);

  /// Cloud-rule bounds.
  static const int maxSlot = 3;
  static const int maxScore = 100000;
  static const int maxSessionMotes = 30;
  static const int maxDurationSeconds = 3600;
  static const int maxUnlockMotes = 100;
  static const int maxPrice = 2000;
  static const int maxRefLength = 64;

  final AppDatabase _appDb;
  final SyncTable<GameSession> _sessions = SyncTable(
    GameSessionTable(),
    collection: 'game_sessions',
    indexes: [
      ['date'],
    ],
  );
  final SyncTable<Unlock> _unlocks = SyncTable(
    UnlockTable(),
    collection: 'unlocks',
  );
  final SyncTable<Purchase> _purchases = SyncTable(
    PurchaseTable(),
    collection: 'purchases',
  );

  /// Bumped after every change to these tables — local writes and merged
  /// downloads — so controllers know when to reload.
  final Signal<int> revision = Signal<int>(0);

  Future<void> ensureSchema() async {
    await _sessions.create(_appDb.db);
    await _unlocks.create(_appDb.db);
    await _purchases.create(_appDb.db);
  }

  // --- Game sessions ---

  /// Plays on [date], by slot.
  Future<List<GameSession>> sessionsOn(LocalDate date) => _sessions.live(
    _appDb.db,
    where: 'date = ${sqlString(date.key)}',
    orderBy: 'slot',
  );

  /// Every play, oldest first (by date, then slot).
  Future<List<GameSession>> allSessions() async =>
      (await _sessions.live(_appDb.db))..sort(
        (a, b) => a.date == b.date
            ? a.slot.compareTo(b.slot)
            : a.date.compareTo(b.date),
      );

  /// Records a finished play. A slot that is already taken keeps its first
  /// play (first write wins locally; across devices the later `updated_at`
  /// wins, which is the same slot either way). Returns whether it was stored.
  Future<bool> recordSession(GameSession session) async {
    _checkSession(session);
    if (await _sessions.byUid(_appDb.db, session.uid) != null) return false;
    await _sessions.upsert(_appDb.db, session);
    _changed();
    return true;
  }

  // --- Unlocks ---

  /// Every unlock, oldest first.
  Future<List<Unlock>> unlocks() => _unlocks.live(_appDb.db, orderBy: 'date');

  /// Stores [unlock] unless it was already earned. Returns whether it was
  /// added.
  Future<bool> addUnlock(Unlock unlock) async {
    _checkUnlock(unlock);
    if (await _unlocks.byUid(_appDb.db, unlock.uid) != null) return false;
    await _unlocks.upsert(_appDb.db, unlock);
    _changed();
    return true;
  }

  // --- Purchases ---

  /// Every live purchase, oldest first.
  Future<List<Purchase>> purchases() =>
      _purchases.live(_appDb.db, orderBy: 'date');

  /// Stores [purchase] unless the item is already owned (a removed purchase
  /// can be bought again). Returns whether it was added.
  Future<bool> addPurchase(Purchase purchase) async {
    _checkPurchase(purchase);
    if (await _purchases.byUid(_appDb.db, purchase.uid) != null) return false;
    await _purchases.upsert(_appDb.db, purchase);
    _changed();
    return true;
  }

  /// Tombstones a purchase (e.g. one the mote balance no longer covers).
  Future<void> removePurchase(String uid, String nowIso) async {
    if (await _purchases.byUid(_appDb.db, uid) == null) return;
    await _purchases.softDelete(_appDb.db, uid, nowIso);
    _changed();
  }

  void _changed() => revision.value++;

  // --- Validation (mirrors firestore.rules) ---

  static void _checkSession(GameSession s) {
    _require(GameSession.games.contains(s.game), 'unknown game ${s.game}');
    _require(s.slot >= 1 && s.slot <= maxSlot, 'slot ${s.slot}');
    _require(s.uid == GameSession.uidFor(s.date, s.slot), 'uid ${s.uid}');
    _require(s.score >= 0 && s.score <= maxScore, 'score ${s.score}');
    _require(s.motes >= 0 && s.motes <= maxSessionMotes, 'motes ${s.motes}');
    _require(
      s.durationSeconds >= 0 && s.durationSeconds <= maxDurationSeconds,
      'duration ${s.durationSeconds}',
    );
  }

  static void _checkUnlock(Unlock u) {
    _require(u.isAchievement || u.isBoss, 'unknown kind ${u.kind}');
    _require(u.ref.length <= maxRefLength, 'ref too long');
    _require(u.uid == Unlock.uidFor(u.kind, u.ref), 'uid ${u.uid}');
    _require(u.motes >= 0 && u.motes <= maxUnlockMotes, 'motes ${u.motes}');
    _require(
      u.bossId == null || u.bossId!.length <= maxRefLength,
      'boss id too long',
    );
  }

  static void _checkPurchase(Purchase p) {
    _require(p.itemId.length <= maxRefLength, 'item id too long');
    _require(p.uid == Purchase.uidFor(p.itemId), 'uid ${p.uid}');
    _require(p.price >= 1 && p.price <= maxPrice, 'price ${p.price}');
  }

  static void _require(bool ok, String message) {
    if (!ok) throw ArgumentError('Invalid reward record: $message');
  }

  // --- Sync ---

  late final Map<String, SyncTable<SyncRecord>> _syncTables = {
    'game_sessions': _sessions,
    'unlocks': _unlocks,
    'purchases': _purchases,
  };

  @override
  List<String> get pullCollections => _syncTables.keys.toList();

  /// Merges a downloaded record. Rewards never affect XP, so an applied
  /// document reports no XP dates.
  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) async {
    final table = _syncTables[collection];
    if (table == null) return null;
    final applied = await table.applyRemote(_appDb.db, data);
    if (applied == null) return null;
    _changed();
    return const {};
  }

  @override
  Future<List<SyncPush>> collectPending() async => [
    ...await _sessions.pending(_appDb.db),
    ...await _unlocks.pending(_appDb.db),
    ...await _purchases.pending(_appDb.db),
  ];
}
