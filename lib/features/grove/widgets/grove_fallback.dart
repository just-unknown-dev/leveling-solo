import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../pip/ui/pip_avatar.dart';
import '../art/decoration_art.dart';
import '../art/grove_art.dart';
import '../art/pip_fx_art.dart';
import '../pip/grove_pip.dart';

/// Pip's grove drawn with Flutter when the game engine is not available:
/// the same pixel scene, stars, glow, fireflies and decorations as the
/// engine scene, with Pip strolling on the grass as [pip]'s walker says
/// (with its hearts and Z's).
///
/// Fills its box; the box should be [GroveArt.size] times a crisp scale.
class GroveFallback extends StatefulWidget {
  const GroveFallback({
    super.key,
    required this.night,
    required this.decorations,
    required this.pip,
  });

  final bool night;

  /// Owned, visible decorations.
  final List<ShopItemId> decorations;

  /// Pip in the grove (shared with the engine scene).
  final GrovePip pip;

  @override
  State<GroveFallback> createState() => _GroveFallbackState();
}

class _GroveFallbackState extends State<GroveFallback>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  bool _reduceMotion = false;

  /// Pip's sprite per expression and size, kept so the per-frame rebuilds
  /// reuse the same widget.
  final Map<(PipExpression, double), Widget> _avatars = {};

  Widget _avatar(PipExpression expression, double size) =>
      _avatars[(expression, size)] ??= PipAvatar.me(
        expression: expression,
        size: size,
        excludeFromSemantics: true,
      );

  void _tick(Duration elapsed) =>
      _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = GrovePalette.of(night: widget.night);
    final pip = widget.pip;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final scale = size.width / GroveArt.width;
        final side = GroveArt.pipSize * scale;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _GroveBackPainter(
                palette: palette,
                decorations: widget.decorations,
                time: _time,
                reduceMotion: _reduceMotion,
              ),
            ),
            ListenableBuilder(
              listenable: pip,
              builder: (context, _) {
                final walker = pip.walker;
                final (sx, sy) = walker.squash;
                final feet = Offset(walker.drawX, walker.drawY - walker.lift);
                return Positioned(
                  left: (feet.dx - GroveArt.pipSize / 2) * scale,
                  top: (feet.dy - GroveArt.pipSize) * scale,
                  width: side,
                  height: side,
                  child: Transform.rotate(
                    angle: walker.tilt,
                    child: Transform(
                      alignment: Alignment.bottomCenter,
                      transform: Matrix4.diagonal3Values(
                        walker.facing < 0 ? -sx : sx,
                        sy,
                        1,
                      ),
                      child: _avatar(walker.expression, side),
                    ),
                  ),
                );
              },
            ),
            CustomPaint(
              painter: _GroveFrontPainter(
                palette: palette,
                time: _time,
                pip: pip,
                reduceMotion: _reduceMotion,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GroveBackPainter extends CustomPainter {
  _GroveBackPainter({
    required this.palette,
    required this.decorations,
    required this.time,
    required this.reduceMotion,
  }) : super(repaint: time);

  final GrovePalette palette;
  final List<ShopItemId> decorations;
  final ValueListenable<double> time;
  final bool reduceMotion;

  static final Map<bool, ui.Picture> _backgrounds = {};

  static ui.Picture _background(GrovePalette palette) =>
      _backgrounds[palette.night] ??= () {
        final recorder = ui.PictureRecorder();
        GroveArt.background(palette).paint(Canvas(recorder));
        return recorder.endRecording();
      }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / GroveArt.width)
      ..drawPicture(_background(palette));
    GroveArt.paintStars(canvas, palette, t, reduceMotion: reduceMotion);
    GroveArt.paintGlow(
      canvas,
      palette,
      t,
      lantern: decorations.contains(ShopItemId.lanternPost),
      reduceMotion: reduceMotion,
    );
    for (final item in DecorationArt.drawOrder) {
      if (!decorations.contains(item)) continue;
      final art = DecorationArt.of(item);
      final slot = GroveArt.slotOf(item);
      if (art == null || slot == null) continue;
      var origin = GroveArt.decorationOrigin(slot);
      if (item == ShopItemId.koi) {
        origin += Offset(GroveArt.koiDrift(t, reduceMotion: reduceMotion), 0);
      }
      art.paint(canvas, origin: origin);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroveBackPainter oldDelegate) =>
      oldDelegate.palette != palette ||
      !listEquals(oldDelegate.decorations, decorations) ||
      oldDelegate.time != time ||
      oldDelegate.reduceMotion != reduceMotion;
}

class _GroveFrontPainter extends CustomPainter {
  _GroveFrontPainter({
    required this.palette,
    required this.time,
    required this.pip,
    required this.reduceMotion,
  }) : super(repaint: Listenable.merge([time, pip]));

  final GrovePalette palette;
  final ValueListenable<double> time;

  /// Hearts and Z's floating up from Pip.
  final GrovePip pip;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(size.width / GroveArt.width);
    PipFxArt.paint(canvas, palette, pip.walker.particles);
    GroveArt.paintFireflies(
      canvas,
      palette,
      time.value,
      reduceMotion: reduceMotion,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroveFrontPainter oldDelegate) =>
      oldDelegate.palette != palette ||
      oldDelegate.time != time ||
      oldDelegate.pip != pip ||
      oldDelegate.reduceMotion != reduceMotion;
}
