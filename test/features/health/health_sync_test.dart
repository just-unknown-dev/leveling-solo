import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/account/local_data_scope.dart';
import 'package:leveling_solo/core/data/storage/storage_keys.dart';
import 'package:leveling_solo/core/data/sync/syncable.dart';
import 'package:leveling_solo/features/health/domain/food/food_model.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';

import '../../support/harness.dart';
import '../../support/memory_remote.dart';

const uid = 'user-1';

const idli = FoodDef(
  id: 'idli',
  name: 'Idli',
  per100: Nutrients(kcal: 146, protein: 4.5, carbs: 30, fat: 0.4, fiber: 1.5),
  units: [FoodUnit.gram, FoodUnit(FoodUnitKind.piece, 40)],
  defaultUnit: FoodUnitKind.piece,
  defaultQty: 2,
);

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

  test('a meal logged on one device is one food log on both', () async {
    final mealId = await phone.health.logPlate([
      PlateItem.of(idli),
      PlateItem.quick(
        name: 'Sambar',
        nutrients: const Nutrients(kcal: 130, protein: 6, fiber: 4),
      ),
    ], mealType: MealType.breakfast);
    await sync();

    final entries = tablet.health.todayFood.value;
    expect(entries.map((e) => e.name), ['Idli', 'Sambar']);
    expect(entries.first.unit, 'piece');
    expect(entries.first.qty, 2);
    expect(entries.first.grams, 80);
    expect(entries.last.fiber, 4);
    expect(tablet.health.todayMeals.value.single.mealId, mealId);
    expect(tablet.totalXp, 5);
    expect(
      server.document(uid, 'food_entries', entries.last.uid)?['meal_id'],
      mealId,
    );

    // An edit on the tablet reaches the phone, still in the same meal.
    tablet.advanceMinutes(2);
    await tablet.health.updateEntry(
      entries.first,
      item: PlateItem.of(idli, unit: idli.unit(FoodUnitKind.piece), qty: 3),
    );
    await sync();
    final edited = phone.health.todayFood.value.first;
    expect(edited.qty, 3);
    expect(edited.mealId, mealId);
    expect(phone.totalXp, 5);
  });

  test('documents from older builds load with the defaults', () async {
    const legacyUid = 'legacy-1';
    final legacy = {
      'uid': legacyUid,
      'owner_uid': uid,
      'created_at': '2026-09-25T07:00:00.000Z',
      'updated_at': '2026-09-25T07:00:00.000Z',
      'deleted_at': null,
      'name': 'Upma',
      'calories': 220,
      'protein': 6,
      'carbs': 35,
      'fat': 7,
      'meal_type': 'breakfast',
      'date': phone.clock.today().key,
    };
    await server.write(uid, 'food_entries', [
      SyncPush(
        collection: 'food_entries',
        docId: legacyUid,
        data: legacy,
        markSynced: () async {},
      ),
    ], env: 'TEST');
    await sync();

    final entry = phone.health.todayFood.value.single;
    expect(entry.name, 'Upma');
    expect(entry.fiber, 0);
    expect(entry.grams, isNull);
    expect(entry.qty, isNull);
    expect(entry.mealId, legacyUid);
    expect(phone.xp.allEntries.map((e) => e.id), ['food:$legacyUid']);
  });

  test('custom foods, saved meals and the fibre target sync', () async {
    final food = await phone.health.saveCustomFood(
      name: 'Moong chilla',
      per100: const Nutrients(kcal: 180, protein: 11, fiber: 4),
      units: const [FoodUnit(FoodUnitKind.piece, 70)],
      defaultUnit: FoodUnitKind.piece,
      defaultQty: 2,
    );
    await phone.health.saveMeal('Sunday brunch', [
      PlateItem.of(food),
    ], mealType: MealType.breakfast);
    await phone.health.setFiberTarget(32);
    await phone.sync.pushAll();
    await sync();

    final synced = tablet.health.customFoods.value.single;
    expect(synced.id, food.id);
    expect(synced.name, 'Moong chilla');
    expect(synced.per100, food.per100);
    expect(synced.units, food.units);
    expect(synced.defaultUnit, FoodUnitKind.piece);
    expect(synced.defaultQty, 2);
    final meal = tablet.health.savedMeals.value.single;
    expect(meal.name, 'Sunday brunch');
    expect(meal.mealType, MealType.breakfast);
    expect(meal.items.single.foodId, food.id);
    expect(tablet.health.fiberTarget.value, 32);

    // Deletes sync too.
    tablet.advanceMinutes(1);
    await tablet.health.deleteCustomFood(synced.id);
    await tablet.health.deleteSavedMeal(meal.uid);
    await sync();
    expect(phone.health.customFoods.value, isEmpty);
    expect(phone.health.savedMeals.value, isEmpty);
  });

  test('signing out wipes custom foods and saved meals', () async {
    expect(
      LocalDataScope.syncedTables,
      containsAll(['custom_foods', 'saved_meals']),
    );
    await phone.health.saveCustomFood(
      name: 'Protein shake',
      per100: const Nutrients(kcal: 60, protein: 10),
    );
    await phone.health.saveMeal('Shake', [
      PlateItem.quick(name: 'Shake', nutrients: const Nutrients(kcal: 180)),
    ]);
    await phone.health.setFiberTarget(40);
    await sync();

    await phone.sync.suspend();
    await phone.scope.wipe();
    phone.cloudUid.value = null;
    phone.sync.resume();
    await phone.reloadAll();
    expect(phone.health.customFoods.value, isEmpty);
    expect(phone.health.savedMeals.value, isEmpty);
    expect(await phone.kv.readInt(StorageKeys.dailyFiberTarget), isNull);
    expect(phone.health.fiberTarget.value, 30);

    phone.cloudUid.value = uid;
    await sync();
    expect(phone.health.customFoods.value.single.name, 'Protein shake');
    expect(phone.health.savedMeals.value.single.name, 'Shake');
    expect(phone.health.fiberTarget.value, 40);
  });
}
