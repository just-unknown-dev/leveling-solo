import 'package:just_storage/just_storage.dart';

import 'kv_location_io.dart'
    if (dart.library.js_interop) 'kv_location_web.dart';
import 'storage_keys.dart';

/// Raw string key-value storage behind [KvService].
abstract interface class KvBackend {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Stream<String?> watch(String key);
}

class _JustStorageBackend implements KvBackend {
  _JustStorageBackend(this._storage);

  final JustStandardStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key);

  @override
  Future<void> write(String key, String value) => _storage.write(key, value);

  @override
  Future<void> delete(String key) => _storage.delete(key);

  @override
  Stream<String?> watch(String key) => _storage.watch(key);
}

/// In-memory backend (tests and previews).
class MemoryKvBackend implements KvBackend {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Stream<String?> watch(String key) => const Stream.empty();
}

/// Typed key-value storage for settings and flags.
///
/// Keys in [StorageKeys.syncedSettings] are synced across devices: every local
/// write records when it happened (`<key>#t`) and marks the settings dirty, so
/// sync can merge them field by field (last writer wins per setting).
class KvService {
  KvService(this._backend);

  /// Opens the app's own store (see `openKvStorage`).
  static Future<KvService> create() async =>
      KvService(_JustStorageBackend(await openKvStorage()));

  final KvBackend _backend;

  /// The underlying store, for the debug storage console.
  JustStandardStorage? get storage => switch (_backend) {
    _JustStorageBackend(:final _storage) => _storage,
    _ => null,
  };

  static const String _dirtyKey = 'sync.settings.dirty';
  static String _stampKey(String key) => '$key#t';

  Future<String?> readString(String key) => _backend.read(key);

  Future<void> writeString(String key, String value) => _write(key, value);

  Future<int?> readInt(String key) async =>
      int.tryParse(await _backend.read(key) ?? '');

  Future<void> writeInt(String key, int value) => _write(key, '$value');

  Future<double?> readDouble(String key) async =>
      double.tryParse(await _backend.read(key) ?? '');

  Future<void> writeDouble(String key, double value) => _write(key, '$value');

  Future<bool> readBool(String key, {bool defaultValue = false}) async {
    final raw = await _backend.read(key);
    return raw == null ? defaultValue : raw == 'true';
  }

  Future<void> writeBool(String key, bool value) => _write(key, '$value');

  Future<void> delete(String key) async {
    await _backend.delete(key);
    if (StorageKeys.syncedSettings.contains(key)) {
      await _backend.delete(_stampKey(key));
    }
  }

  Stream<String?> watch(String key) => _backend.watch(key);

  Future<void> _write(String key, String value) async {
    await _backend.write(key, value);
    if (StorageKeys.syncedSettings.contains(key)) {
      final now = DateTime.now().toUtc();
      await _backend.write(
        _stampKey(key),
        DateTime.fromMillisecondsSinceEpoch(
          now.millisecondsSinceEpoch,
          isUtc: true,
        ).toIso8601String(),
      );
      await _backend.write(_dirtyKey, '1');
    }
  }

  // --- Settings sync ---

  /// Synced settings that have a value: key -> (value, stamp).
  Future<Map<String, ({String value, String stamp})>> syncedSettings() async {
    final result = <String, ({String value, String stamp})>{};
    for (final key in StorageKeys.syncedSettings) {
      final value = await _backend.read(key);
      final stamp = await _backend.read(_stampKey(key));
      if (value != null && stamp != null) {
        result[key] = (value: value, stamp: stamp);
      }
    }
    return result;
  }

  /// Stamp of the local value of [key], if any.
  Future<String?> settingStamp(String key) => _backend.read(_stampKey(key));

  /// Applies a value that came from another device (does not mark dirty).
  Future<void> applyRemoteSetting(
    String key,
    String value,
    String stamp,
  ) async {
    await _backend.write(key, value);
    await _backend.write(_stampKey(key), stamp);
  }

  /// Returns whether settings changed since the last call, and clears the flag.
  Future<bool> takeSettingsDirty() async {
    final dirty = await _backend.read(_dirtyKey) == '1';
    if (dirty) await _backend.delete(_dirtyKey);
    return dirty;
  }

  /// Marks settings for upload again (after a failed upload).
  Future<void> markSettingsDirty() => _backend.write(_dirtyKey, '1');

  /// Removes every synced setting (sign-out / account deletion).
  Future<void> clearSyncedSettings() async {
    for (final key in StorageKeys.syncedSettings) {
      await _backend.delete(key);
      await _backend.delete(_stampKey(key));
    }
    await _backend.delete(_dirtyKey);
  }
}
