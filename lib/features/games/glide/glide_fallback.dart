import 'package:flutter/material.dart';

import '../../pip/ui/pip_avatar.dart';
import 'glide_game.dart';
import 'glide_painter.dart';

/// Leaf Glide drawn with Flutter when the game engine is not available: the
/// same painters as the engine scene, Pip as a [PipAvatar] riding the leaf,
/// and taps straight to the game. The screen's ticker advances the game.
class LeafGlideFallback extends StatelessWidget {
  const LeafGlideFallback({
    super.key,
    required this.game,
    required this.pointsLabel,
  });

  final LeafGlideGame game;

  /// Writes the points of a gap or a dew drop ("+1").
  final String Function(int points) pointsLabel;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final padding = MediaQuery.paddingOf(context);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => game.tap(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final view = GlideView(
            constraints.biggest,
            devicePixelRatio: dpr,
            topInset: padding.top,
            bottomInset: padding.bottom,
            config: game.config,
          );
          final scene = Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _BackPainter(game, view, reduceMotion)),
              ValueListenableBuilder<int>(
                valueListenable: game.frame,
                builder: (context, _, _) =>
                    _pip(view, reduceMotion: reduceMotion),
              ),
              CustomPaint(
                painter: _FrontPainter(game, view, reduceMotion, pointsLabel),
              ),
            ],
          );
          return ValueListenableBuilder<int>(
            valueListenable: game.frame,
            builder: (context, _, child) => Transform.translate(
              offset: game.shake(reduceMotion: reduceMotion),
              child: child,
            ),
            child: scene,
          );
        },
      ),
    );
  }

  Widget _pip(GlideView view, {required bool reduceMotion}) {
    final sim = game.sim;
    final rect = view.pipRect(sim);
    final pivot = view.leafCentre(sim);
    final (sx, sy) = game.pipScale;
    // Blinks while collisions are off after a hit (dims with less motion).
    var opacity = 1.0;
    if (game.blinking) {
      opacity = reduceMotion ? 0.6 : ((sim.clock * 8).floor().isOdd ? 0 : 1);
    }
    return Stack(
      children: [
        Positioned.fromRect(
          rect: rect,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: sim.tilt,
              origin: pivot - rect.center,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(sx, sy, 1),
                child: PipAvatar.me(
                  expression: game.expression,
                  size: view.pipSize,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BackPainter extends CustomPainter {
  _BackPainter(this.game, this.view, this.reduceMotion)
    : super(repaint: game.frame);

  final LeafGlideGame game;
  final GlideView view;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) =>
      GlidePainter.paintBack(canvas, view, game, reduceMotion: reduceMotion);

  @override
  bool shouldRepaint(_BackPainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.view.size != view.size ||
      oldDelegate.view.ceilingY != view.ceilingY ||
      oldDelegate.reduceMotion != reduceMotion;
}

class _FrontPainter extends CustomPainter {
  _FrontPainter(this.game, this.view, this.reduceMotion, this.pointsLabel)
    : super(repaint: game.frame);

  final LeafGlideGame game;
  final GlideView view;
  final bool reduceMotion;
  final String Function(int points) pointsLabel;

  @override
  void paint(Canvas canvas, Size size) => GlidePainter.paintFront(
    canvas,
    view,
    game,
    pointsLabel: pointsLabel,
    reduceMotion: reduceMotion,
  );

  @override
  bool shouldRepaint(_FrontPainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.view.size != view.size ||
      oldDelegate.view.ceilingY != view.ceilingY ||
      oldDelegate.reduceMotion != reduceMotion ||
      oldDelegate.pointsLabel != pointsLabel;
}
