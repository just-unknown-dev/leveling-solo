import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/theme/app_theme.dart';
import 'package:leveling_solo/l10n/l10n.dart';
import 'package:leveling_solo/shared/widgets/art/gem_art.dart';
import 'package:leveling_solo/shared/widgets/game_tile.dart';
import 'package:leveling_solo/shared/widgets/pixel_art.dart';
import 'package:leveling_solo/shared/widgets/rank_gem.dart';
import 'package:leveling_solo/shared/widgets/xp_bar.dart';

Future<void> _pump(WidgetTester tester, Widget child, {bool night = true}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: night ? AppTheme.night() : AppTheme.day(),
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  group('gem art', () {
    test('every rank has a 16×16 gem using only its palette', () {
      for (final rank in PlayerRank.values) {
        final art = GemArt.of(rank);
        expect(art.rows, hasLength(16), reason: rank.name);
        for (final row in art.rows) {
          expect(row.length, 16, reason: '${rank.name}: $row');
          for (final cell in row.split('')) {
            expect(
              cell == '.' || art.colors.containsKey(cell),
              isTrue,
              reason: '${rank.name}: unknown cell "$cell"',
            );
          }
        }
      }
    });

    test('each rank is a different cut', () {
      final cuts = {
        for (final r in PlayerRank.values) GemArt.of(r).rows.join(),
      };
      expect(cuts, hasLength(PlayerRank.values.length));
    });

    test('only the S-rank gem wears the gold crown', () {
      for (final rank in PlayerRank.values) {
        final crowned = GemArt.of(rank).rows.join().contains('G');
        expect(crowned, rank == PlayerRank.s, reason: rank.name);
      }
    });
  });

  test('pixel glyphs are 8×8', () {
    for (final glyph in PixelGlyph.values) {
      expect(glyph.rows, hasLength(8), reason: glyph.name);
      for (final row in glyph.rows) {
        expect(row.length, 8, reason: '${glyph.name}: $row');
      }
    }
  });

  for (final night in [true, false]) {
    final theme = night ? 'Night' : 'Day';

    testWidgets('rank gems render with their letter tab ($theme)', (
      tester,
    ) async {
      await _pump(
        tester,
        Wrap(
          children: [
            for (final r in PlayerRank.values) RankGem(rank: r, size: 48),
            const RankGem(rank: PlayerRank.c, size: 20),
          ],
        ),
        night: night,
      );
      expect(tester.takeException(), isNull);
      for (final r in PlayerRank.values) {
        expect(find.text(r.letter), findsOneWidget);
      }
      expect(find.bySemanticsLabel('E-rank'), findsOneWidget);
    });

    testWidgets('segmented XP bar fills whole blocks first ($theme)', (
      tester,
    ) async {
      await _pump(
        tester,
        const SizedBox(width: 200, child: XpBar(fraction: 0.25, segments: 4)),
        night: night,
      );
      await tester.pumpAndSettle();
      final fills = tester
          .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .map((b) => b.widthFactor)
          .toList();
      expect(fills, [1.0, 0.0, 0.0, 0.0]);
    });

    testWidgets('tiles and checks render in every state ($theme)', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final state in GameTileState.values)
              GameTile(
                state: state,
                accent: Colors.teal,
                child: const AreaIconTile(
                  glyph: PixelGlyph.heart,
                  color: Colors.teal,
                ),
              ),
            GameCheckButton(
              done: true,
              color: Colors.teal,
              semanticLabel: 'Read, done',
              onPressed: () {},
            ),
          ],
        ),
        night: night,
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Read, done'), findsOneWidget);
      final check = tester.getSize(find.byType(GameCheckButton));
      expect(check.width, greaterThanOrEqualTo(44));
      expect(check.height, greaterThanOrEqualTo(44));
    });
  }
}
