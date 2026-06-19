import 'package:just_storage/just_storage.dart';

/// Thin typed wrapper around [JustStandardStorage] for lightweight key-value
/// data (cached XP, preferences, flags). Sensitive values should use the
/// secure store instead.
class KvService {
  KvService(this._storage);

  final JustStandardStorage _storage;

  static Future<KvService> create() async {
    final storage = await JustStorage.standard();
    return KvService(storage);
  }

  Future<String?> readString(String key) => _storage.read(key);

  Future<void> writeString(String key, String value) =>
      _storage.write(key, value);

  Future<int?> readInt(String key) async {
    final raw = await _storage.read(key);
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  Future<void> writeInt(String key, int value) =>
      _storage.write(key, value.toString());

  Future<double?> readDouble(String key) async {
    final raw = await _storage.read(key);
    if (raw == null) return null;
    return double.tryParse(raw);
  }

  Future<void> writeDouble(String key, double value) =>
      _storage.write(key, value.toString());

  Future<bool> readBool(String key, {bool defaultValue = false}) async {
    final raw = await _storage.read(key);
    if (raw == null) return defaultValue;
    return raw == 'true';
  }

  Future<void> writeBool(String key, bool value) =>
      _storage.write(key, value.toString());

  Future<void> delete(String key) => _storage.delete(key);

  Stream<String?> watch(String key) => _storage.watch(key);
}
