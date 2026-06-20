import 'config_parser.dart';
import 'json_asset_loader.dart';

/// Central registry for loading and caching typed JSON configuration.
///
/// Config is loaded once during app bootstrap and then served from memory.
class ConfigRegistry {
  ConfigRegistry({JsonAssetLoader? loader})
    : _loader = loader ?? const JsonAssetLoader();

  final JsonAssetLoader _loader;
  final Map<String, Object?> _cache = <String, Object?>{};

  /// Preloads [assetPath] and parses it with [parser], storing the result.
  Future<T> preload<T>(String assetPath, ConfigParser<T> parser) async {
    if (_cache.containsKey(assetPath)) {
      return _cache[assetPath] as T;
    }
    final raw = await _loader.load(assetPath);
    final parsed = parser.parse(raw);
    _cache[assetPath] = parsed as Object?;
    return parsed;
  }

  /// Reads a parsed config value from cache.
  T require<T>(String assetPath) {
    final value = _cache[assetPath];
    if (value == null) {
      throw StateError('Config "$assetPath" was not preloaded.');
    }
    return value as T;
  }

  bool isLoaded(String assetPath) => _cache.containsKey(assetPath);
}
