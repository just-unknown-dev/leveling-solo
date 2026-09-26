import 'package:just_storage/just_storage.dart';

/// On the web every key is its own localStorage entry, so sharing the default
/// store with other libraries cannot overwrite our values.
Future<JustStandardStorage> openKvStorage({Object? base}) =>
    JustStorage.standard();
