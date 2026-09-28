import 'package:just_database/just_database.dart';

import '../../../core/data/database/sync_record.dart';

/// A stored line of a week's grocery list: a tick on a line derived from the
/// meal plan, or a line of the user's own. Syncs across the user's devices.
///
/// The uid is deterministic, `groc:<week>:<lineKey>` (see
/// `GroceryLine.key` for the line keys), so a tick exists once per line and
/// week across devices.
class GroceryItem extends SyncRecord {
  const GroceryItem({
    super.id,
    required super.uid,
    required super.ownerUid,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.synced,
    required this.week,
    required this.lineKey,
    this.name,
    this.amount,
    this.checked = false,
  });

  /// The ISO week key (`2026-W40`).
  final String week;

  /// The line's key within the week (`f:banana`, `b:eggs`, `q:…`, `c:<uuid>`).
  final String lineKey;

  /// The user's text, for the user's own lines; null for derived lines.
  final String? name;

  /// For a derived line, the amount's key when it was ticked (a changed
  /// amount shows the line unticked again); for the user's own lines, the
  /// amount they typed, if any.
  final String? amount;
  final bool checked;

  /// Prefix of the user's own lines' keys.
  static const String userLinePrefix = 'c:';

  static String uidFor(String week, String lineKey) => 'groc:$week:$lineKey';

  /// Whether this is one of the user's own lines.
  bool get isUserLine => lineKey.startsWith(userLinePrefix);

  /// A copy with [checked] and a new stamp (same line).
  GroceryItem withChecked(bool checked, {required String updatedAt}) =>
      GroceryItem(
        id: id,
        uid: uid,
        ownerUid: ownerUid,
        createdAt: createdAt,
        updatedAt: updatedAt,
        week: week,
        lineKey: lineKey,
        name: name,
        amount: amount,
        checked: checked,
      );

  @override
  Map<String, dynamic> get fields => {
    'week': week,
    'line_key': lineKey,
    'name': name,
    'amount': amount,
    'checked': checked,
  };

  @override
  GroceryItem withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  }) => GroceryItem(
    id: id ?? this.id,
    uid: uid,
    ownerUid: ownerUid,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: clearDeleted ? null : (deletedAt ?? this.deletedAt),
    synced: synced,
    week: week,
    lineKey: lineKey,
    name: name,
    amount: amount,
    checked: checked,
  );

  static GroceryItem fromRow(Map<String, dynamic> row) => GroceryItem(
    id: row['id'] as int?,
    uid: row['uid'] as String,
    ownerUid: row['owner_uid'] as String? ?? '',
    createdAt: row['created_at'] as String,
    updatedAt: row['updated_at'] as String,
    deletedAt: row['deleted_at'] as String?,
    synced: dbBool(row['synced']),
    week: row['week'] as String? ?? '',
    lineKey: row['line_key'] as String? ?? '',
    name: row['name'] as String?,
    amount: row['amount'] as String?,
    checked: dbBool(row['checked']),
  );
}

/// ORM table mapping for [GroceryItem].
class GroceryItemTable extends DbTable<GroceryItem> {
  @override
  String get tableName => 'grocery_items';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('week', notNull: true),
    DbColumn.text('line_key', notNull: true),
    DbColumn.text('name'),
    DbColumn.text('amount'),
    DbColumn.boolean('checked', defaultValue: false),
  ];

  @override
  GroceryItem fromRow(Map<String, dynamic> row) => GroceryItem.fromRow(row);
}
