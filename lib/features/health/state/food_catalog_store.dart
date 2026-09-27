import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_signals/just_signals.dart';

import '../domain/food/food_catalog.dart';

/// The built-in food library, loaded once on first need.
///
/// [catalog] starts empty; screens that list or look up foods call
/// [ensureLoaded] (cheap after the first time) and rebuild when it fills.
class FoodCatalogStore {
  FoodCatalogStore({Future<FoodCatalog> Function()? load})
    : _load = load ?? (() => FoodCatalog.load(rootBundle));

  final Future<FoodCatalog> Function() _load;

  /// The library; empty until [ensureLoaded] completes.
  final Signal<FoodCatalog> catalog = Signal<FoodCatalog>(FoodCatalog.empty());

  Future<FoodCatalog>? _loading;
  bool _loaded = false;

  /// Whether the library has been read.
  bool get isLoaded => _loaded;

  /// Reads the library the first time; later calls return the same result
  /// (synchronously once loaded). A failed read is reported and retried on
  /// the next call.
  Future<FoodCatalog> ensureLoaded() {
    if (_loaded) return SynchronousFuture(catalog.value);
    return _loading ??= _read();
  }

  Future<FoodCatalog> _read() async {
    try {
      final loaded = await _load();
      catalog.value = loaded;
      _loaded = true;
      return loaded;
    } catch (error, stack) {
      _loading = null;
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'food catalog',
        ),
      );
      return catalog.value;
    }
  }
}
