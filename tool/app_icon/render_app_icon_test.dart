// Renders the app icon masters from the in-app Pip, so the icon always
// matches the character, and writes the Windows icon itself (with every
// size Windows asks for, which flutter_launcher_icons doesn't). Not part
// of the test suite (it lives outside test/); run it after changing Pip's
// art, then regenerate the other platforms' icons:
//
//   flutter test tool/app_icon/render_app_icon_test.dart
//   dart run flutter_launcher_icons
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/pip/ui/pip_avatar.dart';

const double _canvas = 1024;

/// Night theme colours (see AppTokens.night).
const _bg = Color(0xFF0E1216);
const _surface = Color(0xFF182129);
const _mana = Color(0xFF7FC8C0);
const _star = Color(0xFFE6EDF1);

/// What one master holds.
enum _Layer {
  /// Background, stars, glow and Pip: iOS, legacy Android launchers.
  full,

  /// [full] as a rounded square with clear corners: Windows and macOS.
  rounded,

  /// Glow and Pip on clear, inside the adaptive icon's safe zone.
  foreground,

  /// Background and stars: the adaptive icon's back layer.
  background,

  /// Pip in white with its face cut out, where [foreground] has it: the
  /// themed icon Android tints to the wallpaper.
  monochrome,
}

void main() {
  for (final layer in _Layer.values) {
    testWidgets('render ${layer.name}', (tester) async {
      tester.view
        ..physicalSize = const Size.square(_canvas)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Theme(
            data: ThemeData(brightness: Brightness.dark),
            child: Center(
              child: RepaintBoundary(
                key: key,
                child: SizedBox.square(dimension: _canvas, child: _Icon(layer)),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        var image = await boundary.toImage();
        if (layer == _Layer.monochrome) image = await _silhouette(image);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('tool/app_icon/${layer.name}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
        if (layer == _Layer.rounded) {
          File('windows/runner/resources/app_icon.ico')
              .writeAsBytesSync(await _ico(image));
        }
      });
    });
  }
}

class _Icon extends StatelessWidget {
  const _Icon(this.layer);

  final _Layer layer;

  @override
  Widget build(BuildContext context) {
    // Pip's 16×16 grid in whole pixels: 36 px a cell on the full icon, 28 in
    // the adaptive layers, so Pip stays inside their safe zone (the middle
    // 66 of 108 units) under any launcher mask.
    final adaptive = switch (layer) {
      _Layer.foreground || _Layer.monochrome => true,
      _ => false,
    };
    // The rounded icon shrinks into its margin: 30 px a cell.
    final pip = adaptive
        ? 448.0
        : layer == _Layer.rounded
        ? 480.0
        : 576.0;
    final scale = layer == _Layer.rounded ? 0.84 : 1.0;
    final back = switch (layer) {
      _Layer.full || _Layer.rounded || _Layer.background => true,
      _ => false,
    };
    final front = layer != _Layer.background;

    final icon = Stack(
      alignment: Alignment.center,
      children: [
        if (back) ...[
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_surface, _bg],
              ),
            ),
            child: SizedBox.expand(),
          ),
          for (final (x, y, s, a) in _stars)
            Positioned(
              left: (x * scale).roundToDouble(),
              top: (y * scale).roundToDouble(),
              child: SizedBox.square(
                dimension: s,
                child: ColoredBox(color: _star.withValues(alpha: a)),
              ),
            ),
        ],
        if (front && layer != _Layer.monochrome)
          Container(
            width: pip * 1.6,
            height: pip * 1.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _mana.withValues(alpha: 0.26),
                  _mana.withValues(alpha: 0),
                ],
                stops: const [0, 0.7],
              ),
            ),
          ),
        if (front)
          PipAvatar(
            level: 1,
            expression: PipExpression.happy,
            size: pip,
            excludeFromSemantics: true,
          ),
      ],
    );
    if (layer != _Layer.rounded) return icon;
    // Desktop icons sit in a margin, as the platforms' own icons do.
    return Padding(
      padding: const EdgeInsets.all(_canvas * 0.08),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_canvas * 0.84 * 0.225),
        child: icon,
      ),
    );
  }
}

/// [image]'s light pixels in white and the rest clear: Pip's body, sprout
/// and cheeks stay, its outline, eyes and mouth become holes.
Future<ui.Image> _silhouette(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final pixels = data!.buffer.asUint8List();
  for (var i = 0; i < pixels.length; i += 4) {
    final light =
        (0.2126 * pixels[i] + 0.7152 * pixels[i + 1] + 0.0722 * pixels[i + 2]) /
        255;
    final keep = pixels[i + 3] > 128 && light > 0.35;
    pixels
      ..[i] = 255
      ..[i + 1] = 255
      ..[i + 2] = 255
      ..[i + 3] = keep ? 255 : 0;
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    image.width,
    image.height,
    ui.PixelFormat.rgba8888,
    done.complete,
  );
  return done.future;
}

/// The sizes Windows picks from for title bars, the taskbar, Explorer and
/// Start. Without the small ones it shrinks 256 itself, and blurs Pip.
const _icoSizes = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256];

/// [image] shrunk to each of [_icoSizes] and packed as a Windows icon of
/// PNG entries (which Windows reads since Vista).
Future<Uint8List> _ico(ui.Image image) async {
  final source =
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
  final pngs = <Uint8List>[];
  for (final size in _icoSizes) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      image,
      source,
      Offset.zero & Size.square(size.toDouble()),
      // Mipmapped: averages the pixels a big step down drops.
      Paint()..filterQuality = FilterQuality.medium,
    );
    final small = await recorder.endRecording().toImage(size, size);
    final png = await small.toByteData(format: ui.ImageByteFormat.png);
    pngs.add(png!.buffer.asUint8List());
  }

  // ICONDIR, then one ICONDIRENTRY a size, then the PNGs.
  final directory = ByteData(6 + 16 * pngs.length)
    ..setUint16(2, 1, Endian.little) // An icon, not a cursor.
    ..setUint16(4, pngs.length, Endian.little);
  var offset = directory.lengthInBytes;
  for (final (i, size) in _icoSizes.indexed) {
    final entry = 6 + 16 * i;
    directory
      // One byte each, where 0 means 256.
      ..setUint8(entry, size % 256)
      ..setUint8(entry + 1, size % 256)
      ..setUint16(entry + 4, 1, Endian.little) // Colour planes.
      ..setUint16(entry + 6, 32, Endian.little) // Bits a pixel.
      ..setUint32(entry + 8, pngs[i].length, Endian.little)
      ..setUint32(entry + 12, offset, Endian.little);
    offset += pngs[i].length;
  }
  final ico = BytesBuilder(copy: false)..add(directory.buffer.asUint8List());
  pngs.forEach(ico.add);
  return ico.takeBytes();
}

/// Faint pixel stars clear of Pip: left, top, size and opacity.
const _stars = [
  (152.0, 176.0, 16.0, 0.55),
  (832.0, 136.0, 16.0, 0.45),
  (888.0, 408.0, 12.0, 0.35),
  (120.0, 640.0, 12.0, 0.35),
  (232.0, 880.0, 16.0, 0.3),
  (784.0, 864.0, 12.0, 0.3),
];
