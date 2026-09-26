import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

void main() {
  group('PipForm', () {
    test('one form per rank, in rank order', () {
      expect(PipForm.values, hasLength(PlayerRank.values.length));
      for (final rank in PlayerRank.values) {
        expect(PipForm.forRank(rank).rank, rank);
        expect(PipForm.forRank(rank).index, rank.index);
      }
    });
  });

  group('PipLook.forLevel', () {
    test('marks follow the fixed order', () {
      expect(PipMark.values.map((m) => m.name), [
        'spot1',
        'sash',
        'spark1',
        'spot2',
        'arms',
        'tassel',
        'spark2',
        'eyeGlint',
        'spot3',
        'spark3',
        'blush',
        'rankPin',
        'aura',
        'spark4',
        'goldRim',
      ]);
      expect(PipLook.forLevel(3).marks, [PipMark.spot1, PipMark.sash]);
      expect(PipLook.forLevel(50).marks, PipMark.values.take(5).toList());
    });

    test('each level adds one mark and every rank-up resets them', () {
      for (var level = 1; level <= 70; level++) {
        final look = PipLook.forLevel(level);
        final rank = PlayerRank.forLevel(level);
        expect(look.rank, rank);
        expect(look.form, PipForm.forRank(rank));
        expect(
          look.marks.length,
          (level - rank.minLevel).clamp(0, 15),
          reason: 'level $level',
        );
        expect(look.marks, PipMark.values.take(look.marks.length).toList());
      }
      for (final rank in PlayerRank.values) {
        expect(PipLook.forLevel(rank.minLevel).marks, isEmpty);
      }
    });

    test('rank boundaries: 4 -> 5 evolves, 5 -> 6 adds a spot', () {
      final four = PipLook.forLevel(4);
      final five = PipLook.forLevel(5);
      final six = PipLook.forLevel(6);
      expect(four.form, PipForm.sprout);
      expect(four.marks, hasLength(3));
      expect(four.levelsToNextForm, 1);
      expect(five.form, PipForm.twoLeaves);
      expect(five.marks, isEmpty);
      expect(five.levelsToNextForm, 5);

      final evolution = PipChange.between(four, five);
      expect(evolution.evolved, isTrue);
      expect(evolution.newMarks, isEmpty);
      expect(evolution.from, PipForm.sprout);
      expect(evolution.to, PipForm.twoLeaves);

      final spot = PipChange.between(five, six);
      expect(spot.evolved, isFalse);
      expect(spot.newMarks, [PipMark.spot1]);
      expect(spot.isEmpty, isFalse);
    });

    test('forms by level', () {
      expect(PipLook.forLevel(9).form, PipForm.twoLeaves);
      expect(PipLook.forLevel(10).form, PipForm.bud);
      expect(PipLook.forLevel(20).form, PipForm.bloom);
      expect(PipLook.forLevel(30).form, PipForm.leafCrown);
      expect(PipLook.forLevel(44).form, PipForm.leafCrown);
      expect(PipLook.forLevel(44).marks, hasLength(14));
      expect(PipLook.forLevel(45).form, PipForm.crown);
      expect(PipLook.forLevel(45).levelsToNextForm, isNull);
    });

    test('fully grown at level 60 with every mark', () {
      expect(
        PipLook.fullyGrownLevel,
        PlayerRank.s.minLevel + PipMark.values.length,
      );
      final almost = PipLook.forLevel(59);
      expect(almost.fullyGrown, isFalse);
      expect(almost.has(PipMark.goldRim), isFalse);
      final grown = PipLook.forLevel(60);
      expect(grown.fullyGrown, isTrue);
      expect(grown.marks, PipMark.values);
      expect(grown.has(PipMark.goldRim), isTrue);
      expect(PipChange.between(almost, grown).newMarks, [PipMark.goldRim]);
    });

    test('nothing changes past level 60', () {
      final grown = PipLook.forLevel(60);
      for (final level in [61, 75, 500]) {
        final look = PipLook.forLevel(level);
        expect(look.form, grown.form);
        expect(look.marks, grown.marks);
        expect(look.fullyGrown, isTrue);
        expect(look.levelsToNextForm, isNull);
        expect(PipChange.between(grown, look).isEmpty, isTrue);
      }
    });

    test('levels below 1 clamp to 1', () {
      expect(PipLook.forLevel(0), PipLook.forLevel(1));
      expect(PipLook.forLevel(-7), PipLook.forLevel(1));
      expect(PipLook.forLevel(-7).level, 1);
      expect(PipLook.forLevel(1).marks, isEmpty);
      expect(PipLook.forLevel(1).levelsToNextForm, 4);
    });
  });

  group('sash area', () {
    test('is the category with the most XP', () {
      final look = PipLook.forLevel(
        3,
        categoryXp: {
          XpCategory.habits: 100,
          XpCategory.health: 250,
          XpCategory.finances: 40,
        },
      );
      expect(look.sashArea, XpCategory.health);
      expect(look.has(PipMark.sash), isTrue);
    });

    test('ties go to the earlier category', () {
      expect(
        PipLook.topArea({XpCategory.custom: 50, XpCategory.finances: 50}),
        XpCategory.finances,
      );
      expect(
        PipLook.topArea({
          XpCategory.custom: 50,
          XpCategory.health: 50,
          XpCategory.habits: 50,
        }),
        XpCategory.habits,
      );
    });

    test('is null without XP, and computed before the sash shows', () {
      expect(PipLook.forLevel(10).sashArea, isNull);
      expect(
        PipLook.forLevel(10, categoryXp: {XpCategory.habits: 0}).sashArea,
        isNull,
      );
      final bare = PipLook.forLevel(1, categoryXp: {XpCategory.custom: 5});
      expect(bare.has(PipMark.sash), isFalse);
      expect(bare.sashArea, XpCategory.custom);
    });
  });

  group('PipChange', () {
    test('multi-level jumps bring every new mark', () {
      final change = PipChange.between(
        PipLook.forLevel(11),
        PipLook.forLevel(14),
      );
      expect(change.evolved, isFalse);
      expect(change.newMarks, [PipMark.sash, PipMark.spark1, PipMark.spot2]);
    });

    test('jumping into a new form brings that form\'s marks', () {
      final change = PipChange.between(
        PipLook.forLevel(8),
        PipLook.forLevel(12),
      );
      expect(change.evolved, isTrue);
      expect(change.to, PipForm.bud);
      expect(change.newMarks, [PipMark.spot1, PipMark.sash]);
    });

    test('losing levels is not a change to celebrate', () {
      final drop = PipChange.between(PipLook.forLevel(12), PipLook.forLevel(8));
      expect(drop.evolved, isFalse);
      expect(drop.newMarks, isEmpty);
      expect(
        PipChange.between(PipLook.forLevel(7), PipLook.forLevel(6)).isEmpty,
        isTrue,
      );
      expect(
        PipChange.between(PipLook.forLevel(7), PipLook.forLevel(7)).isEmpty,
        isTrue,
      );
    });
  });
}
