import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;

/// Draws a pixel image (Pip, a boss, a decoration) in an engine scene,
/// centred on [position], [size] world units wide and nearest-neighbour
/// filtered so pixels stay crisp.
///
/// The engine's own `Sprite` is batched and ignores size and flips, so pixel
/// art uses this instead. [scaleX]/[scaleY] allow squash and stretch around
/// the centre; they multiply the engine's uniform `scale` (which a scene can
/// tween as a whole). Transparency comes from `opacity` and is applied
/// through the paint, without an offscreen layer.
class PixelRenderable extends jge.Renderable {
  PixelRenderable({
    required this.image,
    required this.size,
    this.source,
    jge.Vector3? position,
    super.layer,
    super.zOrder,
  }) : super(position: position ?? jge.Vector3.zero());

  /// The source image (e.g. 16×16).
  ui.Image image;

  /// Width in world units; height keeps the image's aspect ratio.
  double size;

  /// The part of [image] to draw (a frame of a sprite sheet); null draws
  /// the whole image.
  ui.Rect? source;

  double scaleX = 1;
  double scaleY = 1;

  /// Mirror horizontally.
  bool flipX = false;

  final ui.Paint _paint = ui.Paint()
    ..filterQuality = ui.FilterQuality.none
    ..isAntiAlias = false;

  ui.Rect get _source =>
      source ??
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

  /// Drawn width in world units before scaling.
  double get width => size;

  /// Drawn height in world units before scaling (keeps the aspect ratio).
  double get height {
    final src = _source;
    return src.width == 0 ? size : size * src.height / src.width;
  }

  double get _scaleX => scale.x * scaleX;
  double get _scaleY => scale.y * scaleY;

  @override
  void render(ui.Canvas canvas, ui.Size screenSize) {
    final alpha = opacity.clamp(0.0, 1.0);
    final sx = _scaleX;
    final sy = _scaleY;
    if (alpha <= 0 || size <= 0 || sx == 0 || sy == 0) return;
    final src = _source;
    if (src.isEmpty) return;

    final tint = this.tint;
    _paint
      ..color = ui.Color.fromRGBO(255, 255, 255, alpha)
      ..colorFilter = tint == null
          ? null
          : ui.ColorFilter.mode(tint, ui.BlendMode.modulate);

    canvas
      ..save()
      ..translate(position.x, position.y);
    if (rotation != 0) canvas.rotate(rotation);
    canvas
      ..scale(flipX ? -sx : sx, sy)
      ..drawImageRect(
        image,
        src,
        ui.Rect.fromCenter(center: ui.Offset.zero, width: size, height: height),
        _paint,
      )
      ..restore();
  }

  /// [bounds] is centred on [position] already.
  @override
  bool get boundsAreWorldSpace => true;

  @override
  ui.Rect? get bounds {
    final w = (size * _scaleX).abs();
    final h = (height * _scaleY).abs();
    final centre = ui.Offset(position.x, position.y);
    if (rotation == 0) {
      return ui.Rect.fromCenter(center: centre, width: w, height: h);
    }
    // Any rotation fits inside the circle through the corners.
    final d = math.sqrt(w * w + h * h);
    return ui.Rect.fromCenter(center: centre, width: d, height: d);
  }
}
