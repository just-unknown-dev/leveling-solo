import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Provides the key that encrypts the local database at rest.
///
/// The key is 256 random bits generated on first launch and kept in the
/// platform keystore (Android Keystore / iOS Keychain). It never leaves the
/// device: after a reinstall the old file cannot be decrypted, so the app
/// starts fresh locally and restores from the cloud copy. On the web the
/// browser has no hardware keystore, so this protection is best-effort.
class DatabaseKeyStore {
  DatabaseKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _keyName = 'leveling_solo.db_key.v1';

  final FlutterSecureStorage _storage;

  Future<String> obtainKey() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final key = base64UrlEncode(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    await _storage.write(key: _keyName, value: key);
    return key;
  }

  /// Forgets the key (used when wiping local data on sign-out / deletion).
  Future<void> deleteKey() => _storage.delete(key: _keyName);
}
