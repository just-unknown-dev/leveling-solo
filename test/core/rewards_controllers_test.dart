import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/habits/data/habit.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/rewards/data/game_session.dart';
import 'package:leveling_solo/features/rewards/data/rewards_repository.dart';
import 'package:leveling_solo/features/rewards/state/achievements_controller.dart';
import 'package:leveling_solo/features/rewards/state/rewards_controller.dart';

import '../support/harness.dart';
import '../support/memory_remote.dart';

const uid = 'user-1';

/// Records three maxed-out plays (90 motes) on the day [daysAgo] before
/// today, straight through the repository.
Future<void> earnPastPlays(Harness h, int daysAgo) async {
  final date = h.clock.today().addDays(-daysAgo);
  final now = h.clock.nowUtcIso();
  for (var slot = 1; slot <= 3; slot++) {
    await h.rewardsRepo.recordSession(
      GameSession(
        uid: GameSession.uidFor(date, slot),
        ownerUid: h.ownerUid(),
        createdAt: now,
        updatedAt: now,
        game: GameSession.hop,
        date: date,
        slot: slot,
        score: 500,
        motes: 30,
        durationSeconds: 60,
      ),
    );
  }
}

/// Lets background evaluations finish and re-derives the balance.
Future<void> settleRewards(Harness h) async {
  await h.settle();
  await h.achievements.evaluate();
  await h.boss.load();
  await h.rewards.load();
}

Future<List<Habit>> threeHabits(Harness h) async => [
  for (final name in ['Walk', 'Read', 'Stretch'])
    await h.habits.addHabit(
      name: name,
      category: HabitCategory.fitness,
      schedule: HabitSchedule.daily,
    ),
];

Future<void> completeAll(Harness h, List<Habit> habits) async {
  for (final habit in habits) {
    await h.habits.completeToday(h.habits.habitByUid(habit.uid)!);
  }
}

void main() {
  group('rewarded plays', () {
    late Harness h;

    setUp(() async => h = await Harness.create());

    test('pay only up to min(3, daily quests done)', () async {
      final rewards = h.rewards;
      expect(rewards.playsAllowedToday.value, 0);
      final none = await rewards.recordPlay(
        game: GameSession.hop,
        score: 10,
        durationSeconds: 40,
      );
      expect(none.rewarded, isFalse);
      expect(none.motes, 0);
      expect(none.reason, UnrewardedReason.noPlaysLeft);
      expect(await h.rewardsRepo.allSessions(), isEmpty);

      h.dailyQuestsDone.value = 2;
      expect(rewards.playsAllowedToday.value, 2);
      final first = await rewards.recordPlay(
        game: GameSession.hop,
        score: 10,
        durationSeconds: 40,
      );
      expect(first.rewarded, isTrue);
      expect(first.slot, 1);
      expect(first.motes, 15, reason: '5 + score');
      final second = await rewards.recordPlay(
        game: GameSession.breathe,
        score: 0,
        durationSeconds: 60,
      );
      expect(second.slot, 2);
      expect(second.motes, MotePolicy.v1.breatheMotes);
      expect(rewards.playsUsedToday.value, 2);
      expect(rewards.playsLeftToday, 0);
      final third = await rewards.recordPlay(
        game: GameSession.hop,
        score: 10,
        durationSeconds: 40,
      );
      expect(third.rewarded, isFalse);
      expect(third.reason, UnrewardedReason.noPlaysLeft);

      h.dailyQuestsDone.value = 7;
      expect(rewards.playsAllowedToday.value, 3, reason: 'at most 3');
      final big = await rewards.recordPlay(
        game: GameSession.hop,
        score: 250000,
        durationSeconds: 99999,
      );
      expect(big.slot, 3);
      expect(big.motes, 30, reason: 'capped per play');
      final fourth = await rewards.recordPlay(
        game: GameSession.hop,
        score: 10,
        durationSeconds: 40,
      );
      expect(fourth.rewarded, isFalse);
      expect(fourth.reason, UnrewardedReason.allUsed);

      final sessions = rewards.sessionsToday.value;
      expect(sessions.map((s) => s.slot), [1, 2, 3]);
      expect(sessions.last.score, RewardsRepository.maxScore);
      expect(sessions.last.durationSeconds, 3600);

      await settleRewards(h);
      // 15 + 15 + 30 from plays, plus the bronze "first play" achievement.
      expect(rewards.balance.value.earned, 60 + 10);
      expect(rewards.motes, 70);
      expect(h.totalXp, 0, reason: 'plays never pay XP');
      expect(h.xp.allEntries, isEmpty);

      // A new day brings fresh plays.
      h.advanceDays(1);
      await h.rewards.load();
      expect(rewards.playsUsedToday.value, 0);
      expect(rewards.playsLeftToday, 3);
    });

    test('unknown games are refused', () async {
      h.dailyQuestsDone.value = 1;
      await expectLater(
        h.rewards.recordPlay(game: 'slots', score: 1, durationSeconds: 1),
        throwsArgumentError,
      );
    });
  });

  group('shop', () {
    late Harness h;

    setUp(() async {
      h = await Harness.create();
      await earnPastPlays(h, 1);
      await earnPastPlays(h, 2);
      await settleRewards(h);
    });

    test('purchases check balance, rank and ownership', () async {
      final rewards = h.rewards;
      expect(rewards.motes, 180 + 10, reason: 'plays + first play');
      expect(
        await rewards.purchase(ShopItemId.cape),
        PurchaseResult.rankLocked,
      );
      expect(await rewards.purchase(ShopItemId.koi), PurchaseResult.rankLocked);

      expect(await rewards.purchase(ShopItemId.bandana), PurchaseResult.ok);
      expect(rewards.owns(ShopItemId.bandana), isTrue);
      expect(
        rewards.equipped.value[AccessorySlot.neck],
        ShopItemId.bandana,
        reason: 'worn right away: the slot was empty',
      );
      expect(rewards.balance.value.spent, 120);
      expect(
        await rewards.purchase(ShopItemId.bandana),
        PurchaseResult.alreadyOwned,
      );
      expect(await rewards.purchase(ShopItemId.bell), PurchaseResult.notEnough);
      expect(rewards.unfunded.value, isEmpty);

      await settleRewards(h);
      expect(
        h.achievements.earnedIds.value,
        contains(AchievementId.firstPurchase),
      );
      expect(rewards.motes, 190 - 120 + 10);
      expect(h.totalXp, 0, reason: 'the shop never touches XP');
    });

    test('equipping, unequipping and hiding are synced settings', () async {
      final rewards = h.rewards;
      await earnPastPlays(h, 3);
      await settleRewards(h);
      expect(
        await rewards.equip(ShopItemId.bandana),
        isFalse,
        reason: 'not owned',
      );
      expect(await rewards.purchase(ShopItemId.bandana), PurchaseResult.ok);
      expect(await rewards.purchase(ShopItemId.stonePath), PurchaseResult.ok);

      await rewards.unequip(AccessorySlot.neck);
      expect(rewards.equipped.value, isEmpty);
      expect(await rewards.equip(ShopItemId.stonePath), isFalse);
      expect(await rewards.equip(ShopItemId.bandana), isTrue);
      expect(await h.kv.readString(StorageKeys.pipEquipNeck), 'bandana');

      expect(rewards.visibleDecorations, [ShopItemId.stonePath]);
      await rewards.setDecorationHidden(ShopItemId.stonePath, true);
      expect(rewards.visibleDecorations, isEmpty);
      expect(await h.kv.readString(StorageKeys.groveHidden), 'stonePath');

      // Settings survive a reload; unknown or unowned ids are dropped.
      h.kvValues.values[StorageKeys.pipEquipBack] = 'cape';
      await rewards.load();
      expect(rewards.equipped.value, {AccessorySlot.neck: ShopItemId.bandana});
      expect(rewards.hiddenDecorations.value, {ShopItemId.stonePath});
    });
  });

  group('achievements', () {
    late Harness h;

    setUp(() async => h = await Harness.create());

    test('unlock once, pay once and are announced once', () async {
      final habit = (await threeHabits(h)).first;
      await h.habits.completeToday(habit);
      await settleRewards(h);

      final achievements = h.achievements;
      expect(achievements.justUnlocked.value, [AchievementId.firstHabit]);
      expect(achievements.unlocked.value.single.ref, 'firstHabit');
      expect(h.rewards.motes, 10);

      await achievements.evaluate();
      await achievements.load();
      await achievements.evaluate();
      expect(achievements.unlocked.value, hasLength(1));
      expect(achievements.justUnlocked.value, [AchievementId.firstHabit]);
      achievements.acknowledge();
      expect(achievements.justUnlocked.value, isEmpty);

      // Unlocks are add-only: undoing the completion keeps it.
      final dates = await h.habitRepo.uncomplete(
        habitUid: habit.uid,
        date: h.clock.today(),
        nowIso: h.clock.nowUtcIso(),
      );
      await h.xp.reconcileDays(dates);
      await settleRewards(h);
      expect(achievements.earnedIds.value, {AchievementId.firstHabit});
      expect(h.rewards.motes, 10);
      expect(h.totalXp, 0);
    });

    test('streak titles can be chosen once earned', () async {
      final habit = (await threeHabits(h)).first;
      expect(await h.achievements.setTitle(AchievementId.streak7), isFalse);
      for (var day = 0; day < 7; day++) {
        await h.habits.completeToday(h.habits.habitByUid(habit.uid)!);
        if (day < 6) h.advanceDays(1);
      }
      await settleRewards(h);

      final achievements = h.achievements;
      expect(achievements.titles.value, [AchievementId.streak7]);
      expect(achievements.facts.value.bestHabitStreak, 7);
      expect(await achievements.setTitle(AchievementId.streak7), isTrue);
      expect(achievements.selectedTitle.value, AchievementId.streak7);
      expect(await h.kv.readString(StorageKeys.profileTitle), 'streak7');
      expect(await achievements.setTitle(AchievementId.firstHabit), isFalse);
      expect(await achievements.setTitle(null), isTrue);
      expect(achievements.selectedTitle.value, isNull);
    });

    test('progress from before the first load unlocks silently', () async {
      h.achievements.dispose(); // an older build: nothing was recorded
      final habit = (await threeHabits(h)).first;
      await h.habits.completeToday(habit);
      await h.settle();
      expect(await h.rewardsRepo.unlocks(), isEmpty);

      final fresh = AchievementsController(
        repository: h.rewardsRepo,
        xp: h.xp,
        rewards: h.rewards,
        habits: h.habits,
        clock: h.clock,
        kv: h.kv,
        ownerUid: h.ownerUid,
        debounce: const Duration(hours: 1),
      );
      await fresh.load();
      expect(fresh.earnedIds.value, {AchievementId.firstHabit});
      expect(fresh.justUnlocked.value, isEmpty);

      h.dailyQuestsDone.value = 1;
      await h.rewards.recordPlay(
        game: GameSession.breathe,
        score: 0,
        durationSeconds: 60,
      );
      await fresh.evaluate();
      expect(fresh.justUnlocked.value, [AchievementId.firstPlay]);
      fresh.dispose();
    });
  });

  group('weekly boss', () {
    late Harness h;

    // Monday of 2026-W39.
    setUp(() async => h = await Harness.create(now: DateTime(2026, 9, 21, 9)));

    test('takes capped damage from real actions; a defeat pays once', () async {
      final boss = h.boss;
      expect(boss.state.value.week.key, '2026-W39');
      expect(boss.state.value.hp, 100);

      for (var i = 0; i < 3; i++) {
        await h.health.addFood(name: 'Snack $i', calories: 100, protein: 2);
      }
      expect(boss.state.value.hp, 100 - 8, reason: '2 food hits a day');
      expect(boss.unseenHits.value, hasLength(2));
      await boss.markSeen();
      expect(boss.unseenHits.value, isEmpty);

      final habits = await threeHabits(h);
      await completeAll(h, habits);
      expect(boss.state.value.hp, 70, reason: '30 damage a day at most');
      expect(boss.state.value.hits.map((hit) => hit.damage), [4, 4, 10, 10, 2]);
      expect(boss.unseenHits.value, hasLength(3));

      for (var day = 1; day <= 3; day++) {
        h.advanceDays(1);
        await completeAll(h, habits);
      }
      await settleRewards(h);
      final state = boss.state.value;
      expect(state.defeated, isTrue);
      expect(state.defeatedOn, LocalDate(2026, 9, 24));

      final bossUnlocks = [
        for (final u in await h.rewardsRepo.unlocks())
          if (u.isBoss) u,
      ];
      expect(bossUnlocks.single.uid, 'boss:2026-W39');
      expect(bossUnlocks.single.motes, 50);
      expect(bossUnlocks.single.bossId, state.boss.id.name);
      expect(bossUnlocks.single.date, LocalDate(2026, 9, 24));

      // More actions and re-evaluation never pay twice.
      h.advanceDays(1);
      await completeAll(h, habits);
      await settleRewards(h);
      expect([
        for (final u in await h.rewardsRepo.unlocks())
          if (u.isBoss) u,
      ], hasLength(1));
      final unlockMotes = (await h.rewardsRepo.unlocks()).fold(
        0,
        (sum, u) => sum + u.motes,
      );
      expect(h.rewards.motes, unlockMotes, reason: 'boss + achievements');
      expect(h.achievements.earnedIds.value, contains(AchievementId.firstBoss));

      // XP comes from the actions alone.
      final xpBefore = h.totalXp;
      await h.xp.load();
      expect(h.totalXp, xpBefore);
      expect(h.xp.allEntries.every((e) => e.kind != null), isTrue);
      expect(xpBefore, 15 * 10 + 3 * 5, reason: 'habits + food only');

      // A new week brings a new boss; last week's stays defeated.
      h.advanceDays(3); // Monday 2026-09-28
      boss.refresh();
      expect(boss.state.value.week.key, '2026-W40');
      expect(boss.state.value.hp, 100);
      expect(boss.lastWeek.value.defeated, isTrue);
      expect(boss.unseenHits.value, isEmpty);
    });
  });

  group('across devices', () {
    late MemorySyncRemote server;
    late Harness phone;
    late Harness tablet;

    setUp(() async {
      server = MemorySyncRemote();
      phone = await Harness.create(remote: server, signedInAs: uid);
      tablet = await Harness.create(remote: server, signedInAs: uid);
    });

    Future<void> sync() async {
      for (var round = 0; round < 2; round++) {
        await phone.sync.pushAll();
        await tablet.sync.pushAll();
        await settleAll([phone, tablet]);
        await settleRewards(phone);
        await settleRewards(tablet);
      }
    }

    test(
      'spending the same motes offline: both agree, one is unfunded',
      () async {
        await earnPastPlays(phone, 1);
        await earnPastPlays(phone, 2);
        await sync();
        expect(phone.rewards.motes, 190);
        expect(tablet.rewards.motes, 190);

        phone.online.value = false;
        tablet.online.value = false;
        phone.advanceMinutes(5);
        tablet.advanceMinutes(7);
        expect(
          await phone.rewards.purchase(ShopItemId.bench),
          PurchaseResult.ok,
        );
        expect(
          await tablet.rewards.purchase(ShopItemId.flowerBed),
          PurchaseResult.ok,
        );

        phone.online.value = true;
        tablet.online.value = true;
        await sync();

        for (final device in [phone, tablet]) {
          final rewards = device.rewards;
          expect(rewards.owned, {ShopItemId.bench}, reason: 'bought first');
          expect(rewards.unfunded.value.single.itemId, 'flowerBed');
          expect(rewards.isUnfunded(ShopItemId.flowerBed), isTrue);
          // 180 plays + first play + first purchase, minus the bench.
          expect(rewards.balance.value.earned, 200);
          expect(rewards.motes, 50);
          expect(device.totalXp, 0);
        }
        expect(server.countIn(uid, 'purchases'), 2, reason: 'nothing deleted');
        expect(server.countIn(uid, 'unlocks'), 2);

        // Earning enough later funds it by itself.
        await earnPastPlays(tablet, 3);
        await sync();
        for (final device in [phone, tablet]) {
          expect(device.rewards.owned, {
            ShopItemId.bench,
            ShopItemId.flowerBed,
          });
          expect(device.rewards.unfunded.value, isEmpty);
          expect(device.rewards.motes, 290 - 150 - 120);
        }
      },
    );

    test('an achievement earned on both devices is one unlock', () async {
      final habit = (await threeHabits(phone)).first;
      await sync();

      phone.online.value = false;
      tablet.online.value = false;
      phone.advanceMinutes(5);
      tablet.advanceMinutes(7);
      await phone.habits.completeToday(phone.habits.habitByUid(habit.uid)!);
      await tablet.habits.completeToday(tablet.habits.habitByUid(habit.uid)!);
      await settleRewards(phone);
      await settleRewards(tablet);
      expect(phone.achievements.justUnlocked.value, [AchievementId.firstHabit]);

      phone.online.value = true;
      tablet.online.value = true;
      await sync();

      expect(server.countIn(uid, 'unlocks'), 1);
      for (final device in [phone, tablet]) {
        expect(device.achievements.unlocked.value, hasLength(1));
        expect(device.rewards.motes, 10);
        expect(device.totalXp, 10);
      }
    });

    test('signing out resets rewards; signing in restores them', () async {
      await earnPastPlays(phone, 1);
      await earnPastPlays(phone, 2);
      await sync();
      await phone.rewards.purchase(ShopItemId.bandana);
      await phone.boss.markSeen();
      await sync();
      expect(phone.rewards.motes, 190 - 120 + 10);

      await phone.sync.suspend();
      await phone.scope.wipe();
      await phone.xp.load();
      phone.cloudUid.value = null;
      phone.sync.resume();
      await phone.reloadAll();
      await phone.settle();

      expect(phone.rewards.motes, 0);
      expect(phone.rewards.owned, isEmpty);
      expect(phone.rewards.equipped.value, isEmpty);
      expect(phone.achievements.unlocked.value, isEmpty);
      expect(await phone.rewardsRepo.unlocks(), isEmpty);
      expect(await phone.kv.readString(StorageKeys.bossSeen), isNull);

      phone.cloudUid.value = uid;
      await sync();
      expect(phone.rewards.owned, {ShopItemId.bandana});
      expect(
        phone.rewards.equipped.value[AccessorySlot.neck],
        ShopItemId.bandana,
      );
      expect(phone.rewards.motes, 190 - 120 + 10);
      expect(await phone.rewardsRepo.unlocks(), hasLength(2));
    });
  });
}
