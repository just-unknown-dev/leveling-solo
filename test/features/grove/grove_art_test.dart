import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine/just_game_engine.dart' as jge;
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/game/game_scene.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/pip_renderable.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/features/grove/art/decoration_art.dart';
import 'package:leveling_solo/features/grove/art/decoration_sprite.dart';
import 'package:leveling_solo/features/grove/art/grove_art.dart';
import 'package:leveling_solo/features/grove/art/pixel_art.dart';
import 'package:leveling_solo/features/grove/pip/pip_walker.dart';
import 'package:leveling_solo/features/grove/scene/grove_scene.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';

const _decorations = [
  ShopItemId.lanternPost,
  ShopItemId.flowerBed,
  ShopItemId.bench,
  ShopItemId.stonePath,
  ShopItemId.starMobile,
  ShopItemId.koi,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('pixel art', () {
    test('rows become runs of one colour', () {
      const red = Color(0xFFFF0000);
      const blue = Color(0xFF0000FF);
      final art = PixelArt.fromRows(
        const ['RR.B', '.RRR'],
        const {'R': red, 'B': blue},
      );
      expect(art.width, 4);
      expect(art.height, 2);
      expect(art.rects, hasLength(3));
      final bytes = art.rgba();
      expect(bytes.sublist(0, 4), [255, 0, 0, 255]);
      expect(bytes.sublist(8, 12), [0, 0, 0, 0]);
      expect(bytes.sublist(12, 16), [0, 0, 255, 255]);
    });

    test('crisp scales land on whole device pixels', () {
      expect(crispScale(1.62, 3), closeTo(4 / 3, 1e-9));
      expect(crispScale(2, 2), 2);
      expect(crispScale(0.1, 2), 0.5, reason: 'at least one device pixel');
    });

    test('images are one pixel per grid pixel', () async {
      final image = await DecorationArt.bench.toImage();
      expect(image.width, DecorationArt.bench.width);
      expect(image.height, DecorationArt.bench.height);
    });
  });

  group('grove art', () {
    test('every decoration has art that fits its slot inside the grove', () {
      final grove = Offset.zero & GroveArt.size;
      for (final item in _decorations) {
        final art = DecorationArt.of(item);
        expect(art, isNotNull, reason: item.name);
        expect(art!.rects, isNotEmpty);
        final rect = GroveArt.decorationRect(item)!;
        expect(grove.contains(rect.topLeft), isTrue, reason: item.name);
        expect(
          rect.right <= GroveArt.width && rect.bottom <= GroveArt.height,
          isTrue,
          reason: item.name,
        );
        expect(DecorationArt.drawOrder, contains(item));
      }
      // Accessories are not grove art.
      expect(DecorationArt.of(ShopItemId.cape), isNull);
      expect(GroveArt.decorationRect(ShopItemId.bell), isNull);
    });

    test('decorations do not overlap each other or Pip', () {
      final pip = Rect.fromLTWH(
        GroveArt.pipFeet.dx - GroveArt.pipSize / 2,
        GroveArt.pipFeet.dy - GroveArt.pipSize,
        GroveArt.pipSize,
        GroveArt.pipSize,
      );
      final rects = {
        for (final item in _decorations) item: GroveArt.decorationRect(item)!,
      };
      for (final a in _decorations) {
        expect(rects[a]!.overlaps(pip), isFalse, reason: a.name);
        for (final b in _decorations) {
          if (a.index >= b.index) continue;
          expect(
            rects[a]!.overlaps(rects[b]!),
            isFalse,
            reason: '${a.name} / ${b.name}',
          );
        }
      }
    });

    test('the background covers the whole grid in both palettes', () {
      for (final palette in [
        GrovePalette.nightPalette,
        GrovePalette.dayPalette,
      ]) {
        final art = GroveArt.background(palette);
        expect(art.width, GroveArt.width);
        expect(art.height, GroveArt.height);
        final bytes = art.rgba();
        for (var i = 3; i < bytes.length; i += 4) {
          if (bytes[i] != 255) fail('transparent pixel at ${i ~/ 4}');
        }
      }
    });

    test('hotspots sit in the grove; Firefly Catch is on the meadow', () {
      final grove = Offset.zero & GroveArt.size;
      for (final spot in GroveHotspot.values) {
        expect(grove.contains(GroveArt.hotspotAnchor(spot)), isTrue);
      }
      // A 44 px pill about 140 px wide at the mockup's 2x scale.
      final anchor = GroveArt.hotspotAnchor(GroveHotspot.firefly);
      final pill = anchor & const Size(70, 22);
      expect(anchor.dy, greaterThan(152), reason: 'below the horizon');
      expect(pill.bottom, lessThanOrEqualTo(GroveArt.height));
      final pip = Rect.fromLTWH(
        GroveArt.pipFeet.dx - GroveArt.pipSize / 2,
        GroveArt.pipFeet.dy - GroveArt.pipSize,
        GroveArt.pipSize,
        GroveArt.pipSize,
      );
      final keepClear = <String, Rect>{
        'Pip': pip,
        'pond': const Rect.fromLTRB(10, 170, 80, 202),
        'tree': const Rect.fromLTRB(126, 86, 170, 152),
        'board': const Rect.fromLTRB(102, 132, 134, 166),
        'bench': GroveArt.decorationRect(ShopItemId.bench)!,
        'flower bed': GroveArt.decorationRect(ShopItemId.flowerBed)!,
      };
      for (final MapEntry(key: name, value: rect) in keepClear.entries) {
        expect(pill.overlaps(rect), isFalse, reason: name);
      }
      // Fireflies float around it on the meadow, not behind it.
      expect(
        GroveArt.fireflyHomes.where((home) => home.dy > 152),
        hasLength(greaterThanOrEqualTo(3)),
      );
      for (final home in GroveArt.fireflyHomes) {
        expect(pill.inflate(-2).contains(home), isFalse, reason: '$home');
      }

      // Leaf Glide floats in the sky over the tree's crown, under the moon.
      final glide =
          GroveArt.hotspotAnchor(GroveHotspot.glide) & const Size(70, 22);
      final sky = <String, Rect>{
        'Pip': pip,
        'tree': const Rect.fromLTRB(126, 86, 170, 152),
        'board': const Rect.fromLTRB(102, 132, 134, 166),
        'moon': const Rect.fromLTRB(130, 16, 144, 30),
        'Breathe':
            GroveArt.hotspotAnchor(GroveHotspot.breathe) & const Size(60, 22),
      };
      for (final MapEntry(key: name, value: rect) in sky.entries) {
        expect(glide.overlaps(rect), isFalse, reason: 'Leaf Glide / $name');
      }
      expect(glide.bottom, lessThan(86), reason: 'above the crown');
      expect(glide.right, greaterThan(126), reason: 'over the tree');

      // Lantern Echo hangs high in the sky on the left: a pill about 160 px
      // wide at the mockup's 2x scale.
      final lantern =
          GroveArt.hotspotAnchor(GroveHotspot.lantern) & const Size(80, 22);
      final high = <String, Rect>{
        ...sky,
        'Leaf Glide': glide,
        'pond': const Rect.fromLTRB(10, 170, 80, 202),
      };
      for (final MapEntry(key: name, value: rect) in high.entries) {
        expect(lantern.overlaps(rect), isFalse, reason: 'Lantern Echo / $name');
      }
      expect(lantern.bottom, lessThan(pip.top), reason: 'above Pip');
      expect(lantern.left, lessThan(GroveArt.width / 2), reason: 'on the left');
    });

    test('motion stays still with reduced motion', () {
      for (final t in [0.0, 1.3, 7.7]) {
        expect(GroveArt.pipSquash(t, reduceMotion: true), (1.0, 1.0));
        expect(
          GroveArt.fireflyAt(2, t, reduceMotion: true),
          GroveArt.fireflyHomes[2],
        );
        expect(GroveArt.koiDrift(t, reduceMotion: true), 0);
      }
      expect(GroveArt.pipSquash(0.7), isNot((1.0, 1.0)));
    });
  });

  group('DecorationSprite', () {
    testWidgets('paints each decoration crisp inside its box', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: [
              for (final item in [..._decorations, ShopItemId.cape])
                DecorationSprite(item: item, size: 48),
            ],
          ),
        ),
      );
      expect(find.byType(DecorationSprite), findsNWidgets(7));
      for (final element in find.byType(DecorationSprite).evaluate()) {
        expect(element.size, const Size(48, 48));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('grove scene', () {
    setUp(jge.Engine.resetInstance);

    test('enters with decorations, animates and exits cleanly', () async {
      final engine = jge.Engine();
      expect(await engine.initialize(), isTrue);
      engine.start();
      final ctx = SceneContext(
        engine: engine,
        viewport: const Size(350, 470),
        pipImages: PipImageCache(),
        sfx: SfxService(),
        haptics: HapticsService(),
        reduceMotion: false,
      );
      final scene = GroveScene(
        pip: const PipSpriteKey(level: 12, expression: PipExpression.happy),
        decorations: const [ShopItemId.koi, ShopItemId.bench],
        night: true,
      );
      expect(scene.worldSize, GroveArt.size);
      final before = engine.rendering.renderableCount;

      await scene.enter(ctx);
      expect(scene.isBuilt, isTrue);
      // Background, sky layer, 2 decorations, Pip, fireflies.
      expect(scene.renderableCount, 6);
      expect(engine.rendering.renderableCount, before + 6);

      final pip = engine.rendering.renderables
          .whereType<PixelRenderable>()
          .firstWhere((r) => r.layer == 3);
      final positions = <double>{};
      for (var i = 0; i < 120; i++) {
        scene.update(1 / 60);
        engine.systemManager.runUpdateCycle(1 / 60);
        positions.add(pip.scaleY);
      }
      expect(positions.length, greaterThan(1), reason: 'Pip breathes');
      final recorder = ui.PictureRecorder();
      engine.rendering.render(Canvas(recorder), const Size(350, 470));
      recorder.endRecording().dispose();

      await scene.setDecorations(const [ShopItemId.lanternPost]);
      expect(scene.renderableCount, 5);
      expect(scene.decorations, [ShopItemId.lanternPost]);

      await scene.setPip(const PipSpriteKey(level: 30));

      scene.exit();
      expect(scene.isBuilt, isFalse);
      expect(engine.rendering.renderableCount, before);

      await scene.enter(ctx);
      expect(scene.renderableCount, 5);
      scene.exit();
      engine.stop();
    });

    test('draws Pip where a shared walker says, without running it', () async {
      final engine = jge.Engine();
      expect(await engine.initialize(), isTrue);
      final ctx = SceneContext(
        engine: engine,
        viewport: const Size(350, 470),
        pipImages: PipImageCache(),
        sfx: SfxService(),
        haptics: HapticsService(),
        reduceMotion: false,
      );
      final walker = PipWalker(seed: 1);
      final scene = GroveScene(
        pip: const PipSpriteKey(level: 5),
        decorations: const [],
        night: true,
        walker: walker,
      );
      expect(scene.walker, same(walker));
      await scene.enter(ctx);
      // Background, sky layer, Pip, fireflies (hearts and Z's share their
      // layer).
      expect(scene.renderableCount, 4);
      final pip = engine.rendering.renderables
          .whereType<PixelRenderable>()
          .firstWhere((r) => r.layer == 3);
      final happy = pip.image;

      walker.tapPip(const GroveTalkFacts(hour: 9));
      scene.update(1 / 60);
      expect(walker.expression, PipExpression.cheer);
      expect(pip.image, isNot(same(happy)), reason: 'a new face');

      final time = walker.time;
      scene.update(0.5);
      expect(walker.time, time, reason: 'the screen runs a shared walker');

      expect(walker.tapGround(const GridPoint(30, 160)), isTrue);
      walker.advance(2);
      scene.update(1 / 60);
      expect(pip.flipX, isTrue, reason: 'walking left');
      expect(pip.position.x, walker.drawX - GroveArt.width / 2);
      expect(
        pip.position.y,
        closeTo(walker.drawY - walker.lift - GroveArt.height / 2 - 24, 1.5),
      );

      walker.pet();
      final recorder = ui.PictureRecorder();
      engine.rendering.render(Canvas(recorder), const Size(350, 470));
      recorder.endRecording().dispose();
      expect(scene.renderableCount, 4);

      scene.exit();
      expect(engine.rendering.renderableCount, 0);
    });

    test('exiting while entering leaves nothing behind', () async {
      final engine = jge.Engine();
      expect(await engine.initialize(), isTrue);
      final ctx = SceneContext(
        engine: engine,
        viewport: const Size(175, 235),
        pipImages: PipImageCache(),
        sfx: SfxService(),
        haptics: HapticsService(),
        reduceMotion: true,
      );
      final scene = GroveScene(
        pip: const PipSpriteKey(level: 1),
        decorations: _decorations,
        night: false,
      );
      final before = engine.rendering.renderableCount;
      final entering = scene.enter(ctx);
      scene.exit();
      await entering;
      expect(engine.rendering.renderableCount, before);
      expect(scene.isBuilt, isFalse);
    });
  });
}
