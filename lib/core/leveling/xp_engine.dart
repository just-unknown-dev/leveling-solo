import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../data/database/app_database.dart';
import '../data/database/sync_table.dart';
import '../data/sync/sync_service.dart';
import 'life_category.dart';
import 'xp_ledger_row.dart';

/// A repository whose records can earn XP.
abstract interface class XpSourceProvider {
  /// Live (not deleted) XP sources dated [date].
  Future<List<XpSource>> xpSourcesOn(LocalDate date);
}

/// XP and player level, backed by the XP ledger.
///
/// XP is never added or subtracted directly. After any change that can affect
/// XP, callers ask the engine to [reconcileDay]: it gathers that day's source
/// records, re-derives the day's ledger with [deriveLedger] and stores the
/// difference. Undoing an action therefore revokes its XP, and repeating it
/// cannot pay twice.
///
/// With [XpAuthority.server] (next build) the engine stops writing entries;
/// its own derivation is shown as pending until the server's entries arrive
/// via [acceptServerEntries].
class XpEngine implements SyncableRepository {
  XpEngine({
    required AppDatabase database,
    required Clock clock,
    required String Function() ownerUid,
    XpPolicy policy = XpPolicy.current,
  }) : _appDb = database,
       _clock = clock,
       _ownerUid = ownerUid,
       _policy = policy;

  final AppDatabase _appDb;
  final Clock _clock;
  final String Function() _ownerUid;
  final XpPolicy _policy;
  final SyncTable<XpLedgerRow> _ledger = SyncTable(
    XpLedgerTable(),
    collection: 'xp_ledger',
    indexes: [
      ['date'],
    ],
  );
  final List<XpSourceProvider> _providers = [];

  /// Stored (confirmed) entries by id.
  final Map<String, LedgerEntry> _confirmed = {};

  /// Server mode only: locally derived entries awaiting the server, by date.
  final Map<LocalDate, List<LedgerEntry>> _pending = {};

  final Signal<int> totalXp = Signal<int>(0);
  final Signal<LevelProgress> progress = Signal<LevelProgress>(
    LevelProgress.zero,
  );

  /// Per-category XP (category name -> xp), including pending XP.
  final Signal<Map<String, int>> categoryXp = Signal<Map<String, int>>({});

  /// XP shown but not yet confirmed by the server (always 0 in client mode).
  final Signal<int> pendingXp = Signal<int>(0);

  final Signal<XpAuthority> authority = Signal<XpAuthority>(XpAuthority.client);

  /// Pulses true when a reconcile raises the player level.
  final Signal<bool> leveledUp = Signal<bool>(false);

  /// Bumped every time the totals are recomputed (load, reconcile with
  /// changes, authority switch, server entries), so dependents that read
  /// [entriesBetween] / [allEntries] know when to refresh.
  final Signal<int> revision = Signal<int>(0);

  /// Every entry counted in the totals: confirmed plus pending (server mode).
  Iterable<LedgerEntry> get allEntries => [
    ..._confirmed.values,
    ..._unconfirmedPending,
  ];

  /// [allEntries] dated [from]..[to] (inclusive).
  Iterable<LedgerEntry> entriesBetween(LocalDate from, LocalDate to) =>
      allEntries.where((e) => !e.date.isBefore(from) && !e.date.isAfter(to));

  /// Pending entries the server has not confirmed yet.
  List<LedgerEntry> get _unconfirmedPending => [
    for (final entries in _pending.values)
      for (final entry in entries)
        if (!_confirmed.containsKey(entry.id)) entry,
  ];

  void registerProviders(Iterable<XpSourceProvider> providers) =>
      _providers.addAll(providers);

  Future<void> ensureSchema() => _ledger.create(_appDb.db);

  Future<void> load() async {
    _confirmed
      ..clear()
      ..addEntries(
        (await _ledger.live(_appDb.db)).map((r) => MapEntry(r.uid, r.entry)),
      );
    _recompute(announce: false);
  }

  void setAuthority(XpAuthority value) {
    authority.value = value;
    if (value == XpAuthority.client) _pending.clear();
    _recompute(announce: false);
  }

  int xpForCategory(LifeCategory category) =>
      categoryXp.value[category.name] ?? 0;

  void acknowledgeLevelUp() => leveledUp.value = false;

  Future<void> reconcileDays(Iterable<LocalDate> dates) async {
    for (final date in dates.toSet()) {
      await reconcileDay(date);
    }
  }

  /// Re-derives the ledger for [date] from the current source records.
  Future<void> reconcileDay(LocalDate date) async {
    final sources = <XpSource>[
      for (final provider in _providers) ...await provider.xpSourcesOn(date),
    ];
    final derived = deriveLedger(
      sources,
      policy: _policy,
      today: _clock.today(),
    ).where((e) => e.date == date).toList();

    if (authority.value == XpAuthority.server) {
      _pending[date] = [
        for (final entry in derived)
          if (!(_confirmed[entry.id]?.sameAward(entry) ?? false)) entry,
      ];
      _recompute(announce: true);
      return;
    }

    final diff = diffLedger(
      existing: _confirmed.values.where((e) => e.date == date),
      derived: derived,
    );
    if (diff.isEmpty) return;
    final now = _clock.nowUtcIso();
    for (final entry in diff.upserts) {
      await _ledger.upsert(
        _appDb.db,
        XpLedgerRow.fromEntry(entry, ownerUid: _ownerUid(), nowIso: now),
      );
      _confirmed[entry.id] = entry;
    }
    for (final id in diff.removals) {
      await _ledger.softDelete(_appDb.db, id, now);
      _confirmed.remove(id);
    }
    _recompute(announce: true);
  }

  /// Stores entries written by the server (next build: arrives via sync).
  Future<void> acceptServerEntries(
    Iterable<LedgerEntry> entries, {
    Iterable<String> removedIds = const [],
  }) async {
    final now = _clock.nowUtcIso();
    for (final entry in entries) {
      final serverEntry = entry.withAuthority(XpAuthority.server);
      await _ledger.upsert(
        _appDb.db,
        XpLedgerRow.fromEntry(
          serverEntry,
          ownerUid: _ownerUid(),
          nowIso: now,
          synced: true,
        ),
      );
      _confirmed[entry.id] = serverEntry;
    }
    for (final id in removedIds) {
      await _ledger.softDelete(_appDb.db, id, now);
      _confirmed.remove(id);
    }
    for (final date in _pending.keys.toList()) {
      _pending[date] = [
        for (final entry in _pending[date]!)
          if (!(_confirmed[entry.id]?.sameAward(entry) ?? false)) entry,
      ];
    }
    _recompute(announce: true);
  }

  void _recompute({required bool announce}) {
    final pending = _unconfirmedPending;
    final totals = ledgerTotals([..._confirmed.values, ...pending]);
    final previousLevel = progress.value.level;

    totalXp.value = totals.total;
    categoryXp.value = {
      for (final entry in totals.byCategory.entries)
        entry.key.name: entry.value,
    };
    pendingXp.value = pending.fold(0, (sum, e) => sum + e.amount);
    progress.value = LevelCurve.resolve(totals.total);
    if (announce && progress.value.level > previousLevel) {
      leveledUp.value = true;
    }
    revision.value++;
  }

  // --- Sync ---

  /// Client-written entries upload for backup / server comparison. Entries
  /// are only downloaded once the server is the authority.
  @override
  Future<List<SyncPush>> collectPending() async =>
      authority.value == XpAuthority.client
      ? await _ledger.pending(_appDb.db)
      : const [];

  @override
  List<String> get pullCollections =>
      authority.value == XpAuthority.server ? const ['xp_ledger'] : const [];

  @override
  Future<Set<LocalDate>?> applyRemote(
    String collection,
    Map<String, dynamic> data,
  ) async {
    if (collection != 'xp_ledger' || authority.value != XpAuthority.server) {
      return null;
    }
    final row = XpLedgerRow.fromRow(data);
    if (row.isDeleted) {
      await acceptServerEntries(const [], removedIds: [row.uid]);
    } else {
      await acceptServerEntries([row.entry]);
    }
    return const {};
  }
}
