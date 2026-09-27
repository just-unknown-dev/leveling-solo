import 'package:flutter/material.dart';

import '../../pip/ui/pip_avatar.dart';
import 'lantern_game.dart';
import 'lantern_painter.dart';

/// Lantern Echo drawn with Flutter when the game engine is not available:
/// the same painters as the engine scene and Pip as a [PipAvatar]. The
/// lanterns' buttons live in the screen's overlay, and the screen's ticker
/// advances the game.
class LanternEchoFallback extends StatelessWidget {
  const LanternEchoFallback({
    super.key,
    required this.game,
    required this.pointsLabel,
  });

  final LanternEchoGame game;

  /// Writes the points of a completed round ("+1").
  final String Function(int points) pointsLabel;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final padding = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final view = LanternView(
          constraints.biggest,
          devicePixelRatio: dpr,
          topInset: padding.top,
          bottomInset: padding.bottom,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _BackPainter(game, view, reduceMotion)),
            ValueListenableBuilder<int>(
              valueListenable: game.frame,
              builder: (context, _, _) {
                final rect = view.pipRect(
                  hop: game.pipHop(reduceMotion: reduceMotion),
                );
                final (sx, sy) = game.pipScale(reduceMotion: reduceMotion);
                return Stack(
                  children: [
                    Positioned.fromRect(
                      rect: rect,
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
                  ],
                );
              },
            ),
            CustomPaint(
              painter: _FrontPainter(game, view, reduceMotion, pointsLabel),
            ),
          ],
        );
      },
    );
  }
}

class _BackPainter extends CustomPainter {
  _BackPainter(this.game, this.view, this.reduceMotion)
    : super(repaint: game.frame);

  final LanternEchoGame game;
  final LanternView view;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) =>
      LanternPainter.paintBack(canvas, view, game, reduceMotion: reduceMotion);

  @override
  bool shouldRepaint(_BackPainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.view.size != view.size ||
      oldDelegate.view.originY != view.originY ||
      oldDelegate.reduceMotion != reduceMotion;
}

class _FrontPainter extends CustomPainter {
  _FrontPainter(this.game, this.view, this.reduceMotion, this.pointsLabel)
    : super(repaint: game.frame);

  final LanternEchoGame game;
  final LanternView view;
  final bool reduceMotion;
  final String Function(int points) pointsLabel;

  @override
  void paint(Canvas canvas, Size size) => LanternPainter.paintFront(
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
      oldDelegate.view.originY != view.originY ||
      oldDelegate.reduceMotion != reduceMotion ||
      oldDelegate.pointsLabel != pointsLabel;
}
