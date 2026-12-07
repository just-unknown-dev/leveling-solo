import 'package:just_database/just_database.dart';

/// IndexedDB entries cannot be renamed: the unreadable database is deleted.
Future<void> quarantineDatabase(String name) =>
    DatabaseManager.deleteDatabase(name);
