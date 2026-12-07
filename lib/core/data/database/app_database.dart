import 'dart:async';

import 'package:just_database/just_database.dart';

import 'database_quarantine.dart';

/// Opens and holds the single [JustDatabase] instance for the app, and keeps
/// its schema version up to date.
///
/// Persistence works on every target: native saves a file in the app support
/// directory, web uses IndexedDB. The rest of the app talks to this through
/// repositories so the platform details stay hidden.
class AppDatabase {
  AppDatabase._(
    this.db,
    this.previousSchemaVersion, {
    this.recoveredFromUnreadable = false,
  }) {
    db.onSaveError = (error, _) => _saveErrors.add(error);
  }

  /// The underlying SQL engine instance.
  final JustDatabase db;

  final StreamController<Object> _saveErrors =
      StreamController<Object>.broadcast();

  /// Background saves that failed. The next change saves again; [flush]
  /// throws the last failure.
  Stream<Object> get saveErrors => _saveErrors.stream;

  /// Schema version found before this launch (0 for a new or pre-versioning
  /// database).
  final int previousSchemaVersion;

  /// True when the stored database could not be read (corruption or a lost
  /// key) and was moved aside so the app could start fresh. Local data is then
  /// restored from the cloud by sync.
  final bool recoveredFromUnreadable;

  static const String _name = 'leveling_solo';

  /// Current schema. v2 introduced cross-device uids, soft deletes, habit
  /// completions, level events and the XP ledger.
  static const int schemaVersion = 2;

  /// Tables from the v1 schema, dropped when upgrading to v2. Local data was
  /// agreed to reset at this point, so there is no data migration.
  static const List<String> _v1Tables = [
    'habits',
    'habit_logs',
    'quests',
    'quest_milestones',
    'food_entries',
    'activity_logs',
    'transactions',
  ];

  bool get upgradedFromV1 => previousSchemaVersion < 2;

  /// Opens the app database, encrypted at rest when [encryptionKey] is given.
  ///
  /// A plaintext database from before encryption is deleted (local data was
  /// agreed to reset; the cloud copy is restored by sync). An unreadable
  /// database is quarantined rather than silently overwritten.
  static Future<AppDatabase> open({
    String name = _name,
    bool persist = true,
    String? encryptionKey,
  }) async {
    if (persist && encryptionKey != null) {
      final stored = await DatabaseManager.listDatabases();
      final plaintext = stored.any(
        (d) => d.name.toLowerCase() == name.toLowerCase() && !d.isEncrypted,
      );
      if (plaintext) await DatabaseManager.deleteDatabase(name);
    }

    Future<JustDatabase> openDb() =>
        JustDatabase.open(name, persist: persist, encryptionKey: encryptionKey);

    var recovered = false;
    JustDatabase db;
    try {
      db = await openDb();
    } on StateError catch (error) {
      // Unreadable (damaged, or the key is lost) — unless the file is fine
      // and only held by another copy of the app, which must keep it.
      if (!persist || _heldElsewhere(error)) rethrow;
      await quarantineDatabase(name);
      recovered = true;
      db = await openDb();
    }
    return attach(db, recoveredFromUnreadable: recovered);
  }

  /// just_database throws the same [StateError] type for a file it cannot
  /// read and for one locked by another process or browser tab; only the
  /// message tells them apart.
  static bool _heldElsewhere(StateError error) =>
      error.message.contains('open in another');

  /// Wraps an already-open database, applying schema upgrades.
  static Future<AppDatabase> attach(
    JustDatabase db, {
    bool recoveredFromUnreadable = false,
  }) async {
    final previous = await _upgradeSchema(db);
    return AppDatabase._(
      db,
      previous,
      recoveredFromUnreadable: recoveredFromUnreadable,
    );
  }

  /// Waits until every write so far has been saved.
  Future<void> flush() => db.flush();

  /// Deletes every row of every app table (sign-out / account deletion),
  /// plus the sync bookkeeping in `app_meta`. The schema stays in place.
  Future<void> wipe(Iterable<String> tables) async {
    for (final table in tables) {
      await _exec(db, 'DELETE FROM $table');
    }
    await _exec(db, "DELETE FROM app_meta WHERE key LIKE 'sync.%'");
    await db.flush();
  }

  /// Reads a value from the `app_meta` table (e.g. sync cursors).
  Future<String?> readMeta(String key) async {
    final result = await db.query(
      "SELECT value FROM app_meta WHERE key = '${key.replaceAll("'", "''")}'",
    );
    if (!result.success || result.rows.isEmpty) return null;
    return result.rows.first['value'] as String?;
  }

  /// Writes a value to the `app_meta` table.
  Future<void> writeMeta(String key, String value) async {
    final k = key.replaceAll("'", "''");
    final v = value.replaceAll("'", "''");
    final exists = await readMeta(key) != null;
    await _exec(
      db,
      exists
          ? "UPDATE app_meta SET value = '$v' WHERE key = '$k'"
          : "INSERT INTO app_meta (key, value) VALUES ('$k', '$v')",
    );
  }

  /// Applies schema upgrades and returns the version found before them.
  /// Tables themselves are created by each repository's `ensureSchema`.
  static Future<int> _upgradeSchema(JustDatabase db) async {
    await _exec(
      db,
      'CREATE TABLE IF NOT EXISTS app_meta ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'key TEXT NOT NULL UNIQUE, value TEXT)',
    );
    final result = await db.query(
      "SELECT value FROM app_meta WHERE key = 'schema_version'",
    );
    final hasRow = result.success && result.rows.isNotEmpty;
    final current = hasRow
        ? int.tryParse('${result.rows.first['value']}') ?? 0
        : 0;

    if (current < 2) {
      for (final table in _v1Tables) {
        await _exec(db, 'DROP TABLE IF EXISTS $table');
      }
    }
    // Later versions add steps here: `if (current < 3) { ... }`.

    if (current != schemaVersion) {
      await _exec(
        db,
        hasRow
            ? "UPDATE app_meta SET value = '$schemaVersion' "
                  "WHERE key = 'schema_version'"
            : 'INSERT INTO app_meta (key, value) '
                  "VALUES ('schema_version', '$schemaVersion')",
      );
    }
    return current;
  }

  static Future<void> _exec(JustDatabase db, String sql) async {
    final result = await db.execute(sql);
    if (!result.success) {
      throw StateError('Schema step failed ($sql): ${result.errorMessage}');
    }
  }

  /// Saves and closes the database (throws if that last save fails).
  Future<void> close() async {
    try {
      await db.close();
    } finally {
      await _saveErrors.close();
    }
  }
}
