import 'dart:math' as math;

import '../time/iso_week.dart';
import '../time/local_date.dart';
import '../xp/ledger.dart';
import '../xp/ledger_kind.dart';

/// The weekly bosses, each a bad habit in monster form.
enum BossId {
  snoozeSlime,
  doomscrollWisp,
  clutterGolem,
  impulseImp;

  static BossId? tryParse(String? name) {
    for (final id in values) {
      if (id.name == name) return id;
    }
    return null;
  }
}

class BossDef {
  const BossDef({required this.id, this.maxHp = 100});

  final BossId id;
  final int maxHp;
}

abstract final class BossCatalog {
  static const List<BossDef> all = [
    BossDef(id: BossId.snoozeSlime),
    BossDef(id: BossId.doomscrollWisp),
    BossDef(id: BossId.clutterGolem),
    BossDef(id: BossId.impulseImp),
  ];

  /// The boss of [week]; bosses take turns week by week.
  static BossDef forWeek(IsoWeek week) =>
      all[(week.year * 53 + week.week) % all.length];
}

/// Damage the boss takes from real-life actions (XP ledger entries),
/// versioned like `XpPolicy`. Fighting the boss never grants XP.
class BossPolicy {
  const BossPolicy({
    required this.version,
    required this.habitCompletion,
    required this.activity,
    required this.milestone,
    required this.foodLog,
    required this.foodLogsPerDay,
    required this.transaction,
    required this.transactionsPerDay,
    required this.levelUp,
    required this.questCompletion,
    required this.dailyCap,
  });

  static const BossPolicy v1 = BossPolicy(
    version: 1,
    habitCompletion: 10,
    activity: 8,
    milestone: 10,
    foodLog: 4,
    foodLogsPerDay: 2,
    transaction: 4,
    transactionsPerDay: 2,
    levelUp: 15,
    questCompletion: 25,
    dailyCap: 30,
  );

  static const BossPolicy current = v1;

  final int version;
  final int habitCompletion;
  final int activity;
  final int milestone;
  final int foodLog;

  /// Food entries per day that deal damage; later ones deal none.
  final int foodLogsPerDay;
  final int transaction;
  final int transactionsPerDay;
  final int levelUp;
  final int questCompletion;

  /// Most damage the boss can take on one day.
  final int dailyCap;

  /// Damage of one entry before per-day limits (0 for unknown kinds).
  int damageFor(LedgerEntry entry) {
    if (entry.amount <= 0) return 0;
    return switch (entry.kind) {
      LedgerEntryKind.habitCompletion => habitCompletion,
      LedgerEntryKind.activity => activity,
      LedgerEntryKind.milestone => milestone,
      LedgerEntryKind.foodLog => foodLog,
      LedgerEntryKind.transaction => transaction,
      LedgerEntryKind.levelUp => levelUp,
      LedgerEntryKind.questCompletion => questCompletion,
      null => 0,
    };
  }

  /// Entries of [kind] per day that deal damage; `null` means no limit.
  int? hitsPerDay(LedgerEntryKind kind) => switch (kind) {
    LedgerEntryKind.foodLog => foodLogsPerDay,
    LedgerEntryKind.transaction => transactionsPerDay,
    _ => null,
  };
}

/// Damage dealt by one ledger entry.
class BossHit {
  const BossHit({required this.id, required this.date, required this.damage});

  /// The ledger entry id.
  final String id;
  final LocalDate date;
  final int damage;

  @override
  bool operator ==(Object other) =>
      other is BossHit &&
      other.id == id &&
      other.date == date &&
      other.damage == damage;

  @override
  int get hashCode => Object.hash(id, date, damage);

  @override
  String toString() => 'BossHit($id, $date, $damage)';
}

/// The boss of one week, as the user's actions left it.
class BossState {
  const BossState({
    required this.boss,
    required this.week,
    required this.hp,
    required this.hits,
    required this.defeatedOn,
    required this.escaped,
  });

  final BossDef boss;
  final IsoWeek week;

  /// Remaining hit points, 0..`boss.maxHp`.
  final int hp;

  /// Hits in order; their damage adds up to `boss.maxHp - hp`.
  final List<BossHit> hits;

  /// Day the boss's HP reached 0.
  final LocalDate? defeatedOn;

  /// The week is over and the boss survived.
  final bool escaped;

  bool get defeated => hp <= 0;

  int get damageDealt => boss.maxHp - hp;
}

/// Derives the boss of [week] from ledger entries.
///
/// Only entries dated within the week count, each id once, in a deterministic
/// order (by date, then id) like `deriveLedger`. Food and transaction entries
/// are limited per day, the day's total damage is capped at
/// [BossPolicy.dailyCap], and damage stops once the boss is defeated.
BossState deriveBoss(
  IsoWeek week,
  Iterable<LedgerEntry> entries, {
  required LocalDate today,
  BossPolicy policy = BossPolicy.v1,
}) {
  final boss = BossCatalog.forWeek(week);
  final unique = <String, LedgerEntry>{};
  for (final entry in entries) {
    if (!week.contains(entry.date) || policy.damageFor(entry) <= 0) continue;
    final existing = unique[entry.id];
    if (existing == null || entry.date.isBefore(existing.date)) {
      unique[entry.id] = entry;
    }
  }
  final ordered = unique.values.toList()
    ..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.id.compareTo(b.id);
    });

  var hp = boss.maxHp;
  final hits = <BossHit>[];
  LocalDate? day;
  LocalDate? defeatedOn;
  var dayTotal = 0;
  var counts = <LedgerEntryKind, int>{};

  for (final entry in ordered) {
    if (hp <= 0) break;
    if (entry.date != day) {
      day = entry.date;
      dayTotal = 0;
      counts = {};
    }
    final kind = entry.kind!;
    final limit = policy.hitsPerDay(kind);
    if (limit != null) {
      final used = counts[kind] ?? 0;
      if (used >= limit) continue;
      counts[kind] = used + 1;
    }
    final damage = math.min(
      policy.damageFor(entry),
      math.min(policy.dailyCap - dayTotal, hp),
    );
    if (damage <= 0) continue;
    dayTotal += damage;
    hp -= damage;
    hits.add(BossHit(id: entry.id, date: entry.date, damage: damage));
    if (hp <= 0) defeatedOn = entry.date;
  }

  return BossState(
    boss: boss,
    week: week,
    hp: hp,
    hits: List.unmodifiable(hits),
    defeatedOn: defeatedOn,
    escaped: hp > 0 && today.isAfter(week.sunday),
  );
}
