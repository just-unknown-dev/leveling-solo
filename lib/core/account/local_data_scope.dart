import 'package:just_signals/just_signals.dart';

import '../data/database/app_database.dart';
import '../data/database/sync_record.dart';
import '../data/storage/kv_service.dart';
import '../data/storage/storage_keys.dart';

/// Owns the question "whose data is on this device?".
///
/// The local database holds one user's data at a time. Rows created before
/// signing in (guest / offline sessions) are adopted by the account that signs
/// in; signing out or deleting the account wipes them.
class LocalDataScope {
  LocalDataScope(this._db, this._kv);

  final AppDatabase _db;
  final KvService _kv;

  /// Bumped when a wipe starts. Controllers that write records derived from
  /// in-memory state (achievements, boss defeats) compare it with the value
  /// at their last load, so they never write the previous account's progress
  /// into the wiped database before the app has reloaded.
  final Signal<int> epoch = Signal<int>(0);

  /// Every table that syncs.
  static const List<String> syncedTables = [
    'habits',
    'habit_completions',
    'quests',
    'quest_milestones',
    'food_entries',
    'activity_logs',
    'custom_foods',
    'saved_meals',
    'meal_plan_slots',
    'meal_plan_templates',
    'grocery_items',
    'transactions',
    'level_events',
    'xp_ledger',
    'game_sessions',
    'unlocks',
    'purchases',
  ];

  /// Moves rows owned by any other uid (a guest session on this device) to
  /// [uid] and queues them for upload, merging them into that account.
  Future<void> adoptForeignRows(String uid) async {
    final owner = sqlString(uid);
    for (final table in syncedTables) {
      final result = await _db.db.execute(
        'UPDATE $table SET owner_uid = $owner, synced = FALSE '
        'WHERE owner_uid <> $owner',
      );
      if (!result.success) {
        throw StateError('Adopting $table failed: ${result.errorMessage}');
      }
    }
    await _db.flush();
  }

  /// Removes all of the user's data from this device.
  Future<void> wipe() async {
    epoch.value++;
    await _db.wipe(syncedTables);
    await _kv.clearSyncedSettings();
    for (final key in [
      ...StorageKeys.deviceGameState,
      ...StorageKeys.deviceAccountState,
    ]) {
      await _kv.delete(key);
    }
  }
}
