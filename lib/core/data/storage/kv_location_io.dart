import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_storage/just_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Folder name of the app's own key-value store.
const String kvFolderName = 'leveling_kv';

/// Opens the app's key-value store in its own folder.
///
/// just_storage keeps every "standard" store in one `just_storage.json` per
/// folder and rewrites the whole file on each write, so two libraries sharing
/// the default folder (the game engine's cache does) can overwrite each other.
/// The first launch after this change copies the old file across so existing
/// settings survive; the old file is left in place.
///
/// A settings file that can't be read (damaged, or edited by hand) makes
/// just_storage refuse every call until the store is cleared, so it is
/// copied aside as `just_storage.json.unreadable-<utc ms>` and the store
/// starts empty: synced settings come back on the next sync.
Future<JustStandardStorage> openKvStorage({Directory? base}) async {
  final root = base ?? await getApplicationSupportDirectory();
  final dir = Directory('${root.path}${Platform.pathSeparator}$kvFolderName');
  final target = File('${dir.path}${Platform.pathSeparator}just_storage.json');
  if (!target.existsSync()) {
    await dir.create(recursive: true);
    final legacy = File(
      '${root.path}${Platform.pathSeparator}just_storage.json',
    );
    if (legacy.existsSync()) {
      try {
        await legacy.copy(target.path);
      } catch (e) {
        debugPrint('KvService: could not copy the old settings file. $e');
      }
    }
  }
  final storage = await JustStorage.standard(dir);
  try {
    await storage.readAll();
  } on StorageCorruptException catch (e) {
    final aside =
        '${target.path}.unreadable-${DateTime.now().toUtc().millisecondsSinceEpoch}';
    try {
      await target.copy(aside);
      debugPrint('KvService: settings unreadable, kept a copy at $aside. $e');
    } catch (copyError) {
      debugPrint('KvService: settings unreadable, no copy kept. $copyError');
    }
    await storage.clear();
  }
  return storage;
}
