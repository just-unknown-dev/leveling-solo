import 'package:just_database/just_database.dart';

/// Base for every row that syncs across devices.
///
/// `id` (from [DbRecord]) is only the local row key. [uid] is the identity
/// shared by all devices: a UUID v7 for user-created rows, or a deterministic
/// key (e.g. habit + date) for events that must never be duplicated.
abstract class SyncRecord extends DbRecord {
  const SyncRecord({
    super.id,
    required this.uid,
    required this.ownerUid,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.synced = false,
  });

  final String uid;

  /// Firebase / local-guest uid of the account that owns the row.
  final String ownerUid;

  /// UTC ISO-8601 timestamps. [updatedAt] drives last-writer-wins merging.
  final String createdAt;
  final String updatedAt;

  /// Soft-delete tombstone (UTC ISO-8601), synced so deletes propagate.
  final String? deletedAt;

  /// Local-only outbox flag; never uploaded.
  final bool synced;

  bool get isDeleted => deletedAt != null;

  /// Columns specific to the record type.
  Map<String, dynamic> get fields;

  @override
  Map<String, dynamic> toMap() => {
    'uid': uid,
    'owner_uid': ownerUid,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'deleted_at': deletedAt,
    'synced': synced,
    ...fields,
  };

  /// Document uploaded to Firestore (no local-only fields).
  Map<String, dynamic> toSyncMap() => toMap()
    ..remove('synced')
    ..remove('id');

  /// Copy with new metadata; used for edits, soft deletes and sync marks.
  SyncRecord withMeta({
    int? id,
    required String updatedAt,
    String? deletedAt,
    bool clearDeleted = false,
    bool synced = false,
  });
}

/// Columns every synced table carries in addition to its own.
List<DbColumn> syncColumns() => [
  DbColumn.text('uid', notNull: true, unique: true),
  DbColumn.text('owner_uid', defaultValue: ''),
  DbColumn.text('created_at', notNull: true),
  DbColumn.text('updated_at', notNull: true),
  DbColumn.text('deleted_at'),
  DbColumn.boolean('synced', defaultValue: false),
];

/// Coerces just_database's loosely-typed booleans.
bool dbBool(Object? value) =>
    value == true || value == 1 || value == '1' || value == 'true';

/// Quotes [value] as a SQL string literal.
String sqlString(String value) => "'${value.replaceAll("'", "''")}'";
