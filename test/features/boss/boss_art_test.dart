import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/boss/art/boss_art.dart';
import 'package:leveling_solo/features/boss/art/boss_labels.dart';
import 'package:leveling_solo/features/boss/scene/boss_battle_scene.dart';
import 'package:leveling_solo/l10n/l10n.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('boss art', () {
    for (final id in BossId.values) {
      test('${id.name} is 16×16 and uses only its palette', () {
        final art = BossArt.of(id);
        expect(art.rows, hasLength(BossArt.size));
        final used = <String>{};
        for (final (y, row) in art.rows.indexed) {
          expect(row.length, BossArt.size, reason: 'row $y');
          for (final key in row.split('')) {
            if (key == BossArt.empty) continue;
            expect(art.palette.keys, contains(key), reason: 'row $y: $key');
            used.add(key);
          }
        }
        expect(used, art.palette.keys.toSet(), reason: 'no unused colours');
        expect(art.baseline, inInclusiveRange(12, 16));
        expect(art.toRgba(), hasLength(16 * 16 * 4));
      });
    }

    test('the Snooze Slime is the design’s grid', () {
      expect(BossArt.snoozeSlime.rows.first, '...........WW...');
      expect(BossArt.snoozeSlime.rows[8], '.OBBEEBBBBEEBBO.');
      expect(BossArt.snoozeSlime.palette['B'], const Color(0xFF8C84B8));
      expect(BossArt.snoozeSlime.baseline, 15, reason: 'last row is empty');
    });

    test('transparent cells stay transparent in the image bytes', () {
      final bytes = BossArt.snoozeSlime.toRgba();
      expect(bytes[3], 0, reason: '(0, 0) is empty');
      final i = (8 * 16 + 4) * 4; // an eye
      expect(bytes[i + 3], 255);
      expect(bytes[i], 0x1B);
    });
  });

  group('boss labels', () {
    test('every boss has a distinct name, flavour and description', () {
      final names = {for (final id in BossId.values) bossName(l10n, id)};
      expect(names, hasLength(BossId.values.length));
      for (final id in BossId.values) {
        expect(bossFlavour(l10n, id), isNotEmpty);
        expect(bossSpriteLabel(l10n, id), startsWith(bossName(l10n, id)));
      }
      expect(bossName(l10n, BossId.snoozeSlime), 'Snooze Slime');
    });

    test('habit uids come out of habit-completion ledger ids', () {
      expect(habitUidOfHit('habit_complete:abc-123:2026-09-25'), 'abc-123');
      expect(habitUidOfHit('habit_complete:abc'), 'abc');
      expect(habitUidOfHit('food:abc'), isNull);
      expect(habitUidOfHit('habit_complete::2026-09-25'), isNull);
    });

    test('hits are labelled by habit name or by kind', () {
      final date = LocalDate(2026, 9, 25);
      String label(String id) => bossHitLabel(
        l10n,
        BossHit(id: id, date: date, damage: 10),
        habitName: (uid) => uid == 'h1' ? 'Read 10 pages' : null,
      );

      expect(label('habit_complete:h1:2026-09-25'), 'Read 10 pages');
      expect(label('habit_complete:gone:2026-09-25'), 'Habit done');
      expect(label('food:f1'), 'Meal logged');
      expect(label('activity:a1'), 'Activity');
      expect(label('txn:t1'), 'Money logged');
      expect(label('milestone:m1'), 'Milestone');
      expect(label('level:x'), 'Level up');
      expect(label('quest_complete:q1'), 'Quest complete');
      expect(label('mystery:1'), 'Progress');
      expect(
        bossHitLabel(
          l10n,
          BossHit(id: 'habit_complete:h1:2026-09-25', date: date, damage: 10),
        ),
        'Habit done',
        reason: 'no lookup given',
      );
    });
  });

  group('replay strikes', () {
    List<BossHit> hits(int count) => [
      for (var i = 0; i < count; i++)
        BossHit(id: 'food:$i', date: LocalDate(2026, 9, 25), damage: i + 1),
    ];

    test('up to ten hits replay one by one', () {
      expect(BossBattleScene.strikesFor(const []), isEmpty);
      expect(BossBattleScene.strikesFor(hits(3)), const [
        BossStrike(damage: 1),
        BossStrike(damage: 2),
        BossStrike(damage: 3),
      ]);
      expect(BossBattleScene.strikesFor(hits(10)), hasLength(10));
    });

    test('more hits end in one combined strike', () {
      final strikes = BossBattleScene.strikesFor(hits(14));
      expect(strikes, hasLength(BossBattleScene.maxStrikes));
      expect(strikes.take(9).every((s) => s.hits == 1), isTrue);
      expect(
        strikes.last,
        const BossStrike(damage: 10 + 11 + 12 + 13 + 14, hits: 5),
      );
      expect(
        strikes.fold(0, (sum, s) => sum + s.damage),
        hits(14).fold(0, (sum, h) => sum + h.damage),
      );
    });
  });
}
