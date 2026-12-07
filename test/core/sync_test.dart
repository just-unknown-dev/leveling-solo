import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/features/habits/domain/habit_framework.dart';

import '../support/harness.dart';
import '../support/memory_remote.dart';

const uid = 'user-1';

void main() {
  late MemorySyncRemote server;
  late Harness phone;
  late Harness tablet;

  setUp(() async {
    server = MemorySyncRemote();
    phone = await Harness.create(remote: server, signedInAs: uid);
    tablet = await Harness.create(remote: server, signedInAs: uid);
  });

  Future<void> sync() => settleAll([phone, tablet]);

  test('records created on one device appear on the other', () async {
    await phone.habits.addHabit(
      name: 'Read',
      category: HabitCategory.learning,
      schedule: HabitSchedule.daily,
    );
    await phone.health.addFood(name: 'Dal', calories: 300, protein: 12);
    await sync();

    expect(tablet.habits.habits.value.single.name, 'Read');
    expect(tablet.health.todayFood.value.single.name, 'Dal');
    expect(tablet.totalXp, phone.totalXp, reason: 'XP re-derived locally');
    expect(
      server.document(
        uid,
        'habits',
        phone.habits.habits.value.single.uid,
      )?['env'],
      'TEST',
    );
  });

  test(
    'the same habit completed offline on both devices counts once',
    () async {
      await phone.habits.addHabit(
        name: 'Walk',
        category: HabitCategory.fitness,
        schedule: HabitSchedule.daily,
      );
      await sync();
      final habit = tablet.habits.habits.value.single;

      phone.online.value = false;
      tablet.online.value = false;
      phone.advanceMinutes(5);
      tablet.advanceMinutes(7);
      await phone.habits.completeToday(phone.habits.habitByUid(habit.uid)!);
      await tablet.habits.completeToday(habit);

      phone.online.value = true;
      tablet.online.value = true;
      await sync();

      for (final device in [phone, tablet]) {
        final stats = device.habits.statsFor(
          device.habits.habitByUid(habit.uid)!,
        );
        expect(stats.doneToday, isTrue);
        expect(stats.currentStreak, 1);
        expect(device.totalXp, 10, reason: 'one completion, one award');
      }
    },
  );

  test('going offline and straight back online stays connected', () async {
    // Listeners run as each write happens, so the reconnect is decided
    // before the disconnect queued by the first flip has run.
    tablet.online.value = false;
    tablet.online.value = true;
    await sync();

    await phone.habits.addHabit(
      name: 'Stretch',
      category: HabitCategory.fitness,
      schedule: HabitSchedule.daily,
    );
    await sync();
    expect(tablet.habits.habits.value.single.name, 'Stretch');
  });

  test('deleting on one device removes it everywhere (and its XP)', () async {
    await phone.health.addFood(name: 'Samosa', calories: 250, protein: 4);
    await sync();
    expect(tablet.totalXp, 5);

    tablet.advanceMinutes(1);
    await tablet.health.deleteFood(tablet.health.todayFood.value.single);
    await sync();

    expect(phone.health.todayFood.value, isEmpty);
    expect(phone.totalXp, 0);
  });

  test('the later edit wins', () async {
    final habit = await phone.habits.addHabit(
      name: 'Meditate',
      category: HabitCategory.mindfulness,
      schedule: HabitSchedule.daily,
    );
    await sync();

    phone.advanceMinutes(1);
    await phone.habits.editHabit(habit.copyWith(name: 'Meditate 5 min'));
    tablet.advanceMinutes(2);
    await tablet.habits.editHabit(
      tablet.habits.habitByUid(habit.uid)!.copyWith(name: 'Breathe'),
    );
    await sync();

    expect(phone.habits.habitByUid(habit.uid)!.name, 'Breathe');
    expect(tablet.habits.habitByUid(habit.uid)!.name, 'Breathe');
  });

  test('settings merge field by field', () async {
    await phone.health.setTargets(calories: 2200, protein: 110);
    await phone.sync.pushAll();
    await sync();
    expect(tablet.health.calorieTarget.value, 2200);

    await Future<void>.delayed(const Duration(milliseconds: 5));
    await tablet.finances.setCurrency('USD');
    await tablet.sync.pushAll();
    await sync();
    expect(phone.finances.currencyCode.value, 'USD');
    expect(phone.health.calorieTarget.value, 2200);
  });

  test('uploads failing on the server stay queued and retry', () async {
    server.failWrites = true;
    await phone.health.addFood(name: 'Poha', calories: 200, protein: 5);
    await sync();
    expect(server.documentCount, 0);
    expect(await phone.healthRepo.collectPending(), isNotEmpty);

    server.failWrites = false;
    await phone.sync.pushAll();
    await sync();
    expect(tablet.health.todayFood.value.single.name, 'Poha');
    expect(await phone.healthRepo.collectPending(), isEmpty);
  });

  test('guest data is adopted when the guest signs in', () async {
    final guest = await Harness.create(remote: server);
    await guest.health.addFood(name: 'Idli', calories: 150, protein: 6);
    expect(server.documentCount, 0, reason: 'guests do not sync');

    guest.cloudUid.value = uid;
    await settleAll([guest, phone, tablet]);

    expect(phone.health.todayFood.value.single.name, 'Idli');
    final pending = await guest.healthRepo.collectPending();
    expect(pending, isEmpty);
    expect(
      server.document(
        uid,
        'food_entries',
        guest.health.todayFood.value.single.uid,
      )?['owner_uid'],
      uid,
    );
  });

  test('signing out wipes the device but keeps the cloud copy', () async {
    await phone.health.addFood(name: 'Upma', calories: 220, protein: 6);
    await phone.health.setTargets(calories: 1800, protein: 90);
    await sync();

    await phone.sync.suspend();
    await phone.scope.wipe();
    await phone.xp.load();
    phone.cloudUid.value = null;
    phone.sync.resume();
    await phone.reloadAll();

    expect(phone.health.todayFood.value, isEmpty);
    expect(phone.totalXp, 0);
    expect(await phone.kv.readInt(StorageKeys.dailyCalorieTarget), isNull);

    // Signing back in restores everything from the cloud.
    phone.cloudUid.value = uid;
    await sync();
    expect(phone.health.todayFood.value.single.name, 'Upma');
    expect(phone.health.calorieTarget.value, 1800);
    expect(phone.totalXp, 5);
  });

  test('account deletion removes the cloud data', () async {
    await phone.health.addFood(name: 'Khichdi', calories: 350, protein: 12);
    await sync();
    expect(server.documentCount, greaterThan(0));

    await phone.sync.deleteRemoteData(uid);
    expect(server.documentCount, 0);
  });
}
