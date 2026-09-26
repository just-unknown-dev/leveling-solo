import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../pip/ui/pip_avatar.dart';
import 'hop_painter.dart';
import 'pip_hop_game.dart';
import 'pip_hop_sim.dart';

/// Pip Hop drawn with Flutter when the game engine is not available: the
/// same painters as the engine scene, Pip as a [PipAvatar], and pointer
/// input straight to the game. The screen's ticker advances the game.
class PipHopFallback extends StatefulWidget {
  const PipHopFallback({super.key, required this.game});

  final PipHopGame game;

  @override
  State<PipHopFallback> createState() => _PipHopFallbackState();
}

class _PipHopFallbackState extends State<PipHopFallback> {
  final Set<int> _pointers = {};

  void _down(PointerDownEvent event) {
    _pointers.add(event.pointer);
    widget.game.press();
  }

  void _up(int pointer) {
    _pointers.remove(pointer);
    if (_pointers.isEmpty) widget.game.release();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerUp: (e) => _up(e.pointer),
      onPointerCancel: (e) => _up(e.pointer),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final view = HopView(constraints.biggest, devicePixelRatio: dpr);
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _HopBackPainter(widget.game, view, reduceMotion),
              ),
              ValueListenableBuilder<int>(
                valueListenable: widget.game.frame,
                builder: (context, _, _) =>
                    _pip(view, reduceMotion: reduceMotion),
              ),
              CustomPaint(
                painter: _HopFrontPainter(widget.game, view, reduceMotion),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pip(HopView view, {required bool reduceMotion}) {
    final game = widget.game;
    final sim = game.sim;
    final water = view.aboveWater;
    final rect = view.pipRect(sim, game.cameraX);
    final blinking =
        sim.phase == HopPhase.respawning &&
        !reduceMotion &&
        (sim.clock * 8).floor().isOdd;
    final (sx, sy) = sim.pipScale;
    return Positioned.fromRect(
      rect: water,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: rect.center.dx - view.pipSize / 2,
              top: rect.bottom - view.pipSize,
              width: view.pipSize,
              height: view.pipSize,
              child: Opacity(
                opacity: blinking ? 0 : 1,
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.diagonal3Values(sx, sy, 1),
                  child: PipAvatar.me(
                    expression: sim.isOver && sim.hearts == 0
                        ? PipExpression.sleepy
                        : PipExpression.happy,
                    size: view.pipSize,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HopBackPainter extends CustomPainter {
  _HopBackPainter(this.game, this.view, this.reduceMotion)
    : super(repaint: game.frame);

  final PipHopGame game;
  final HopView view;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) =>
      HopPainter.paintBack(canvas, view, game, reduceMotion: reduceMotion);

  @override
  bool shouldRepaint(_HopBackPainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.view.size != view.size ||
      oldDelegate.reduceMotion != reduceMotion;
}

class _HopFrontPainter extends CustomPainter {
  _HopFrontPainter(this.game, this.view, this.reduceMotion)
    : super(repaint: game.frame);

  final PipHopGame game;
  final HopView view;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) =>
      HopPainter.paintFront(canvas, view, game, reduceMotion: reduceMotion);

  @override
  bool shouldRepaint(_HopFrontPainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.view.size != view.size ||
      oldDelegate.reduceMotion != reduceMotion;
}
