import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_database/just_database.dart';
import 'package:path_provider/path_provider.dart';

/// Moves the database file aside: `<name>.jdb` in just_database's folder,
/// `just_database/` in the app support directory (2.x) and, if there is
/// one, in the documents directory (1.x, which 2.x would otherwise copy
/// over again on the next open).
Future<void> quarantineDatabase(String name) async {
  final stamp = DateTime.now().toUtc().millisecondsSinceEpoch;
  var moved = false;
  for (final base in [
    await getApplicationSupportDirectory(),
    await _documents(),
  ]) {
    if (base == null) continue;
    final file = File(
      [base.path, 'just_database', '$name.jdb'].join(Platform.pathSeparator),
    );
    if (!file.existsSync()) continue;
    final aside = '${file.path}.unreadable-$stamp';
    await file.rename(aside);
    debugPrint('AppDatabase: moved the unreadable database to $aside');
    moved = true;
  }
  // Not where just_database 2 keeps its files: let it remove the database
  // itself rather than fail to open it again.
  if (!moved) await DatabaseManager.deleteDatabase(name);
}

Future<Directory?> _documents() async {
  try {
    return await getApplicationDocumentsDirectory();
  } catch (_) {
    return null; // No documents directory on this platform.
  }
}
