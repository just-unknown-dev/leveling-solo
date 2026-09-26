import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:leveling_core/leveling_core.dart';

import 'pip_art.dart';
import 'pip_composer.dart';

/// Everything that decides how Pip is drawn.
@immutable
class PipSpriteKey {
  const PipSpriteKey({
    required this.level,
    this.expression = PipExpression.neutral,
    this.sashArea,
    this.accessories = const {},
    this.night = true,
  });

  final int level;
  final PipExpression expression;

  /// Colour of the sash mark: the user's strongest area.
  final XpCategory? sashArea;

  /// Equipped shop accessories, at most one per slot.
  final Map<AccessorySlot, ShopItemId> accessories;

  /// Night or Day palette.
  final bool night;

  @override
  bool operator ==(Object other) =>
      other is PipSpriteKey &&
      other.level == level &&
      other.expression == expression &&
      other.sashArea == sashArea &&
      other.night == night &&
      mapEquals(other.accessories, accessories);

  @override
  int get hashCode => Object.hash(
    level,
    expression,
    sashArea,
    night,
    Object.hashAllUnordered(
      accessories.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// Builds and caches Pip's pixel images (16×16, one pixel per grid cell).
///
/// Draw them scaled with `FilterQuality.none` so pixels stay crisp. Images
/// are composed by [PipComposer] from the grids in `PipArt`.
class PipImageCache {
  PipImageCache({this.maxEntries = 256});

  /// Images kept before the least recently used ones are dropped (they are
  /// not disposed: widgets may still draw them).
  final int maxEntries;

  final Map<PipSpriteKey, ui.Image> _cache = {};
  final Map<PipSpriteKey, Future<ui.Image>> _building = {};

  /// The image for [key], built on first use. Concurrent requests for the
  /// same key share one build.
  Future<ui.Image> image(PipSpriteKey key) {
    final cached = this.cached(key);
    if (cached != null) return SynchronousFuture(cached);
    final pending = _building[key];
    if (pending != null) return pending;
    final future = _build(key);
    _building[key] = future;
    future.whenComplete(() => _building.remove(key)).ignore();
    return future;
  }

  Future<ui.Image> _build(PipSpriteKey key) async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      PipComposer.pixels(key),
      PipArt.size,
      PipArt.size,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    final image = await completer.future;
    _cache[key] = image;
    while (_cache.length > maxEntries) {
      _cache.remove(_cache.keys.first);
    }
    return image;
  }

  /// The image for [key] if it was already built.
  ui.Image? cached(PipSpriteKey key) {
    final image = _cache.remove(key);
    if (image == null) return null;
    // Re-insert to mark it as recently used.
    return _cache[key] = image;
  }

  /// Builds the images for [keys] ahead of time.
  Future<void> precache(Iterable<PipSpriteKey> keys) =>
      Future.wait(keys.toSet().map(image));
}
