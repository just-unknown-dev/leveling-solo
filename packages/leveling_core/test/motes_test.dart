import 'dart:math';

import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

final LocalDate day = LocalDate(2026, 9, 26);

PlayEarning play(int slot, int motes, {LocalDate? date, String? uid}) =>
    PlayEarning(
      uid: uid ?? MoteIds.play(date ?? day, slot),
      date: date ?? day,
      slot: slot,
      motes: motes,
    );

AchievementEarning achievement(AchievementId id) => AchievementEarning(
  uid: MoteIds.achievement(id.name),
  achievementId: id.name,
);

BossEarning boss(IsoWeek week) =>
    BossEarning(uid: MoteIds.boss(week), week: week);

MotePurchase buy(ShopItemId item, String createdAt, {String? uid}) =>
    MotePurchase(
      uid: uid ?? MoteIds.purchase(item.name),
      itemId: item.name,
      createdAt: createdAt,
    );

void main() {
  group('MotePolicy', () {
    test('v1 amounts', () {
      const policy = MotePolicy.v1;
      expect(policy.maxRewardedPlaysPerDay, 3);
      expect(policy.hopMotes(0), 5);
      expect(policy.hopMotes(12), 17);
      expect(policy.hopMotes(25), 30);
      expect(policy.hopMotes(1000), 30);
      expect(policy.hopMotes(-4), 5);
      expect(policy.breatheMotes, 15);
      expect(policy.fireflyMotes(0), 5);
      expect(policy.fireflyMotes(2), 5);
      expect(policy.fireflyMotes(12), 9);
      expect(policy.fireflyMotes(60), 25);
      expect(policy.fireflyMotes(75), 30);
      expect(policy.fireflyMotes(1000), 30);
      expect(policy.fireflyMotes(-3), 5);
      expect(policy.glideMotes(0), 5);
      expect(policy.glideMotes(18), 23);
      expect(policy.glideMotes(25), 30);
      expect(policy.glideMotes(400), 30);
      expect(policy.glideMotes(-2), 5);
      expect(policy.lanternMotes(0), 5);
      expect(policy.lanternMotes(4), 17);
      expect(policy.lanternMotes(8), 29);
      expect(policy.lanternMotes(9), 30);
      expect(policy.lanternMotes(40), 30);
      expect(policy.lanternMotes(-1), 5);
      expect(policy.bossDefeat, 50);
      expect(policy.achievementReward(AchievementTier.bronze), 10);
      expect(policy.achievementReward(AchievementTier.silver), 25);
      expect(policy.achievementReward(AchievementTier.gold), 50);
      expect(policy.achievementReward(AchievementTier.platinum), 100);
    });
  });

  group('MoteIds', () {
    test('are deterministic', () {
      expect(MoteIds.play(day, 2), 'play:2026-09-26:2');
      expect(MoteIds.purchase('cape'), 'item:cape');
      expect(MoteIds.achievement('streak7'), 'ach:streak7');
      expect(MoteIds.boss(IsoWeek(2026, 39)), 'boss:2026-W39');
    });
  });

  group('rewarded plays', () {
    test('one play per daily quest done, up to three', () {
      expect(rewardedPlaysAllowed(0), 0);
      expect(rewardedPlaysAllowed(1), 1);
      expect(rewardedPlaysAllowed(3), 3);
      expect(rewardedPlaysAllowed(9), 3);
      expect(rewardedPlaysAllowed(-1), 0);
    });

    test('next free slot', () {
      expect(nextFreeSlot(const [], 0), isNull);
      expect(nextFreeSlot(const [], 2), 1);
      expect(nextFreeSlot(const [1], 2), 2);
      expect(nextFreeSlot(const [2], 3), 1);
      expect(nextFreeSlot(const [1, 2], 2), isNull);
      expect(nextFreeSlot(const [1, 2, 3], 3), isNull);
    });
  });

  group('deriveMotes earnings', () {
    test('nothing in, nothing earned', () {
      final balance = deriveMotes(earnings: const [], purchases: const []);
      expect(balance.earned, 0);
      expect(balance.spent, 0);
      expect(balance.balance, 0);
      expect(balance.owned, isEmpty);
      expect(balance.unfunded, isEmpty);
    });

    test('sums plays, achievements and bosses', () {
      final balance = deriveMotes(
        earnings: [
          play(1, 17),
          play(2, 15),
          achievement(AchievementId.firstHabit), // bronze 10
          achievement(AchievementId.streak7), // silver 25
          achievement(AchievementId.rankS), // platinum 100
          boss(IsoWeek(2026, 38)),
        ],
        purchases: const [],
      );
      expect(balance.earned, 17 + 15 + 10 + 25 + 100 + 50);
      expect(balance.balance, balance.earned);
    });

    test('clamps plays and ignores slots beyond the daily limit', () {
      final balance = deriveMotes(
        earnings: [play(1, 999), play(3, -5), play(4, 20), play(0, 20)],
        purchases: const [],
      );
      expect(balance.earned, 30);
    });

    test('duplicates count once', () {
      final twice = deriveMotes(
        earnings: [
          play(1, 10),
          play(1, 10),
          play(1, 10, uid: 'stray-copy'),
          achievement(AchievementId.firstPlay),
          achievement(AchievementId.firstPlay),
          boss(IsoWeek(2026, 38)),
          boss(IsoWeek(2026, 38)),
        ],
        purchases: const [],
      );
      expect(twice.earned, 10 + 10 + 50);
    });

    test('a play recorded with two amounts counts the larger', () {
      final a = deriveMotes(
        earnings: [play(1, 8), play(1, 22)],
        purchases: const [],
      );
      final b = deriveMotes(
        earnings: [play(1, 22), play(1, 8)],
        purchases: const [],
      );
      expect(a.earned, 22);
      expect(b.earned, 22);
    });

    test('plays on different days are separate', () {
      final balance = deriveMotes(
        earnings: [
          for (var d = 0; d < 3; d++)
            for (var slot = 1; slot <= 3; slot++)
              play(slot, 10, date: day.addDays(-d)),
        ],
        purchases: const [],
      );
      expect(balance.earned, 90);
    });

    test('unknown achievements pay nothing', () {
      final balance = deriveMotes(
        earnings: const [
          AchievementEarning(uid: 'ach:nope', achievementId: 'nope'),
        ],
        purchases: const [],
      );
      expect(balance.earned, 0);
    });
  });

  group('deriveMotes spending', () {
    // 3 boss wins: 150 motes.
    final rich = [
      boss(IsoWeek(2026, 36)),
      boss(IsoWeek(2026, 37)),
      boss(IsoWeek(2026, 38)),
    ];

    test('funded purchases are owned and charged', () {
      final balance = deriveMotes(
        earnings: rich,
        purchases: [buy(ShopItemId.bandana, '2026-09-20T10:00:00.000Z')],
      );
      expect(balance.earned, 150);
      expect(balance.spent, 120);
      expect(balance.balance, 30);
      expect(balance.owned, {'bandana'});
      expect(balance.unfunded, isEmpty);
    });

    test('overspending on two offline devices: the later buy is unfunded', () {
      final phone = buy(ShopItemId.bandana, '2026-09-20T10:00:00.000Z');
      final tablet = buy(ShopItemId.book, '2026-09-20T10:05:00.000Z');
      final balance = deriveMotes(earnings: rich, purchases: [tablet, phone]);
      expect(balance.owned, {'bandana'});
      expect(balance.spent, 120);
      expect(balance.unfunded, [tablet]);
      expect(balance.balance, 30);
    });

    test('a cheaper later purchase can still fit', () {
      final balance = deriveMotes(
        earnings: rich,
        purchases: [
          buy(ShopItemId.bandana, '2026-09-20T10:00:00.000Z'), // 120
          buy(ShopItemId.bench, '2026-09-21T10:00:00.000Z'), // 150, too much
          buy(ShopItemId.stonePath, '2026-09-22T10:00:00.000Z'), // 90, too much
        ],
      );
      expect(balance.owned, {'bandana'});
      expect(balance.unfunded.map((p) => p.itemId), ['bench', 'stonePath']);

      final more = deriveMotes(
        earnings: [
          ...rich,
          boss(IsoWeek(2026, 39)),
          boss(IsoWeek(2026, 40)),
        ], // 250
        purchases: [
          buy(ShopItemId.bandana, '2026-09-20T10:00:00.000Z'), // 120
          buy(ShopItemId.bench, '2026-09-21T10:00:00.000Z'), // 150 > 130
          buy(ShopItemId.stonePath, '2026-09-22T10:00:00.000Z'), // 90 fits
        ],
      );
      expect(more.owned, {'bandana', 'stonePath'});
      expect(more.unfunded.map((p) => p.itemId), ['bench']);
      expect(more.balance, 40);
    });

    test('same-time purchases fall back to uid order', () {
      final balance = deriveMotes(
        earnings: rich,
        purchases: [
          buy(ShopItemId.book, '2026-09-20T10:00:00.000Z', uid: 'b'),
          buy(ShopItemId.bandana, '2026-09-20T10:00:00.000Z', uid: 'a'),
        ],
      );
      expect(balance.owned, {'bandana'});
      expect(balance.unfunded.single.uid, 'b');
    });

    test('stamps are compared as instants', () {
      final balance = deriveMotes(
        earnings: rich,
        purchases: [
          // 10:00 UTC, written with an offset and microseconds.
          buy(ShopItemId.book, '2026-09-20T15:30:00.000001+05:30'),
          buy(ShopItemId.bandana, '2026-09-20T11:00:00.000Z'),
        ],
      );
      expect(balance.owned, {'book'});
    });

    test('duplicate purchases are charged once', () {
      final balance = deriveMotes(
        earnings: rich,
        purchases: [
          buy(ShopItemId.stonePath, '2026-09-20T10:00:00.000Z'),
          buy(ShopItemId.stonePath, '2026-09-20T10:03:00.000Z'),
          buy(ShopItemId.stonePath, '2026-09-21T10:00:00.000Z', uid: 'x'),
        ],
      );
      expect(balance.owned, {'stonePath'});
      expect(balance.spent, 90);
      expect(balance.unfunded, isEmpty);
    });

    test('unknown items are unfunded and cost nothing', () {
      final ghost = MotePurchase(
        uid: 'item:ghost',
        itemId: 'ghost',
        createdAt: '2026-09-20T09:00:00.000Z',
      );
      final balance = deriveMotes(
        earnings: rich,
        purchases: [ghost, buy(ShopItemId.bandana, '2026-09-20T10:00:00.000Z')],
      );
      expect(balance.unfunded, [ghost]);
      expect(balance.owned, {'bandana'});
      expect(balance.spent, 120);
    });

    test('items dearer than the balance are unfunded', () {
      final balance = deriveMotes(
        earnings: rich,
        purchases: [buy(ShopItemId.koi, '2026-09-20T10:00:00.000Z')],
      );
      expect(balance.unfunded.single.itemId, 'koi');
      expect(balance.balance, 150);
    });

    test('is independent of input order', () {
      final earnings = <MoteEarning>[
        ...rich,
        play(1, 12),
        play(2, 30),
        play(2, 7),
        play(3, 15, date: day.addDays(-1)),
        achievement(AchievementId.firstHabit),
        achievement(AchievementId.firstHabit),
      ];
      final purchases = [
        buy(ShopItemId.bench, '2026-09-19T10:00:00.000Z'),
        buy(ShopItemId.bench, '2026-09-19T09:00:00.000Z'),
        buy(ShopItemId.cape, '2026-09-20T10:00:00.000Z'),
        buy(ShopItemId.stonePath, '2026-09-21T10:00:00.000Z'),
        buy(ShopItemId.bandana, '2026-09-21T10:00:00.000Z', uid: 'dup-a'),
        buy(ShopItemId.flowerBed, 'not a stamp'),
      ];
      final expected = deriveMotes(earnings: earnings, purchases: purchases);
      final random = Random(7);
      for (var i = 0; i < 25; i++) {
        final balance = deriveMotes(
          earnings: [...earnings]..shuffle(random),
          purchases: [...purchases]..shuffle(random),
        );
        expect(balance.earned, expected.earned);
        expect(balance.spent, expected.spent);
        expect(balance.owned, expected.owned);
        expect(balance.unfunded, expected.unfunded);
      }
      expect(expected.earned, 150 + 12 + 30 + 15 + 10);
      // bench (150) at 09:00, then cape (220) and the rest.
      expect(expected.owned.first, 'bench');
    });
  });
}
