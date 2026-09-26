import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart';

import '../data/database/sync_record.dart';

/// A stored [LedgerEntry]. The row uid is the entry id.
class XpLedgerRow extends SyncRecord {
  const XpLedgerRow({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.entry,
  });

  factory XpLedgerRow.fromEntry(
    LedgerEntry entry, {
    required String ownerUid,
    required String nowIso,
    bool synced = false,
  }) => XpLedgerRow(
    uid: entry.id,
    ownerUid: ownerUid,
    createdAt: nowIso,
    updatedAt: nowIso,
    synced: synced,
    entry: entry,
  );

  final LedgerEntry entry;

  @override
  Map<String, dynamic> get fields => {
    'source': entry.source,
    'category': entry.category.name,
    'amount': entry.amount,
    'date': entry.date.key,
    'policy_version': entry.policyVersion,
    'authority': entry.authority.name,
  };

  @override
  XpLedgerRow withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => XpLedgerRow(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    entry: entry,
  );

  static XpLedgerRow fromRow(Map<String, dynamic> row) => XpLedgerRow(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    entry: LedgerEntry(
      id: row['uid'] as String,
      source: row['source'] as String? ?? '',
      category:
          XpCategory.tryParse(row['category'] as String?) ?? XpCategory.custom,
      amount: (row['amount'] as int?) ?? 0,
      date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
      policyVersion: (row['policy_version'] as int?) ?? 1,
      authority: XpAuthority.parse(row['authority'] as String?),
    ),
  );
}

class XpLedgerTable extends DbTable<XpLedgerRow> {
  @override
  String get tableName => 'xp_ledger';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('source', notNull: true),
    DbColumn.text('category', notNull: true),
    DbColumn.integer('amount', notNull: true),
    DbColumn.text('date', notNull: true),
    DbColumn.integer('policy_version', notNull: true),
    DbColumn.text('authority', defaultValue: 'client'),
  ];

  @override
  XpLedgerRow fromRow(Map<String, dynamic> row) => XpLedgerRow.fromRow(row);
}
