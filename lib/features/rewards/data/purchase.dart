import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart' show LocalDate;

import '../../../core/data/database/sync_record.dart';

/// A shop item bought with motes. Items are bought once, so the uid is
/// `item:<item id>` and buying on two devices is a single record.
class Purchase extends SyncRecord {
  const Purchase({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.itemId,
    required this.price,
    required this.date,
  });

  /// Deterministic uid of buying [itemId].
  static String uidFor(String itemId) => 'item:$itemId';

  final String itemId;

  /// Motes spent.
  final int price;
  final LocalDate date;

  @override
  Map<String, dynamic> get fields => {
    'item_id': itemId,
    'price': price,
    'date': date.key,
  };

  @override
  Purchase withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => Purchase(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    itemId: itemId,
    price: price,
    date: date,
  );

  static Purchase fromRow(Map<String, dynamic> row) => Purchase(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    itemId: row['item_id'] as String? ?? '',
    price: (row['price'] as int?) ?? 0,
    date: LocalDate.tryParse(row['date'] as String?) ?? LocalDate(1970, 1, 1),
  );
}

/// ORM table mapping for [Purchase].
class PurchaseTable extends DbTable<Purchase> {
  @override
  String get tableName => 'purchases';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('item_id', notNull: true),
    DbColumn.integer('price', notNull: true),
    DbColumn.text('date', notNull: true),
  ];

  @override
  Purchase fromRow(Map<String, dynamic> row) => Purchase.fromRow(row);
}
