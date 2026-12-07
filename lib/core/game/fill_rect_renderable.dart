import 'dart:ui' as ui;

import 'package:just_game_engine/just_game_engine.dart' as jge;

/// A filled rectangle [size] world units big, centred on [position] (the
/// boss stage's ground line).
///
/// just_game_engine 2 draws its own rectangles only as ECS shape
/// components placed by an entity's transform; scenes move and resize this
/// one directly, like their other renderables. Faded by `opacity`.
class FillRectRenderable extends jge.Renderable {
  FillRectRenderable({
    required this.size,
    required this.color,
    super.position,
    super.layer,
    super.zOrder,
  });

  ui.Size size;
  ui.Color color;

  final ui.Paint _paint = ui.Paint();

  @override
  void render(ui.Canvas canvas, ui.Size screenSize) {
    applyTransform(canvas);
    _paint.color = color.withValues(alpha: color.a * opacity.clamp(0.0, 1.0));
    canvas.drawRect(
      ui.Rect.fromCenter(
        center: ui.Offset.zero,
        width: size.width,
        height: size.height,
      ),
      _paint,
    );
    restoreTransform(canvas);
  }

  /// [bounds] is centred on [position] already.
  @override
  bool get boundsAreWorldSpace => true;

  @override
  ui.Rect? get bounds => ui.Rect.fromCenter(
    center: ui.Offset(position.x, position.y),
    width: (size.width * scale.x).abs(),
    height: (size.height * scale.y).abs(),
  );
}
