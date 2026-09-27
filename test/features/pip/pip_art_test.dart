import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/pip/art/pip_art.dart';
import 'package:leveling_solo/features/pip/art/pip_composer.dart';
import 'package:leveling_solo/features/pip/art/pip_image_cache.dart';
import 'package:leveling_solo/features/pip/art/pip_palette.dart';

void main() {
  /// First level of every form.
  const formStarts = [1, 5, 10, 20, 30, 45];

  PipGrid at(
    int level, {
    PipExpression expression = PipExpression.neutral,
    Map<AccessorySlot, ShopItemId> accessories = const {},
  }) => PipArt.forLook(
    PipLook.forLevel(level),
    expression: expression,
    accessories: accessories,
  );

  /// Cells that differ between two grids.
  Set<(int, int)> diff(PipGrid a, PipGrid b) => {
    for (var y = 0; y < PipArt.size; y++)
      for (var x = 0; x < PipArt.size; x++)
        if (a.at(x, y) != b.at(x, y)) (x, y),
  };

  group('grids', () {
    test('every form and expression is 16×16', () {
      for (final form in PipForm.values) {
        for (final expression in PipExpression.values) {
          final grid = PipArt.compose(form: form, expression: expression);
          expect(grid.rows, hasLength(16));
          for (final row in grid.rows) {
            expect(row.length, 16, reason: '$form $expression');
          }
        }
      }
      for (final top in PipArt.tops.values) {
        expect(top, hasLength(4));
      }
      expect(PipArt.body, hasLength(12));
    });

    test('the newly hatched sprout matches the design', () {
      expect(at(1).rows, [
        '.......LL.......',
        '......LLLl......',
        '.......lT.......',
        '........T.......',
        ...PipArt.body,
      ]);
    });

    test('each rank has its own head', () {
      for (var i = 0; i < formStarts.length; i++) {
        final look = PipLook.forLevel(formStarts[i]);
        expect(look.form, PipForm.values[i]);
        expect(at(formStarts[i]).rows.take(4), PipArt.tops[look.form]);
      }
    });

    test('expressions change the face; extras only fill empty cells', () {
      final happy = at(1, expression: PipExpression.happy);
      expect(happy.rows[12], '.OBBBBEEEEBBBBO.');
      final cheer = at(45, expression: PipExpression.cheer);
      // The crown keeps its gold where the sparkles would overlap it.
      expect(cheer.rows[2], '.YYYGGGGGGGGYYY.');
      final sleepy = at(1, expression: PipExpression.sleepy);
      expect(sleepy.rows[0], '.......LL...ZZZZ');
      expect(sleepy.rows[1], '......LLLl....Z.');
      expect(sleepy.rows[3], '........T...ZZZZ');
    });
  });

  group('growth marks', () {
    test('are added one per level, in PipMark order', () {
      for (final start in formStarts) {
        final look = PipLook.forLevel(start);
        final end = look.levelsToNextForm == null
            ? PipLook.fullyGrownLevel
            : start + look.levelsToNextForm! - 1;
        for (var level = start + 1; level <= end; level++) {
          final mark = PipLook.forLevel(level).marks.last;
          expect(mark, PipMark.values[level - start - 1]);
          final changed = diff(at(level - 1), at(level));
          final expected = {
            for (final cell in PipArt.growth[mark]!) (cell.x, cell.y),
          };
          if (mark == PipMark.goldRim) {
            expect(changed, isEmpty, reason: 'the rim is a colour change');
          } else {
            expect(changed, expected, reason: 'level $level adds $mark');
          }
        }
      }
    });

    test('use the design coordinates', () {
      final grid = at(44); // A rank, 14 marks.
      expect(grid.at(11, 7), 'S'); // spot
      for (var x = 3; x <= 12; x++) {
        expect(grid.at(x, 14), x == 7 || x == 8 ? 'R' : 'F'); // sash, pin
      }
      expect(grid.at(14, 4), 'M'); // spark
      expect(grid.at(4, 12), 'S'); // spot
      expect([grid.at(0, 10), grid.at(15, 11)], ['B', 'B']); // arms
      expect([grid.at(11, 15), grid.at(12, 15)], ['F', 'F']); // tassel
      expect(grid.at(1, 5), 'M'); // spark
      expect([grid.at(5, 10), grid.at(11, 10)], ['W', 'W']); // glint
      expect(grid.at(9, 7), 'S'); // spot
      expect(grid.at(13, 1), 'M'); // spark
      expect([grid.at(4, 11), grid.at(11, 11)], ['C', 'C']); // blush
      expect([grid.at(0, 8), grid.at(13, 3)], ['A', 'A']); // aura
      expect(grid.at(15, 12), 'M'); // spark
    });

    test('reset when Pip evolves', () {
      final lastSprout = at(4);
      expect(lastSprout.at(3, 14), 'F');
      expect(lastSprout.at(14, 4), 'M');
      final twoLeaves = at(5);
      expect(PipLook.forLevel(5).marks, isEmpty);
      expect(twoLeaves.rows.skip(4), PipArt.body);
    });

    test('the eye glint only shows with open eyes', () {
      expect(at(18).at(5, 10), 'W');
      expect(at(18, expression: PipExpression.thinking).at(5, 10), 'W');
      for (final closed in [
        PipExpression.happy,
        PipExpression.cheer,
        PipExpression.sleepy,
      ]) {
        expect(at(18, expression: closed).at(5, 10), isNot('W'));
      }
    });

    test('the gold rim arrives at level 60, fully grown', () {
      expect(at(59).goldRim, isFalse);
      expect(at(60).goldRim, isTrue);
      expect(PipLook.forLevel(60).fullyGrown, isTrue);

      Color? outlineAt(int level) =>
          PipComposer.colors(PipSpriteKey(level: level))[4 * 16 + 5];
      expect(outlineAt(59), PipPalette.outline);
      expect(outlineAt(60), PipPalette.goldOutline);
    });
  });

  group('accessories', () {
    final neck = [null, ShopItemId.bandana, ShopItemId.bell];
    final back = [null, ShopItemId.cape, ShopItemId.leafWings];
    final held = [null, ShopItemId.lantern, ShopItemId.book];

    test('never cover the eyes, mouth or rank pin', () {
      for (final level in [1, 4, 9, 19, 29, 44, 60]) {
        for (final expression in PipExpression.values) {
          final bare = at(level, expression: expression);
          for (final n in neck) {
            for (final b in back) {
              for (final h in held) {
                final worn = at(
                  level,
                  expression: expression,
                  accessories: {
                    AccessorySlot.neck: ?n,
                    AccessorySlot.back: ?b,
                    AccessorySlot.held: ?h,
                  },
                );
                for (final (x, y) in diff(bare, worn)) {
                  expect(
                    PipArt.protectedKeys.contains(bare.at(x, y)),
                    isFalse,
                    reason: '$n/$b/$h covers ${bare.at(x, y)} at ($x, $y)',
                  );
                }
              }
            }
          }
        }
      }
    });

    test('each accessory shows, all together too', () {
      for (final item in [...neck, ...back, ...held].nonNulls) {
        final slot = ShopCatalog.current.byId(item.name)!.slot!;
        expect(
          diff(at(8), at(8, accessories: {slot: item})),
          isNotEmpty,
          reason: '$item',
        );
      }
      final all = at(
        20,
        accessories: const {
          AccessorySlot.neck: ShopItemId.bandana,
          AccessorySlot.back: ShopItemId.cape,
          AccessorySlot.held: ShopItemId.lantern,
        },
      );
      expect(all.at(5, 14), 'N');
      expect(all.at(0, 12), 'V');
      expect(all.at(14, 14), 'I', reason: 'held items sit in front');
    });

    test('are ignored in the wrong slot', () {
      expect(
        at(8, accessories: const {AccessorySlot.back: ShopItemId.bell}).rows,
        at(8).rows,
      );
    });
  });

  group('colours', () {
    Color? sashAt(XpCategory? area) =>
        PipComposer.colors(PipSpriteKey(level: 3, sashArea: area))[14 * 16 + 5];

    test('the sash takes the strongest area colour', () {
      expect(sashAt(XpCategory.habits), const Color(0xFF93A9E6));
      expect(sashAt(XpCategory.health), const Color(0xFF86C49B));
      expect(sashAt(XpCategory.finances), const Color(0xFFE0B46E));
      expect(sashAt(XpCategory.custom), const Color(0xFFD79CBA));
      expect(sashAt(null), PipPalette.defaultSash);
    });

    test('sparks and aura use the stage colour', () {
      final colors = PipComposer.colors(const PipSpriteKey(level: 44));
      expect(colors[4 * 16 + 14], const Color(0xFFE0A77A));
      expect(colors[8 * 16], const Color(0xFFE0A77A).withValues(alpha: 0.55));
    });

    test('pixels are premultiplied RGBA', () {
      final pixels = PipComposer.pixels(const PipSpriteKey(level: 44));
      expect(pixels, hasLength(16 * 16 * 4));
      expect(pixels[3], 0, reason: 'top-left is transparent');
      final body = (6 * 16 + 8) * 4; // A body cell: #7FC8C0.
      expect(pixels.sublist(body, body + 4), [0x7F, 0xC8, 0xC0, 0xFF]);
      final aura = (8 * 16) * 4;
      expect(pixels[aura + 3], 140);
      expect(pixels[aura], (0xE0 * 140 / 255).round());
    });

    test('every key in every grid has a colour', () {
      final palette = PipPalette.of(night: true);
      for (final level in [1, 9, 19, 29, 44, 60]) {
        for (final expression in PipExpression.values) {
          final grid = at(
            level,
            expression: expression,
            accessories: const {
              AccessorySlot.neck: ShopItemId.bell,
              AccessorySlot.back: ShopItemId.leafWings,
              AccessorySlot.held: ShopItemId.book,
            },
          );
          for (final row in grid.rows) {
            for (final key in row.split('')) {
              if (key == '.') continue;
              expect(
                palette.colorOf(
                  key,
                  form: PipLook.forLevel(level).form,
                  sashArea: null,
                  goldRim: false,
                ),
                isNotNull,
                reason: key,
              );
            }
          }
        }
      }
    });
  });

  test('sprite keys compare by value', () {
    const a = PipSpriteKey(
      level: 3,
      accessories: {AccessorySlot.neck: ShopItemId.bell},
    );
    const b = PipSpriteKey(
      level: 3,
      accessories: {AccessorySlot.neck: ShopItemId.bell},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == const PipSpriteKey(level: 3), isFalse);
  });
}
