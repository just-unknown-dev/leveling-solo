import 'dart:convert';

import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/database/sync_record.dart';
import '../domain/finance_framework.dart';

/// A money movement: income, an expense, or a transfer into savings.
///
/// The amount is exact ([Money] in minor units) and carries its own currency,
/// so changing the display currency never rewrites history.
class MoneyTransaction extends SyncRecord {
  const MoneyTransaction({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.amount,
    required this.category,
    this.subcategory = '',
    this.tags = const [],
    this.note = '',
    required this.date,
  });

  final Money amount;
  final FinanceCategory category;
  final String subcategory;
  final List<String> tags;
  final String note;
  final LocalDate date;

  TransactionKind get kind => category.kind;

  String get label => note.trim().isEmpty ? category.title : note.trim();

  TransactionLogSource toXpSource() =>
      TransactionLogSource(transactionUid: uid, date: date);

  @override
  Map<String, dynamic> get fields => {
    'kind': kind.name,
    'category': category.name,
    'amount_minor': amount.minor,
    'currency': amount.currency,
    'subcategory': subcategory,
    'tags_json': jsonEncode(tags),
    'note': note,
    'date': date.key,
  };

  @override
  MoneyTransaction withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => MoneyTransaction(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    amount: amount,
    category: category,
    subcategory: subcategory,
    tags: tags,
    note: note,
    date: date,
  );

  static MoneyTransaction fromRow(Map<String, dynamic> row) => MoneyTransaction(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    amount: Money(
      (row['amount_minor'] as int?) ?? 0,
      row['currency'] as String? ?? 'INR',
    ),
    category:
        FinanceCategory.tryParse(row['category'] as String?) ??
        FinanceCategory.other,
    subcategory: (row['subcategory'] as String? ?? '').trim(),
    tags: _decodeTags(row['tags_json']),
    note: row['note'] as String? ?? '',
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
  );
}

List<String> _decodeTags(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) return const [];
  final decoded = jsonDecode(raw);
  if (decoded is! List) return const [];
  return decoded
      .whereType<String>()
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
}
