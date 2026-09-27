import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';

import '../../../core/game/game_scene.dart';
import '../../../core/game/pip_renderable.dart';
import '../../pip/art/pip_image_cache.dart';
import '../art/decoration_art.dart';
import '../art/grove_art.dart';
import '../art/pip_fx_art.dart';
import '../pip/pip_walker.dart';

/// Pip's grove in the game engine: the static pixel scene, twinkling stars,
/// glowing tree motes, drifting fireflies, the owned decorations and Pip
/// strolling on the grass.
///
/// Pip follows [PipWalker]: where it stands, which way it faces, its face,
/// hop, bob and wiggle, and the hearts and Z's floating up. The grove screen
/// shares its walker (and runs it) so this scene and the Flutter fallback
/// agree; without one the scene runs a walker of its own.
///
/// World units are grove grid pixels ([worldSize] is [GroveArt.size]): the
/// host zooms the camera by a whole number of physical pixels per grid
/// pixel, so the art stays crisp. The origin is the centre of the grid.
class GroveScene extends GameScene {
  GroveScene({
    required PipSpriteKey pip,
    required List<ShopItemId> decorations,
    required bool night,
    PipWalker? walker,
  }) : _pipKey = pip,
       _decorations = List.of(decorations),
       _palette = GrovePalette.of(night: night),
       _walker = walker ?? PipWalker(),
       _ownsWalker = walker == null;

  PipSpriteKey _pipKey;
  final PipWalker _walker;
  final bool _ownsWalker;

  /// Pip's image for each expression.
  final Map<PipExpression, ui.Image> _pipImages = {};
  List<ShopItemId> _decorations;
  final GrovePalette _palette;

  SceneContext? _ctx;
  int _generation = 0;
  double _time = 0;

  final List<jge.Renderable> _renderables = [];
  PixelRenderable? _background;
  PixelRenderable? _pip;
  final Map<ShopItemId, PixelRenderable> _decor = {};

  /// Elapsed scene time in seconds.
  double get time => _time;

  /// Decorations currently drawn.
  List<ShopItemId> get decorations => List.unmodifiable(_decorations);

  /// The Pip model this scene draws.
  PipWalker get walker => _walker;

  /// Whether the scene is entered and built.
  bool get isBuilt => _background != null;

  /// Number of renderables the scene added to the engine.
  int get renderableCount => _renderables.length;

  bool get _reduceMotion => _ctx?.reduceMotion ?? false;

  @override
  ui.Size get worldSize => GroveArt.size;

  @override
  bool get fillsSurface => true;

  @override
  Future<void> enter(SceneContext ctx) async {
    exit();
    _ctx = ctx;
    final generation = ++_generation;
    _time = 0;
    if (_ownsWalker) _walker.reduceMotion = ctx.reduceMotion;

    final background = await GroveArt.background(_palette).toImage();
    final pipImages = await _loadPip(ctx.pipImages, _pipKey);
    final decorImages = await _decorationImages(_decorations);
    if (generation != _generation) return;
    _pipImages
      ..clear()
      ..addAll(pipImages);

    final rendering = ctx.engine.rendering;
    void add(jge.Renderable r) {
      _renderables.add(r);
      rendering.addRenderable(r);
    }

    add(_background = PixelRenderable(image: background, size: 1, layer: 0));
    add(
      jge.CustomRenderable(
        layer: 1,
        onRender: (canvas, _) => _inGrid(canvas, () {
          GroveArt.paintStars(
            canvas,
            _palette,
            _time,
            reduceMotion: _reduceMotion,
          );
          GroveArt.paintGlow(
            canvas,
            _palette,
            _time,
            lantern: _decorations.contains(ShopItemId.lanternPost),
            reduceMotion: _reduceMotion,
          );
        }),
      ),
    );
    for (final entry in decorImages.entries) {
      final sprite = PixelRenderable(
        image: entry.value,
        size: 1,
        layer: 2,
        zOrder: DecorationArt.drawOrder.indexOf(entry.key),
      );
      _decor[entry.key] = sprite;
      add(sprite);
    }
    add(
      _pip = PixelRenderable(
        image: pipImages[_walker.expression]!,
        size: 1,
        layer: 3,
      ),
    );
    add(
      jge.CustomRenderable(
        layer: 4,
        onRender: (canvas, _) => _inGrid(canvas, () {
          PipFxArt.paint(canvas, _palette, _walker.particles);
          GroveArt.paintFireflies(
            canvas,
            _palette,
            _time,
            reduceMotion: _reduceMotion,
          );
        }),
      ),
    );
    _background!
      ..size = GroveArt.width.toDouble()
      ..position = jge.Vector3.zero();
    _placeDecorations();
    _placePip();
  }

  /// Pip's images for [key] in every expression.
  static Future<Map<PipExpression, ui.Image>> _loadPip(
    PipImageCache cache,
    PipSpriteKey key,
  ) async => {
    for (final expression in PipExpression.values)
      expression: await cache.image(
        PipSpriteKey(
          level: key.level,
          expression: expression,
          sashArea: key.sashArea,
          accessories: key.accessories,
          night: key.night,
        ),
      ),
  };

  Future<Map<ShopItemId, ui.Image>> _decorationImages(
    List<ShopItemId> items,
  ) async {
    final images = <ShopItemId, ui.Image>{};
    for (final item in DecorationArt.drawOrder) {
      if (!items.contains(item)) continue;
      final art = DecorationArt.of(item);
      if (art == null) continue;
      images[item] = await art.toImage();
    }
    return images;
  }

  /// Runs [draw] with the canvas origin at the grid's top-left corner.
  void _inGrid(ui.Canvas canvas, void Function() draw) {
    canvas
      ..save()
      ..translate(-GroveArt.width / 2, -GroveArt.height / 2);
    draw();
    canvas.restore();
  }

  /// World position of grove grid point [grid].
  static jge.Vector3 _world(ui.Offset grid) => jge.Vector3(
    grid.dx - GroveArt.width / 2,
    grid.dy - GroveArt.height / 2,
    0,
  );

  void _placeDecorations() {
    for (final entry in _decor.entries) {
      final rect = GroveArt.decorationRect(entry.key);
      if (rect == null) continue;
      var centre = rect.center;
      if (entry.key == ShopItemId.koi) {
        centre += ui.Offset(
          GroveArt.koiDrift(_time, reduceMotion: _reduceMotion),
          0,
        );
      }
      entry.value
        ..size = rect.width
        ..position = _world(centre);
    }
  }

  void _placePip() {
    final pip = _pip;
    if (pip == null) return;
    final walker = _walker;
    final (sx, sy) = walker.squash;
    // Keep the feet planted while squashing.
    final height = GroveArt.pipSize * sy;
    final feet = ui.Offset(walker.drawX, walker.drawY - walker.lift);
    pip
      ..size = GroveArt.pipSize
      ..scaleX = sx
      ..scaleY = sy
      ..flipX = walker.facing < 0
      ..rotation = walker.tilt
      ..position = _world(feet - ui.Offset(0, height / 2));
    final image = _pipImages[walker.expression];
    if (image != null && !identical(image, pip.image)) pip.image = image;
  }

  @override
  void update(double dt) {
    _time += dt;
    if (_ownsWalker) _walker.advance(dt);
    _placePip();
    if (_decor.containsKey(ShopItemId.koi)) _placeDecorations();
  }

  /// Shows [decorations] (owned and not hidden) from now on.
  Future<void> setDecorations(List<ShopItemId> decorations) async {
    _decorations = List.of(decorations);
    final ctx = _ctx;
    if (ctx == null || !isBuilt) return;
    final generation = _generation;
    final wanted = {
      for (final item in decorations)
        if (DecorationArt.of(item) != null) item,
    };
    for (final item in _decor.keys.toList()) {
      if (wanted.contains(item)) continue;
      final sprite = _decor.remove(item)!;
      _renderables.remove(sprite);
      ctx.engine.rendering.removeRenderable(sprite);
    }
    final missing = [
      for (final item in wanted)
        if (!_decor.containsKey(item)) item,
    ];
    final images = await _decorationImages(missing);
    if (generation != _generation) return;
    for (final entry in images.entries) {
      final sprite = PixelRenderable(
        image: entry.value,
        size: 1,
        layer: 2,
        zOrder: DecorationArt.drawOrder.indexOf(entry.key),
      );
      _decor[entry.key] = sprite;
      _renderables.add(sprite);
      ctx.engine.rendering.addRenderable(sprite);
    }
    _placeDecorations();
  }

  /// Redraws Pip for [key] (level, accessories).
  Future<void> setPip(PipSpriteKey key) async {
    if (key == _pipKey) return;
    _pipKey = key;
    final ctx = _ctx;
    final pip = _pip;
    if (ctx == null || pip == null) return;
    final generation = _generation;
    final images = await _loadPip(ctx.pipImages, key);
    if (generation != _generation) return;
    _pipImages
      ..clear()
      ..addAll(images);
    _placePip();
  }

  @override
  void exit() {
    _generation++;
    final ctx = _ctx;
    if (ctx != null) {
      for (final r in _renderables) {
        ctx.engine.rendering.removeRenderable(r);
      }
    }
    _renderables.clear();
    _decor.clear();
    _background = null;
    _pip = null;
  }
}
