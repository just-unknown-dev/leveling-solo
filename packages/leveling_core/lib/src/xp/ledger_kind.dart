import 'ledger.dart';

/// The kind of real-world event a ledger entry records, read from the prefix
/// of its deterministic id (see `XpSource.ledgerId`).
enum LedgerEntryKind {
  habitCompletion('habit_complete:'),
  foodLog('food:'),
  activity('activity:'),
  transaction('txn:'),
  milestone('milestone:'),
  levelUp('level:'),
  questCompletion('quest_complete:');

  const LedgerEntryKind(this.prefix);

  /// Id prefix, including the trailing colon.
  final String prefix;

  /// The kind of the entry with [ledgerId]; `null` for unknown prefixes.
  static LedgerEntryKind? of(String ledgerId) {
    for (final kind in values) {
      if (ledgerId.startsWith(kind.prefix)) return kind;
    }
    return null;
  }
}

extension LedgerEntryKindOf on LedgerEntry {
  LedgerEntryKind? get kind => LedgerEntryKind.of(id);
}
