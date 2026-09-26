import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_solo/core/game/pip_renderable.dart';

/// A 2×1 image: red on the left, blue on the right.
Future<ui.Image> _redBlue() async {
  final pixels = Uint8List.fromList([255, 0, 0, 255, 0, 0, 255, 255]);
  final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: 2,
    height: 1,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  return (await codec.getNextFrame()).image;
}

/// Renders [renderable] into a [width]×[height] picture (world origin at the
/// top-left) and returns its RGBA bytes.
Future<ByteData> _draw(
  PixelRenderable renderable, {
  int width = 20,
  int height = 10,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  renderable.render(canvas, ui.Size(width.toDouble(), height.toDouble()));
  final image = await recorder.endRecording().toImage(width, height);
  return (await image.toByteData())!;
}

List<int> _pixel(ByteData bytes, int x, int y, {int width = 20}) {
  final i = (y * width + x) * 4;
  return [for (var c = 0; c < 4; c++) bytes.getUint8(i + c)];
}

void main() {
  late ui.Image image;
  setUpAll(() async => image = await _redBlue());

  test('draws crisp, nearest-neighbour pixels', () async {
    final sprite = PixelRenderable(
      image: image,
      size: 20,
      position: jge.Vector3(10, 5, 0),
    );
    expect(sprite.height, 10);
    final bytes = await _draw(sprite);
    // No blending at the seam between the two source pixels.
    expect(_pixel(bytes, 9, 5), [255, 0, 0, 255]);
    expect(_pixel(bytes, 10, 5), [0, 0, 255, 255]);
    expect(_pixel(bytes, 0, 0), [255, 0, 0, 255]);
  });

  test('flips, squashes and fades through the paint', () async {
    final sprite =
        PixelRenderable(image: image, size: 20, position: jge.Vector3(10, 5, 0))
          ..flipX = true
          ..opacity = 0.5;
    final flipped = await _draw(sprite);
    expect(_pixel(flipped, 2, 5)[2], greaterThan(100)); // Blue now left.
    expect(_pixel(flipped, 2, 5)[3], closeTo(128, 2)); // Half transparent.

    sprite
      ..flipX = false
      ..opacity = 1
      ..scaleX = 0.5;
    final squashed = await _draw(sprite);
    expect(_pixel(squashed, 2, 5)[3], 0); // Outside the narrower sprite.
    expect(_pixel(squashed, 7, 5), [255, 0, 0, 255]);
    expect(_pixel(squashed, 12, 5), [0, 0, 255, 255]);
  });

  test('bounds follow size, scale and rotation', () {
    final sprite = PixelRenderable(
      image: image,
      size: 32,
      position: jge.Vector3(100, 50, 0),
    )..scaleY = 2;
    expect(sprite.getBounds(), const ui.Rect.fromLTWH(84, 34, 32, 32));

    sprite.scale.setValues(2, 2, 2);
    expect(sprite.getBounds()!.width, 64);

    sprite.rotation = 0.5;
    final bounds = sprite.getBounds()!;
    expect(bounds.center.dx, closeTo(100, 1e-9));
    expect(bounds.center.dy, closeTo(50, 1e-9));
    expect(bounds.width, greaterThan(64));

    // A sprite-sheet frame keeps the frame's aspect ratio.
    sprite.source = const ui.Rect.fromLTWH(0, 0, 1, 1);
    expect(sprite.height, 32);
  });

  test('invisible sprites draw nothing', () async {
    final sprite = PixelRenderable(
      image: image,
      size: 20,
      position: jge.Vector3(10, 5, 0),
    )..opacity = 0;
    final bytes = await _draw(sprite);
    expect(_pixel(bytes, 5, 5)[3], 0);
  });
}
