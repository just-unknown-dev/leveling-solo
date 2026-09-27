import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/grove/art/grove_art.dart';
import 'package:leveling_solo/features/grove/pip/grove_pip_bubble.dart';
import 'package:leveling_solo/features/grove/pip/grove_pip_layer.dart';
import 'package:leveling_solo/features/grove/widgets/grove_fallback.dart';

import '../../support/app_harness.dart';

/// The app's real fonts, so the hotspot pills have their real widths (the
/// test font is about twice as wide).
Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final file in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await family('DMSans', [
    for (final w in [400, 500, 600, 700]) 'assets/fonts/DMSans-$w.ttf',
  ]);
  await family('SpaceGrotesk', [
    for (final w in [500, 600, 700]) 'assets/fonts/SpaceGrotesk-$w.ttf',
  ]);
}

const _hotspots = [
  'Pip Hop',
  'Breathe',
  'Weekly Boss',
  'Firefly Catch',
  'Leaf Glide',
  'Lantern Echo',
];

/// Grid areas the game hotspots must not cover.
final _keepClear = {
  'Pip': Rect.fromLTRB(
    GroveArt.pipFeet.dx - GroveArt.pipSize / 2,
    GroveArt.pipFeet.dy - GroveArt.pipSize,
    GroveArt.pipFeet.dx + GroveArt.pipSize / 2,
    GroveArt.pipFeet.dy,
  ),
  'pond': const Rect.fromLTRB(10, 170, 80, 202),
  'tree': const Rect.fromLTRB(126, 86, 170, 152),
  'trunk': const Rect.fromLTRB(148, 118, 154, 152),
  'board': const Rect.fromLTRB(102, 132, 134, 166),
  'moon': const Rect.fromLTRB(130, 16, 144, 30),
};

void main() {
  setUpAll(_loadFonts);
  setUp(AppHarness.create);
  tearDown(AppHarness.reset);

  for (final width in [360.0, 412.0]) {
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      for (final text in [1.0, 1.3]) {
        testWidgets('Firefly Catch sits on the meadow, Leaf Glide by the '
            'tree and Lantern Echo in the sky at $width ${mode.name} text '
            '$text', (tester) async {
          tester.view
            ..physicalSize = Size(width * 3, 2400)
            ..devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = text;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpApp(tester, location: Routes.grove, themeMode: mode);

          final scene = tester.getRect(find.byType(GroveFallback));
          final pills = {
            for (final label in _hotspots)
              label: tester.getRect(
                find.ancestor(
                  of: find.text(label),
                  matching: find.byType(InkWell),
                ),
              ),
          };
          for (final MapEntry(key: name, value: rect) in pills.entries) {
            for (final other in pills.entries) {
              if (other.key.compareTo(name) <= 0) continue;
              expect(
                rect.overlaps(other.value),
                isFalse,
                reason: '$name / ${other.key}',
              );
            }
          }

          // It stays off Pip, the pond, the tree and the board.
          final k = scene.width / GroveArt.width;
          Rect onScreen(Rect grid) => Rect.fromLTRB(
            scene.left + grid.left * k,
            scene.top + grid.top * k,
            scene.left + grid.right * k,
            scene.top + grid.bottom * k,
          );
          for (final game in ['Firefly Catch', 'Leaf Glide', 'Lantern Echo']) {
            for (final MapEntry(key: name, value: grid) in _keepClear.entries) {
              expect(
                pills[game]!.overlaps(onScreen(grid)),
                isFalse,
                reason: '$game covers the $name',
              );
            }
          }
          // Firefly Catch: on the meadow, below the notice board.
          final firefly = pills['Firefly Catch']!;
          expect(firefly.top, greaterThan(onScreen(_keepClear['board']!).top));
          // Leaf Glide: in the sky over the tree's crown, under the moon.
          final glide = pills['Leaf Glide']!;
          final tree = onScreen(_keepClear['tree']!);
          expect(glide.bottom, lessThan(tree.top));
          expect(glide.top, greaterThan(onScreen(_keepClear['moon']!).bottom));
          expect(glide.right, greaterThan(tree.left));
          expect(glide.center.dx, greaterThan(scene.center.dx));
          // Lantern Echo: high in the sky on the left, above Pip's head.
          final lantern = pills['Lantern Echo']!;
          expect(lantern.bottom, lessThan(onScreen(_keepClear['Pip']!).top));
          expect(lantern.center.dx, lessThan(scene.center.dx));
          for (final pill in pills.values) {
            expect(scene.inflate(0.5).contains(pill.topLeft), isTrue);
            expect(scene.inflate(0.5).contains(pill.bottomRight), isTrue);
          }

          // The Shop is a 44 px button in the header, next to the motes,
          // and the header's label stays whole.
          expect(find.text('Shop'), findsNothing);
          final shop = find.byTooltip('Shop');
          expect(shop, findsOneWidget);
          expect(tester.getSize(shop), const Size(44, 44));
          expect(tester.getRect(shop).bottom, lessThan(scene.top));
          final motes = find.bySemanticsLabel('0 motes');
          expect(
            tester.getRect(motes).right,
            lessThanOrEqualTo(tester.getRect(shop).left),
          );
          expect(
            tester
                .renderObject<RenderParagraph>(
                  find.descendant(
                    of: find.text('PIP’S GROVE'),
                    matching: find.byType(RichText),
                  ),
                )
                .didExceedMaxLines,
            isFalse,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final width in [360.0, 412.0]) {
    for (final text in [1.0, 1.3]) {
      testWidgets('Pip’s speech bubble keeps clear of the game buttons '
          'at $width text $text', (tester) async {
        tester.view
          ..physicalSize = Size(width * 3, 2400)
          ..devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(tester, location: Routes.grove);

        await tester.tapAt(tester.getCenter(find.byKey(GrovePipLayer.pipKey)));
        await tester.pump(const Duration(milliseconds: 300));
        final bubble = tester.getRect(
          find
              .descendant(
                of: find.byType(GrovePipBubble),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        for (final label in _hotspots) {
          final pill = tester.getRect(
            find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
          );
          expect(bubble.overlaps(pill), isFalse, reason: 'covers $label');
        }
        // Let the bubble fade so no frame is left pending.
        for (var i = 0; i < 50; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      });
    }
  }
}
