import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/account/local_data_scope.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';
import 'package:leveling_solo/features/rewards/data/game_session.dart';
import 'package:leveling_solo/features/rewards/data/purchase.dart';
import 'package:leveling_solo/features/rewards/data/unlock.dart';

import '../support/harness.dart';
import '../support/memory_remote.dart';

const uid = 'user-1';

GameSession play(
  Harness h, {
  int slot = 1,
  int score = 1200,
  int motes = 12,
  String game = GameSession.hop,
}) {
  final now = h.clock.nowUtcIso();
  final date = h.clock.today();
  return GameSession(
    uid: GameSession.uidFor(date, slot),
    ownerUid: h.ownerUid(),
    createdAt: now,
    updatedAt: now,
    game: game,
    date: date,
    slot: slot,
    score: score,
    motes: motes,
    durationSeconds: 95,
  );
}

Unlock achievement(Harness h, String id, {int motes = 25}) {
  final now = h.clock.nowUtcIso();
  return Unlock(
    uid: Unlock.achievementUid(id),
    ownerUid: h.ownerUid(),
    createdAt: now,
    updatedAt: now,
    kind: Unlock.kindAchievement,
    ref: id,
    date: h.clock.today(),
    motes: motes,
  );
}

Unlock bossDefeat(Harness h, String week, String bossId) {
  final now = h.clock.nowUtcIso();
  return Unlock(
    uid: Unlock.bossUid(week),
    ownerUid: h.ownerUid(),
    createdAt: now,
    updatedAt: now,
    kind: Unlock.kindBoss,
    ref: week,
    bossId: bossId,
    date: h.clock.today(),
    motes: 60,
  );
}

Purchase buy(Harness h, String itemId, {int price = 120}) {
  final now = h.clock.nowUtcIso();
  return Purchase(
    uid: Purchase.uidFor(itemId),
    ownerUid: h.ownerUid(),
    createdAt: now,
    updatedAt: now,
    itemId: itemId,
    price: price,
    date: h.clock.today(),
  );
}

void main() {
  group('RewardsRepository (one device)', () {
    late Harness h;

    setUp(() async => h = await Harness.create());

    test('records round-trip', () async {
      final repo = h.rewardsRepo;
      final today = h.clock.today();
      expect(await repo.recordSession(play(h, slot: 2)), isTrue);
      await repo.recordSession(play(h, game: GameSession.breathe, score: 40));
      await repo.addUnlock(achievement(h, 'first_steps'));
      await repo.addUnlock(bossDefeat(h, '2026-W39', 'sloth'));
      await repo.addPurchase(buy(h, 'lantern'));

      final sessions = await repo.sessionsOn(today);
      expect(sessions.map((s) => s.slot), [1, 2]);
      expect(sessions.first.game, GameSession.breathe);
      expect(sessions.first.score, 40);
      expect(sessions.last.uid, 'play:2026-09-25:2');
      expect(sessions.last.motes, 12);
      expect(sessions.last.durationSeconds, 95);
      expect(await repo.sessionsOn(today.addDays(1)), isEmpty);
      expect(await repo.allSessions(), hasLength(2));

      final unlocks = await repo.unlocks();
      final boss = unlocks.firstWhere((u) => u.isBoss);
      expect(boss.uid, 'boss:2026-W39');
      expect(boss.bossId, 'sloth');
      expect(unlocks.firstWhere((u) => u.isAchievement).bossId, isNull);

      final purchase = (await repo.purchases()).single;
      expect(purchase.uid, 'item:lantern');
      expect(purchase.price, 120);
      expect(purchase.date, today);
    });

    test('unlocks and purchases are idempotent', () async {
      final repo = h.rewardsRepo;
      expect(await repo.addUnlock(achievement(h, 'first_steps')), isTrue);
      h.advanceMinutes(1);
      expect(
        await repo.addUnlock(achievement(h, 'first_steps', motes: 99)),
        isFalse,
      );
      expect((await repo.unlocks()).single.motes, 25);

      expect(await repo.addPurchase(buy(h, 'lantern')), isTrue);
      expect(await repo.addPurchase(buy(h, 'lantern')), isFalse);
      expect(await repo.purchases(), hasLength(1));

      // A dropped purchase can be bought again.
      await repo.removePurchase('item:lantern', h.clock.nowUtcIso());
      expect(await repo.purchases(), isEmpty);
      expect(await repo.addPurchase(buy(h, 'lantern', price: 150)), isTrue);
      expect((await repo.purchases()).single.price, 150);
    });

    test('a taken play slot keeps its first play', () async {
      final repo = h.rewardsRepo;
      await repo.recordSession(play(h, score: 10));
      h.advanceMinutes(3);
      expect(await repo.recordSession(play(h, score: 999)), isFalse);
      expect((await repo.allSessions()).single.score, 10);
    });

    test('records the cloud would reject are refused up front', () async {
      final repo = h.rewardsRepo;
      final ok = play(h);
      GameSession withSlot(int slot) => GameSession(
        uid: GameSession.uidFor(ok.date, slot),
        ownerUid: ok.ownerUid,
        createdAt: ok.createdAt,
        updatedAt: ok.updatedAt,
        game: ok.game,
        date: ok.date,
        slot: slot,
        score: ok.score,
        motes: ok.motes,
        durationSeconds: ok.durationSeconds,
      );
      await expectLater(repo.recordSession(withSlot(4)), throwsArgumentError);
      await expectLater(
        repo.recordSession(play(h, motes: 31)),
        throwsArgumentError,
      );
      await expectLater(
        repo.recordSession(play(h, game: 'slots')),
        throwsArgumentError,
      );
      await expectLater(
        repo.addPurchase(buy(h, 'lantern', price: 0)),
        throwsArgumentError,
      );
      expect(await repo.allSessions(), isEmpty);
    });

    test('revision moves on every write', () async {
      final repo = h.rewardsRepo;
      final start = repo.revision.value;
      await repo.recordSession(play(h));
      await repo.addUnlock(achievement(h, 'first_steps'));
      await repo.addPurchase(buy(h, 'lantern'));
      expect(repo.revision.value, start + 3);
      await repo.addPurchase(buy(h, 'lantern'));
      expect(repo.revision.value, start + 3, reason: 'no-op');
    });

    test('rewards never change XP', () async {
      await h.health.addFood(name: 'Dal', calories: 300, protein: 12);
      final xpBefore = h.totalXp;
      final entriesBefore = h.xp.allEntries.length;

      await h.rewardsRepo.recordSession(play(h, motes: 30));
      await h.rewardsRepo.addUnlock(achievement(h, 'first_steps', motes: 100));
      await h.rewardsRepo.addUnlock(bossDefeat(h, '2026-W39', 'sloth'));
      await h.rewardsRepo.addPurchase(buy(h, 'lantern'));
      await h.xp.reconcileDay(h.clock.today());
      await h.xp.load();

      expect(h.totalXp, xpBefore);
      expect(h.xp.allEntries, hasLength(entriesBefore));
    });

    test('the new tables are wiped with the rest of local data', () async {
      expect(
        LocalDataScope.syncedTables,
        containsAll(['game_sessions', 'unlocks', 'purchases']),
      );
      await h.rewardsRepo.recordSession(play(h));
      await h.rewardsRepo.addUnlock(achievement(h, 'first_steps'));
      await h.rewardsRepo.addPurchase(buy(h, 'lantern'));

      await h.scope.wipe();

      expect(await h.rewardsRepo.allSessions(), isEmpty);
      expect(await h.rewardsRepo.unlocks(), isEmpty);
      expect(await h.rewardsRepo.purchases(), isEmpty);
      expect(await h.rewardsRepo.collectPending(), isEmpty);
    });
  });

  group('undo (restore)', () {
    late Harness h;

    setUp(() async => h = await Harness.create());

    test('restoring a deleted food entry brings back its XP', () async {
      await h.health.addFood(name: 'Dal', calories: 300, protein: 12);
      final entry = h.health.todayFood.value.single;
      expect(h.totalXp, 5);

      await h.health.deleteFood(entry);
      expect(h.totalXp, 0);

      final dates = await h.healthRepo.restoreFood(
        entry.uid,
        h.clock.nowUtcIso(),
      );
      expect(dates, {entry.date});
      await h.xp.reconcileDays(dates);
      await h.health.load();

      expect(h.health.todayFood.value.single.uid, entry.uid);
      expect(h.totalXp, 5);
      expect(
        await h.healthRepo.restoreFood(entry.uid, h.clock.nowUtcIso()),
        isEmpty,
        reason: 'already live',
      );
    });

    test('activities and transactions restore too', () async {
      final now = h.clock.nowUtcIso();
      expect(await h.healthRepo.restoreActivity('missing', now), isEmpty);
      expect(await h.financeRepo.restoreTransaction('missing', now), isEmpty);

      await h.finances.addTransaction(
        category: FinanceCategory.food,
        amount: Money.fromMajor(250, 'INR'),
      );
      final t = h.finances.recentTransactions.value.single;
      final xpWith = h.totalXp;
      await h.finances.deleteTransaction(t);
      expect(h.totalXp, lessThan(xpWith));

      final dates = await h.financeRepo.restoreTransaction(t.uid, now);
      await h.xp.reconcileDays(dates);
      expect(dates, {t.date});
      expect(h.totalXp, xpWith);
    });

    test('a habit completion can be undone and restored', () async {
      final habit = await h.habits.addHabit(
        name: 'Walk',
        category: HabitCategory.fitness,
        schedule: HabitSchedule.daily,
      );
      await h.habits.completeToday(habit);
      expect(h.totalXp, 10);
      final today = h.clock.today();

      final undone = await h.habitRepo.uncomplete(
        habitUid: habit.uid,
        date: today,
        nowIso: h.clock.nowUtcIso(),
      );
      expect(undone, {today});
      await h.xp.reconcileDays(undone);
      await h.habits.load();
      expect(h.totalXp, 0);
      expect(h.habits.statsFor(habit).doneToday, isFalse);
      expect(
        await h.habitRepo.uncomplete(
          habitUid: habit.uid,
          date: today,
          nowIso: h.clock.nowUtcIso(),
        ),
        isEmpty,
      );

      final restored = await h.habitRepo.restoreCompletion(
        habitUid: habit.uid,
        date: today,
        nowIso: h.clock.nowUtcIso(),
      );
      await h.xp.reconcileDays(restored);
      await h.habits.load();
      expect(h.totalXp, 10);
      expect(h.habits.statsFor(habit).doneToday, isTrue);
    });

    test('an archived habit can be brought back', () async {
      final habit = await h.habits.addHabit(
        name: 'Stretch',
        category: HabitCategory.fitness,
        schedule: HabitSchedule.daily,
      );
      await h.habits.archiveHabit(habit);
      expect((await h.habitRepo.archivedHabits()).single.uid, habit.uid);

      final back = await h.habitRepo.setArchived(
        habit.uid,
        archived: false,
        nowIso: h.clock.nowUtcIso(),
      );
      expect(back?.archived, isFalse);
      expect(await h.habitRepo.archivedHabits(), isEmpty);
      expect((await h.habitRepo.activeHabits()).single.uid, habit.uid);
    });

    test('a deleted quest comes back with its milestones and XP', () async {
      await h.custom.addQuest(title: 'Learn piano', milestones: ['Scales']);
      final quest = h.custom.activeQuests.value.single;
      h.advanceMinutes(1);
      await h.custom.addMilestone(quest, 'Chords');
      final milestones = h.custom.milestonesByQuest.value[quest.uid]!;
      // A milestone deleted on its own before the quest stays deleted.
      h.advanceMinutes(1);
      await h.custom.deleteMilestone(
        milestones.firstWhere((m) => m.title == 'Chords'),
      );
      await h.custom.toggleMilestone(
        h.custom.milestonesByQuest.value[quest.uid]!.single,
      );
      final xpWith = h.totalXp;
      expect(xpWith, greaterThan(0));

      h.advanceMinutes(1);
      await h.custom.deleteQuest(quest);
      expect(h.totalXp, 0);

      final now = h.clock.nowUtcIso();
      final dates = {
        ...await h.customRepo.restoreQuest(quest.uid, now),
        ...await h.levels.restoreForSubject(
          LevelDomain.quest,
          quest.uid,
          nowIso: now,
        ),
      };
      await h.xp.reconcileDays(dates);
      await h.custom.load();

      expect(h.custom.activeQuests.value.single.uid, quest.uid);
      expect(h.custom.milestonesByQuest.value[quest.uid]!.map((m) => m.title), [
        'Scales',
      ]);
      expect(h.totalXp, xpWith);
      expect(await h.customRepo.restoreQuest(quest.uid, now), isEmpty);
    });
  });

  group('sync between devices', () {
    late MemorySyncRemote server;
    late Harness phone;
    late Harness tablet;

    setUp(() async {
      server = MemorySyncRemote();
      phone = await Harness.create(remote: server, signedInAs: uid);
      tablet = await Harness.create(remote: server, signedInAs: uid);
    });

    Future<void> sync() async {
      await phone.sync.pushAll();
      await tablet.sync.pushAll();
      await settleAll([phone, tablet]);
    }

    test('the same play slot on two devices is one document', () async {
      phone.online.value = false;
      tablet.online.value = false;
      phone.advanceMinutes(5);
      tablet.advanceMinutes(7);
      await phone.rewardsRepo.recordSession(play(phone, score: 300));
      await tablet.rewardsRepo.recordSession(play(tablet, score: 700));

      phone.online.value = true;
      tablet.online.value = true;
      await sync();

      expect(server.countIn(uid, 'game_sessions'), 1, reason: 'one slot');
      expect(server.countIn(uid, 'xp_ledger'), 0, reason: 'plays earn no XP');
      final id = GameSession.uidFor(phone.clock.today(), 1);
      expect(server.document(uid, 'game_sessions', id)?['score'], 700);
      for (final device in [phone, tablet]) {
        final sessions = await device.rewardsRepo.allSessions();
        expect(sessions.single.score, 700, reason: 'the later play wins');
        expect(device.totalXp, 0);
      }
    });

    test('unlocks and purchases sync, removals too', () async {
      await phone.rewardsRepo.addUnlock(achievement(phone, 'first_steps'));
      await phone.rewardsRepo.addPurchase(buy(phone, 'lantern'));
      final tabletRevision = tablet.rewardsRepo.revision.value;
      await sync();

      expect((await tablet.rewardsRepo.unlocks()).single.ref, 'first_steps');
      expect((await tablet.rewardsRepo.purchases()).single.itemId, 'lantern');
      expect(tablet.rewardsRepo.revision.value, greaterThan(tabletRevision));
      expect(
        await tablet.rewardsRepo.addUnlock(achievement(tablet, 'first_steps')),
        isFalse,
        reason: 'already earned on the phone',
      );

      tablet.advanceMinutes(1);
      await tablet.rewardsRepo.removePurchase(
        'item:lantern',
        tablet.clock.nowUtcIso(),
      );
      await sync();
      expect(await phone.rewardsRepo.purchases(), isEmpty);
      expect(
        server.document(uid, 'purchases', 'item:lantern')?['deleted_at'],
        isNotNull,
      );
    });

    test('a restore made in the same instant as the delete syncs', () async {
      await phone.health.addFood(name: 'Poha', calories: 200, protein: 5);
      await sync();
      final entry = tablet.health.todayFood.value.single;

      // Delete and undo without the clock moving.
      await phone.health.deleteFood(phone.health.todayFood.value.single);
      await sync();
      expect(tablet.health.todayFood.value, isEmpty);
      expect(tablet.totalXp, 0);

      final dates = await phone.healthRepo.restoreFood(
        entry.uid,
        phone.clock.nowUtcIso(),
      );
      await phone.xp.reconcileDays(dates);
      await sync();

      expect(tablet.health.todayFood.value.single.uid, entry.uid);
      expect(tablet.totalXp, 5);
      expect(phone.totalXp, 5);
    });

    test('signing out wipes rewards; signing in restores them', () async {
      await phone.rewardsRepo.recordSession(play(phone));
      await phone.rewardsRepo.addPurchase(buy(phone, 'lantern'));
      await sync();

      await phone.sync.suspend();
      await phone.scope.wipe();
      phone.cloudUid.value = null;
      phone.sync.resume();
      expect(await phone.rewardsRepo.allSessions(), isEmpty);
      expect(await phone.rewardsRepo.purchases(), isEmpty);

      phone.cloudUid.value = uid;
      await sync();
      expect(await phone.rewardsRepo.allSessions(), hasLength(1));
      expect((await phone.rewardsRepo.purchases()).single.itemId, 'lantern');
    });

    test('guest rewards are adopted on sign-in', () async {
      final guest = await Harness.create(remote: server);
      await guest.rewardsRepo.addUnlock(achievement(guest, 'first_steps'));
      expect(server.documentCount, 0);

      guest.cloudUid.value = uid;
      await settleAll([guest, phone, tablet]);

      expect(
        server.document(uid, 'unlocks', 'ach:first_steps')?['owner_uid'],
        uid,
      );
      expect((await phone.rewardsRepo.unlocks()).single.ref, 'first_steps');
    });
  });
}
