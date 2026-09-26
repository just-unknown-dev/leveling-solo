import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/router/routes.dart';
import 'package:leveling_solo/features/grove/art/grove_art.dart';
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
  'Shop',
];

void main() {
  setUpAll(_loadFonts);
  setUp(AppHarness.create);
  tearDown(AppHarness.reset);

  for (final width in [360.0, 412.0]) {
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      for (final text in [1.0, 1.3]) {
        testWidgets('Firefly Catch sits on the meadow at $width '
            '${mode.name} text $text', (tester) async {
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
          final firefly = pills['Firefly Catch']!;
          final keepClear = {
            'Pip': Rect.fromLTRB(
              GroveArt.pipFeet.dx - GroveArt.pipSize / 2,
              GroveArt.pipFeet.dy - GroveArt.pipSize,
              GroveArt.pipFeet.dx + GroveArt.pipSize / 2,
              GroveArt.pipFeet.dy,
            ),
            'pond': const Rect.fromLTRB(10, 170, 80, 202),
            'tree': const Rect.fromLTRB(126, 86, 170, 152),
            'board': const Rect.fromLTRB(102, 132, 134, 166),
          };
          for (final MapEntry(key: name, value: grid) in keepClear.entries) {
            expect(
              firefly.overlaps(onScreen(grid)),
              isFalse,
              reason: 'Firefly Catch covers the $name',
            );
          }
          // On the meadow, below the notice board.
          expect(firefly.top, greaterThan(onScreen(keepClear['board']!).top));
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
