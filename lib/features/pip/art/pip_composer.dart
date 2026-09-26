import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:leveling_core/leveling_core.dart';

import 'pip_art.dart';
import 'pip_image_cache.dart';
import 'pip_palette.dart';

/// Turns a [PipSpriteKey] into Pip's 16×16 grid and RGBA pixels.
abstract final class PipComposer {
  /// The composed grid for [key]: the form and marks come from the level,
  /// the sash colour from [PipSpriteKey.sashArea].
  static PipGrid grid(PipSpriteKey key) => PipArt.forLook(
    PipLook.forLevel(key.level),
    expression: key.expression,
    accessories: key.accessories,
  );

  /// The colour of every cell of [key]'s grid, row by row (null =
  /// transparent).
  static List<Color?> colors(PipSpriteKey key) {
    final look = PipLook.forLevel(key.level);
    final grid = PipArt.forLook(
      look,
      expression: key.expression,
      accessories: key.accessories,
    );
    final palette = PipPalette.of(night: key.night);
    return [
      for (var y = 0; y < PipArt.size; y++)
        for (var x = 0; x < PipArt.size; x++)
          palette.colorOf(
            grid.at(x, y),
            form: look.form,
            sashArea: key.sashArea,
            goldRim: grid.goldRim,
          ),
    ];
  }

  /// Premultiplied RGBA bytes, 16×16, for `decodeImageFromPixels` with
  /// `PixelFormat.rgba8888` (which expects premultiplied alpha).
  static Uint8List pixels(PipSpriteKey key) {
    final cells = colors(key);
    final bytes = Uint8List(cells.length * 4);
    for (var i = 0; i < cells.length; i++) {
      final color = cells[i];
      if (color == null) continue;
      final a = color.a;
      bytes[i * 4] = _channel(color.r * a);
      bytes[i * 4 + 1] = _channel(color.g * a);
      bytes[i * 4 + 2] = _channel(color.b * a);
      bytes[i * 4 + 3] = _channel(a);
    }
    return bytes;
  }

  static int _channel(double value) => (value * 255).round().clamp(0, 255);
}
