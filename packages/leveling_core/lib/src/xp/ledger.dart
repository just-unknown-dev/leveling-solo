import 'dart:collection';

import '../health/activity_rules.dart';
import '../time/local_date.dart';
import 'xp_policy.dart';
import 'xp_sources.dart';

/// Who wrote a ledger entry.
///
/// This build: the app ([client]). Next build: a server function ([server])
/// re-derives the same entries; clients then only show their own derivation
/// as pending until the server's copy arrives.
enum XpAuthority {
  client,
  server;

  static XpAuthority parse(String? name) =>
      name == server.name ? server : client;
}

/// One XP award. Entries are a pure function of the source records: the id,
/// amount and date always come out the same for the same inputs.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.source,
    required this.category,
    required this.amount,
    required this.date,
    required this.policyVersion,
    this.authority = XpAuthority.client,
  });

  factory LedgerEntry.fromJson(Map<String, Object?> json) => LedgerEntry(
    id: json['id'] as String,
    source: json['source'] as String,
    category: XpCategory.tryParse(json['category'] as String?)!,
    amount: json['amount'] as int,
    date: LocalDate.parse(json['date'] as String),
    policyVersion: json['policyVersion'] as int,
    authority: XpAuthority.parse(json['authority'] as String?),
  );

  final String id;

  /// `collection/uid` of the record that earned it.
  final String source;
  final XpCategory category;
  final int amount;
  final LocalDate date;
  final int policyVersion;
  final XpAuthority authority;

  LedgerEntry withAuthority(XpAuthority value) => LedgerEntry(
    id: id,
    source: source,
    category: category,
    amount: amount,
    date: date,
    policyVersion: policyVersion,
    authority: value,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'source': source,
    'category': category.name,
    'amount': amount,
    'date': date.key,
    'policyVersion': policyVersion,
    'authority': authority.name,
  };

  /// Same award, ignoring who wrote it.
  bool sameAward(LedgerEntry other) =>
      other.id == id &&
      other.source == source &&
      other.category == category &&
      other.amount == amount &&
      other.date == date &&
      other.policyVersion == policyVersion;

  @override
  bool operator ==(Object other) =>
      other is LedgerEntry && sameAward(other) && other.authority == authority;

  @override
  int get hashCode =>
      Object.hash(id, source, category, amount, date, policyVersion, authority);

  @override
  String toString() => 'LedgerEntry($id, ${category.name}, $amount, $date)';
}

/// Derives the XP ledger from live source records.
///
/// * Duplicate sources (same ledger id) count once.
/// * Records dated after `today + 1` earn nothing (the day of slack covers
///   timezone differences); habit completions entered more than
///   [XpPolicy.habitBackfillDays] after the fact earn nothing either.
/// * Per-day count limits and category caps apply to everyday activity, in a
///   deterministic order (by date, then ledger id), so every device and the
///   server agree on which entries were capped.
List<LedgerEntry> deriveLedger(
  Iterable<XpSource> sources, {
  XpPolicy policy = XpPolicy.current,
  LocalDate? today,
}) {
  final unique = SplayTreeMap<String, XpSource>();
  for (final source in sources) {
    if (!_plausible(source, policy, today)) continue;
    unique.putIfAbsent(source.ledgerId, () => source);
  }

  final ordered = unique.values.toList()
    ..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.ledgerId.compareTo(b.ledgerId);
    });

  final entries = <LedgerEntry>[];
  LocalDate? day;
  var counts = <Type, int>{};
  var totals = <XpCategory, int>{};

  for (final source in ordered) {
    if (source.date != day) {
      day = source.date;
      counts = {};
      totals = {};
    }

    var amount = _baseAmount(source, policy);
    if (amount <= 0) continue;

    final limit = _dailyCountLimit(source, policy);
    if (limit != null) {
      final used = counts[source.runtimeType] ?? 0;
      if (used >= limit) continue;
      counts[source.runtimeType] = used + 1;
    }

    if (_isCapped(source)) {
      final cap = policy.dailyCategoryCaps[source.category];
      if (cap != null) {
        final used = totals[source.category] ?? 0;
        amount = amount.clamp(0, cap - used);
        if (amount <= 0) continue;
        totals[source.category] = used + amount;
      }
    }

    entries.add(
      LedgerEntry(
        id: source.ledgerId,
        source: source.sourcePath,
        category: source.category,
        amount: amount,
        date: source.date,
        policyVersion: policy.version,
      ),
    );
  }
  return entries;
}

bool _plausible(XpSource source, XpPolicy policy, LocalDate? today) {
  if (today != null && source.date.isAfter(today.addDays(1))) return false;
  final recordedOn = source.recordedOn;
  if (source is HabitCompletionSource && recordedOn != null) {
    return source.date.daysUntil(recordedOn) <= policy.habitBackfillDays;
  }
  return true;
}

int _baseAmount(XpSource source, XpPolicy policy) => switch (source) {
  HabitCompletionSource(:final habitLevel) =>
    policy.habitCompletionPerLevel * habitLevel.clamp(1, 5),
  FoodLogSource() => policy.foodLog,
  ActivityLogSource(:final minutes, :final activityLevel) =>
    ActivityRules.isQualifying(minutes)
        ? policy.activityPerLevel * activityLevel.clamp(1, 5)
        : 0,
  TransactionLogSource() => policy.transactionLog,
  MilestoneSource() => policy.milestone,
  LevelUpSource(:final level) => policy.levelUpPerLevel * level.clamp(1, 5),
  QuestCompletionSource() => policy.questCompletion,
};

int? _dailyCountLimit(XpSource source, XpPolicy policy) => switch (source) {
  FoodLogSource() => policy.foodLogsPerDay,
  ActivityLogSource() => policy.activitiesPerDay,
  TransactionLogSource() => policy.transactionsPerDay,
  _ => null,
};

bool _isCapped(XpSource source) =>
    source is! LevelUpSource && source is! QuestCompletionSource;

/// Total XP overall and per category.
({int total, Map<XpCategory, int> byCategory}) ledgerTotals(
  Iterable<LedgerEntry> entries,
) {
  var total = 0;
  final byCategory = <XpCategory, int>{};
  for (final entry in entries) {
    total += entry.amount;
    byCategory[entry.category] =
        (byCategory[entry.category] ?? 0) + entry.amount;
  }
  return (total: total, byCategory: byCategory);
}

/// Changes needed to turn [existing] ledger entries into [derived] ones.
class LedgerDiff {
  const LedgerDiff({required this.upserts, required this.removals});

  /// New entries, or entries whose award changed.
  final List<LedgerEntry> upserts;

  /// Ids of entries that no longer have a source (revoked XP).
  final List<String> removals;

  bool get isEmpty => upserts.isEmpty && removals.isEmpty;
}

LedgerDiff diffLedger({
  required Iterable<LedgerEntry> existing,
  required Iterable<LedgerEntry> derived,
}) {
  final current = {for (final e in existing) e.id: e};
  final wanted = {for (final e in derived) e.id: e};
  return LedgerDiff(
    upserts: [
      for (final entry in wanted.values)
        if (!(current[entry.id]?.sameAward(entry) ?? false)) entry,
    ],
    removals: [
      for (final id in current.keys)
        if (!wanted.containsKey(id)) id,
    ],
  );
}
