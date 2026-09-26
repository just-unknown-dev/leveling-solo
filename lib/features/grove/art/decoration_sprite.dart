import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:leveling_core/leveling_core.dart';

import 'decoration_art.dart';
import 'pixel_art.dart';

/// A grove decoration's pixel art, drawn crisp at [size] logical pixels (used
/// by the grove scene's fallback and by shop previews).
///
/// The art is scaled by a whole number of device pixels per grid pixel and
/// centred in the [size] square. Accessories (not decorations) draw nothing.
class DecorationSprite extends StatelessWidget {
  const DecorationSprite({super.key, required this.item, this.size = 64});

  final ShopItemId item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final art = DecorationArt.of(item);
    if (art == null) return SizedBox.square(dimension: size);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _DecorationPainter(art, dpr),
      ),
    );
  }
}

class _DecorationPainter extends CustomPainter {
  const _DecorationPainter(this.art, this.devicePixelRatio);

  final PixelArt art;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = math.min(size.width / art.width, size.height / art.height);
    final scale = crispScale(fit, devicePixelRatio);
    final w = art.width * scale;
    final h = art.height * scale;
    // Snap the origin to device pixels too.
    double snap(double v) =>
        (v * devicePixelRatio).roundToDouble() / devicePixelRatio;
    final origin = Offset(
      snap((size.width - w) / 2),
      snap((size.height - h) / 2),
    );
    art.paint(canvas, origin: origin, scale: scale);
  }

  @override
  bool shouldRepaint(_DecorationPainter oldDelegate) =>
      oldDelegate.art != art ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
