import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// One filled rectangle of a [PixelArt], in grid pixels.
@immutable
class PixelRect {
  const PixelRect(this.x, this.y, this.w, this.h, this.color);

  final int x;
  final int y;
  final int w;
  final int h;
  final Color color;
}

/// A small piece of pixel art: filled rectangles on a [width]×[height] grid.
///
/// It paints crisp at any scale (no anti-aliasing) and can be rasterised to a
/// [ui.Image] (one image pixel per grid pixel) for engine renderables, which
/// draw it with nearest-neighbour filtering.
@immutable
class PixelArt {
  const PixelArt({
    required this.width,
    required this.height,
    required this.rects,
  });

  /// Builds art from text rows: each character is one pixel, looked up in
  /// [palette]; characters missing from it (e.g. `.`) are transparent.
  /// Horizontal runs of one colour become one rectangle.
  factory PixelArt.fromRows(List<String> rows, Map<String, Color> palette) {
    final rects = <PixelRect>[];
    var width = 0;
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      if (row.length > width) width = row.length;
      var x = 0;
      while (x < row.length) {
        final color = palette[row[x]];
        if (color == null) {
          x++;
          continue;
        }
        var end = x + 1;
        while (end < row.length && row[end] == row[x]) {
          end++;
        }
        rects.add(PixelRect(x, y, end - x, 1, color));
        x = end;
      }
    }
    return PixelArt(width: width, height: rows.length, rects: rects);
  }

  final int width;
  final int height;
  final List<PixelRect> rects;

  /// Paints the art with its top-left grid pixel at [origin], each grid pixel
  /// [scale] logical pixels wide.
  void paint(
    Canvas canvas, {
    Offset origin = Offset.zero,
    double scale = 1,
    double opacity = 1,
  }) {
    final paint = Paint()..isAntiAlias = false;
    for (final r in rects) {
      paint.color = opacity >= 1
          ? r.color
          : r.color.withValues(alpha: r.color.a * opacity);
      canvas.drawRect(
        Rect.fromLTWH(
          origin.dx + r.x * scale,
          origin.dy + r.y * scale,
          r.w * scale,
          r.h * scale,
        ),
        paint,
      );
    }
  }

  /// RGBA bytes, one pixel per grid pixel, later rectangles on top.
  Uint8List rgba() {
    final bytes = Uint8List(width * height * 4);
    for (final r in rects) {
      final c = r.color;
      final a = (c.a * 255).round();
      if (a == 0) continue;
      final red = (c.r * 255).round();
      final green = (c.g * 255).round();
      final blue = (c.b * 255).round();
      for (var y = r.y; y < r.y + r.h; y++) {
        if (y < 0 || y >= height) continue;
        for (var x = r.x; x < r.x + r.w; x++) {
          if (x < 0 || x >= width) continue;
          final i = (y * width + x) * 4;
          if (a == 255) {
            bytes[i] = red;
            bytes[i + 1] = green;
            bytes[i + 2] = blue;
            bytes[i + 3] = 255;
          } else {
            // Source-over blend on straight (non-premultiplied) alpha.
            final sa = a / 255;
            final da = bytes[i + 3] / 255;
            final outA = sa + da * (1 - sa);
            if (outA <= 0) continue;
            int mix(int s, int d) =>
                ((s * sa + d * da * (1 - sa)) / outA).round().clamp(0, 255);
            bytes[i] = mix(red, bytes[i]);
            bytes[i + 1] = mix(green, bytes[i + 1]);
            bytes[i + 2] = mix(blue, bytes[i + 2]);
            bytes[i + 3] = (outA * 255).round();
          }
        }
      }
    }
    return bytes;
  }

  /// The art as an image (one image pixel per grid pixel).
  Future<ui.Image> toImage() {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba(),
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}

/// The largest scale at most [fit] whose grid pixels land on whole device
/// pixels (so pixel art stays crisp), and never below one device pixel.
double crispScale(double fit, double devicePixelRatio) {
  final dpr = devicePixelRatio <= 0 ? 1.0 : devicePixelRatio;
  final devicePixels = (fit * dpr).floorToDouble();
  return (devicePixels < 1 ? 1.0 : devicePixels) / dpr;
}
