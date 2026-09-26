import 'package:flutter/material.dart';

import '../../pip/ui/pip_avatar.dart';
import 'firefly_game.dart';
import 'firefly_painter.dart';

/// Firefly Catch drawn with Flutter when the game engine is not available:
/// the same painters as the engine scene, Pip as a [PipAvatar], and pointer
/// input straight to the game. The screen's ticker advances the game.
class FireflyFallback extends StatelessWidget {
  const FireflyFallback({
    super.key,
    required this.game,
    required this.pointsLabel,
  });

  final FireflyGame game;

  /// Writes a catch's points ("+1").
  final String Function(int points) pointsLabel;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, constraints) {
        final view = FireflyView(
          constraints.biggest,
          devicePixelRatio: dpr,
          topInset: topInset,
          config: game.config,
        );
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => game.pointerDown(
            e.pointer,
            view.worldX(e.localPosition.dx),
            rightHalf: e.localPosition.dx >= view.size.width / 2,
          ),
          onPointerMove: (e) =>
              game.pointerMove(e.pointer, view.worldX(e.localPosition.dx)),
          onPointerUp: (e) => game.pointerUp(e.pointer),
          onPointerCancel: (e) => game.pointerCancel(e.pointer),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _BackPainter(game, view, reduceMotion)),
              ValueListenableBuilder<int>(
                valueListenable: game.frame,
                builder: (context, _, _) {
                  final rect = view.pipRect(game.sim.pipX);
                  return Stack(
                    children: [
                      Positioned.fromRect(
                        rect: rect,
                        child: PipAvatar.me(
                          expression: game.expression,
                          size: view.pipSize,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ],
                  );
                },
              ),
              CustomPaint(
                painter: _FrontPainter(game, view, reduceMotion, pointsLabel),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BackPainter extends CustomPainter {
  _BackPainter(this.game, this.view, this.reduceMotion)
    : super(repaint: game.frame);

  final FireflyGame game;
  final FireflyView view;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) =>
      FireflyPainter.paintBack(canvas, view, game, reduceMotion: reduceMotion);

  @override
  bool shouldRepaint(_BackPainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.view.size != view.size ||
      oldDelegate.view.spawnY != view.spawnY ||
      oldDelegate.reduceMotion != reduceMotion;
}

class _FrontPainter extends CustomPainter {
  _FrontPainter(this.game, this.view, this.reduceMotion, this.pointsLabel)
    : super(repaint: game.frame);

  final FireflyGame game;
  final FireflyView view;
  final bool reduceMotion;
  final String Function(int points) pointsLabel;

  @override
  void paint(Canvas canvas, Size size) => FireflyPainter.paintFront(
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
      oldDelegate.view.spawnY != view.spawnY ||
      oldDelegate.reduceMotion != reduceMotion ||
      oldDelegate.pointsLabel != pointsLabel;
}
