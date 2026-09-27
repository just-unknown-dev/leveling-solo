import 'package:flutter_test/flutter_test.dart';
import 'package:just_database/just_database.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/core/data/database/app_database.dart';
import 'package:leveling_solo/core/data/database/sync_record.dart';
import 'package:leveling_solo/core/data/database/sync_table.dart';
import 'package:leveling_solo/core/data/progress/level_event.dart';
import 'package:leveling_solo/features/health/data/food_entry.dart';
import 'package:leveling_solo/features/health/data/health_repository.dart';
import 'package:leveling_solo/features/health/data/health_table.dart';

import '../support/harness.dart';

/// `food_entries` as shipped before meals, amounts and fibre.
class LegacyFoodEntryTable extends DbTable<FoodEntry> {
  @override
  String get tableName => 'food_entries';

  @override
  List<DbColumn> get columns => [
    ...syncColumns(),
    DbColumn.text('name', notNull: true),
    DbColumn.integer('calories', defaultValue: 0),
    DbColumn.integer('protein', defaultValue: 0),
    DbColumn.integer('carbs', defaultValue: 0),
    DbColumn.integer('fat', defaultValue: 0),
    DbColumn.text('meal_type', defaultValue: 'snack'),
    DbColumn.text('date', notNull: true),
  ];

  @override
  FoodEntry fromRow(Map<String, dynamic> row) => FoodEntry.fromRow(row);
}

const List<String> newFoodColumns = [
  'fiber',
  'grams',
  'food_id',
  'unit',
  'qty',
  'meal_id',
];

LevelEvent event(String uid, {String updatedAt = '2026-09-25T00:00:00Z'}) =>
    LevelEvent(
      uid: uid,
      ownerUid: 'u',
      createdAt: updatedAt,
      updatedAt: updatedAt,
      domain: LevelDomain.habit,
      subjectUid: 'h',
      level: 2,
      date: LocalDate(2026, 9, 25),
    );

void main() {
  group('AppDatabase schema', () {
    test('upgrading from v1 drops the old tables once', () async {
      final raw = await JustDatabase.open('schema_v1', persist: false);
      await raw.execute('CREATE TABLE habits (id INTEGER PRIMARY KEY, x TEXT)');
      await raw.execute("INSERT INTO habits (x) VALUES ('old')");

      final upgraded = await AppDatabase.attach(raw);
      expect(upgraded.upgradedFromV1, isTrue);
      expect(raw.tableNames, isNot(contains('habits')));

      await raw.execute('CREATE TABLE habits (id INTEGER PRIMARY KEY, x TEXT)');
      final reopened = await AppDatabase.attach(raw);
      expect(reopened.previousSchemaVersion, AppDatabase.schemaVersion);
      expect(reopened.upgradedFromV1, isFalse);
      expect(raw.tableNames, contains('habits'));
    });
  });

  group('SyncTable', () {
    late AppDatabase db;
    late SyncTable<LevelEvent> table;

    setUp(() async {
      db = await memoryDatabase();
      table = SyncTable(LevelEventTable(), collection: 'level_events');
      await table.create(db.db);
    });

    test('soft-deleted rows disappear from live queries', () async {
      await table.insert(db.db, event('a'));
      await table.insert(db.db, event('b'));
      await table.softDelete(db.db, 'a', '2026-09-26T00:00:00Z');

      final live = await table.live(db.db);
      expect(live.map((e) => e.uid), ['b']);
      final tombstone = await table.byUid(db.db, 'a', includeDeleted: true);
      expect(tombstone?.deletedAt, '2026-09-26T00:00:00Z');
      expect(tombstone?.synced, isFalse, reason: 'deletes must sync too');
    });

    test(
      'upsert revives a soft-deleted row instead of duplicating it',
      () async {
        await table.insert(db.db, event('a'));
        await table.softDelete(db.db, 'a', '2026-09-26T00:00:00Z');
        await table.upsert(
          db.db,
          event('a', updatedAt: '2026-09-27T00:00:00Z'),
        );

        final all = await table.live(db.db);
        expect(all, hasLength(1));
        expect(all.single.deletedAt, isNull);
        expect(all.single.updatedAt, '2026-09-27T00:00:00Z');
      },
    );

    test('restore undoes a soft delete and queues the revival', () async {
      await table.insert(db.db, event('a'));
      await (await table.pending(db.db)).single.markSynced();
      await table.softDelete(db.db, 'a', '2026-09-26T00:00:00.000Z');
      await (await table.pending(db.db)).single.markSynced();

      expect(
        await table.restore(db.db, 'a', '2026-09-27T00:00:00.000Z'),
        isTrue,
      );
      final revived = (await table.byUid(db.db, 'a'))!;
      expect(revived.deletedAt, isNull);
      expect(revived.updatedAt, '2026-09-27T00:00:00.000Z');
      expect(revived.synced, isFalse);
      expect((await table.pending(db.db)).single.data['deleted_at'], isNull);

      expect(
        await table.restore(db.db, 'a', '2026-09-28T00:00:00.000Z'),
        isFalse,
        reason: 'a live row has nothing to restore',
      );
      expect(await table.restore(db.db, 'missing', 'x'), isFalse);
    });

    test('writes in the same millisecond still move updated_at forward', () {
      const t = '2026-09-26T00:00:00.000Z';
      expect(SyncTable.nextStamp('2026-09-26T00:00:01.000Z', t), isNot(t));
      expect(SyncTable.nextStamp(t, t), '2026-09-26T00:00:00.001Z');
      expect(
        SyncTable.nextStamp('2026-09-25T00:00:00.000Z', t),
        '2026-09-26T00:00:00.001Z',
        reason: 'a clock that went backwards',
      );
    });

    test('delete and restore at the same instant stay newer', () async {
      const t = '2026-09-26T00:00:00.000Z';
      await table.insert(db.db, event('a', updatedAt: t));
      final upload = (await table.pending(db.db)).single;
      await table.softDelete(db.db, 'a', t);
      // The insert's upload finishing must not mark the tombstone synced.
      await upload.markSynced();
      final tombstone = (await table.byUid(db.db, 'a', includeDeleted: true))!;
      expect(tombstone.synced, isFalse);
      expect(compareStamps(tombstone.updatedAt, t), greaterThan(0));

      await table.restore(db.db, 'a', t);
      final revived = (await table.byUid(db.db, 'a'))!;
      expect(compareStamps(revived.updatedAt, tombstone.updatedAt), 1);
    });

    test('restore can be limited to one deletion instant', () async {
      await table.insert(db.db, event('a'));
      await table.insert(db.db, event('b'));
      await table.softDelete(db.db, 'a', '2026-09-26T00:00:00.000Z');
      await table.softDelete(db.db, 'b', '2026-09-27T00:00:00.000Z');
      expect(
        (await table.deleted(db.db)).map((e) => e.uid),
        unorderedEquals(['a', 'b']),
      );

      const at = '2026-09-27T00:00:00.000Z';
      expect(
        await table.restore(
          db.db,
          'a',
          '2026-09-28T00:00:00.000Z',
          deletedAt: at,
        ),
        isFalse,
      );
      expect(
        await table.restore(
          db.db,
          'b',
          '2026-09-28T00:00:00.000Z',
          deletedAt: at,
        ),
        isTrue,
      );
      expect((await table.live(db.db)).map((e) => e.uid), ['b']);
    });

    test('an edit made during upload stays pending (no lost update)', () async {
      await table.insert(db.db, event('a'));
      final pending = await table.pending(db.db);
      expect(pending.single.docId, 'a');
      expect(pending.single.data.containsKey('synced'), isFalse);

      // The row changes while its old version is being uploaded...
      final current = (await table.byUid(db.db, 'a'))!;
      await table.update(
        db.db,
        current.withMeta(updatedAt: '2026-09-25T10:00:00Z'),
      );
      // ...so marking the old version synced must not clear the flag.
      await pending.single.markSynced();
      expect(await table.pending(db.db), hasLength(1));

      final fresh = await table.pending(db.db);
      await fresh.single.markSynced();
      expect(await table.pending(db.db), isEmpty);
    });
  });

  group('column migration', () {
    late AppDatabase db;

    /// A database whose food table was created by the previous build, with
    /// one entry in it.
    setUp(() async {
      db = await memoryDatabase();
      await SyncTable(
        LegacyFoodEntryTable(),
        collection: 'food_entries',
      ).create(db.db);
      final insert = await db.db.execute(
        'INSERT INTO food_entries (uid, owner_uid, created_at, updated_at, '
        'synced, name, calories, protein, carbs, fat, meal_type, date) '
        "VALUES ('old-1', 'u', '2026-09-25T08:00:00.000Z', "
        "'2026-09-25T08:00:00.000Z', 1, 'Poha', 250, 6, 45, 7, 'breakfast', "
        "'2026-09-25')",
      );
      expect(insert.success, isTrue, reason: insert.errorMessage);
    });

    Set<String> columnsOf(String table) => {
      for (final c in db.db.getTableSchema(table)!.columns) c.name,
    };

    test('an old table gains the new columns once', () async {
      final table = SyncTable(FoodEntryTable(), collection: 'food_entries');
      expect(columnsOf('food_entries'), isNot(contains('meal_id')));

      expect(await table.ensureColumns(db.db), newFoodColumns);
      expect(columnsOf('food_entries'), containsAll(newFoodColumns));

      expect(await table.ensureColumns(db.db), isEmpty, reason: 'idempotent');
      final names = db.db
          .getTableSchema('food_entries')!
          .columns
          .map((c) => c.name);
      expect(names.length, names.toSet().length, reason: 'no duplicates');
    });

    test('the SQL probe sees the same columns as the schema', () async {
      final table = SyncTable(FoodEntryTable(), collection: 'food_entries');
      final before = await table.probeColumns(db.db);
      expect(before, containsAll(['uid', 'name', 'date', 'meal_type']));
      expect(before.intersection(newFoodColumns.toSet()), isEmpty);

      await table.ensureColumns(db.db);
      expect(await table.probeColumns(db.db), containsAll(newFoodColumns));
    });

    test('old rows read back with the defaults and earn as before', () async {
      final repo = HealthRepository(db);
      await repo.ensureSchema();

      final day = LocalDate(2026, 9, 25);
      final old = (await repo.foodForDate(day)).single;
      expect(old.name, 'Poha');
      expect(old.calories, 250);
      expect(old.fiber, 0);
      expect(old.grams, isNull);
      expect(old.foodId, isNull);
      expect(old.unit, isNull);
      expect(old.qty, isNull);
      expect(old.mealId, 'old-1', reason: 'its own meal');
      expect((await repo.xpSourcesOn(day)).map((s) => s.ledgerId), [
        'food:old-1',
      ]);

      // New entries are stored in full next to it.
      await repo.addFood(
        FoodEntry(
          uid: 'new-1',
          ownerUid: 'u',
          createdAt: '2026-09-25T09:00:00.000Z',
          updatedAt: '2026-09-25T09:00:00.000Z',
          name: 'Banana',
          calories: 105,
          protein: 1,
          fiber: 3,
          date: day,
          grams: 118,
          foodId: 'banana',
          unit: 'medium',
          qty: 1,
        ),
      );
      final both = await repo.foodForDate(day);
      expect(both.map((e) => e.uid), ['old-1', 'new-1']);
      expect(both.last.fiber, 3);
      expect(both.last.qty, 1.0);
      expect(both.last.mealId, 'new-1');
    });
  });
}
