import 'package:just_database/just_database.dart';

/// Opens and holds the single [JustDatabase] instance for the app.
///
/// Persistence works on every target: native uses path_provider files, web
/// uses OPFS + a web worker (WAL) with an IndexedDB fallback. The rest of the
/// app talks to this through repositories so the platform details stay hidden.
class AppDatabase {
  AppDatabase._(this.db);

  /// The underlying SQL engine instance.
  final JustDatabase db;

  static const String _name = 'leveling_solo';

  static Future<AppDatabase> open() async {
    final db = await JustDatabase.open(_name);
    return AppDatabase._(db);
  }

  Future<void> close() => db.close();
}
