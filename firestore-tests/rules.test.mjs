// Firestore security rules tests. Run from the repo root:
//   firebase emulators:exec --only firestore --project demo-leveling \
//     "npm --prefix firestore-tests test"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-leveling',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

after(() => env?.cleanup());
beforeEach(() => env.clearFirestore());

const db = (uid) => env.authenticatedContext(uid).firestore();

/** Fields every synced record carries. */
const record = (uid, id, fields) => ({
  uid: id,
  owner_uid: uid,
  created_at: '2026-09-25T09:00:00.000Z',
  updated_at: '2026-09-25T09:00:00.000Z',
  deleted_at: null,
  env: 'DEV',
  server_updated_at: serverTimestamp(),
  ...fields,
});

const habit = (uid, id = 'h-1', extra = {}) =>
  record(uid, id, {
    name: 'Read',
    category: 'learning',
    schedule: 'daily',
    level: 1,
    created_on: '2026-09-25',
    level_started_on: '2026-09-25',
    ...extra,
  });

describe('ownership', () => {
  it('lets a user write and read their own records', async () => {
    const ref = doc(db('alice'), 'users/alice/habits/h-1');
    await assertSucceeds(setDoc(ref, habit('alice')));
    await assertSucceeds(getDoc(ref));
  });

  it("denies access to someone else's data", async () => {
    await assertFails(
      setDoc(doc(db('bob'), 'users/alice/habits/h-1'), habit('alice')),
    );
    await assertFails(getDoc(doc(db('bob'), 'users/alice/habits/h-1')));
    await assertFails(
      getDoc(doc(env.unauthenticatedContext().firestore(), 'users/alice/habits/h-1')),
    );
  });

  it('allows deleting own data (account deletion)', async () => {
    const ref = doc(db('alice'), 'users/alice/habits/h-1');
    await assertSucceeds(setDoc(ref, habit('alice')));
    await assertSucceeds(deleteDoc(ref));
  });
});

describe('record validation', () => {
  it('requires the doc id, owner and a server timestamp to match', async () => {
    const ref = doc(db('alice'), 'users/alice/habits/h-1');
    await assertFails(setDoc(ref, habit('alice', 'other-id')));
    await assertFails(setDoc(ref, { ...habit('alice'), owner_uid: 'bob' }));
    await assertFails(
      setDoc(ref, { ...habit('alice'), server_updated_at: new Date() }),
    );
    await assertFails(setDoc(ref, { ...habit('alice'), env: 'STAGING' }));
  });

  it('checks collection-specific fields', async () => {
    const alice = db('alice');
    await assertFails(
      setDoc(doc(alice, 'users/alice/habits/h-1'), habit('alice', 'h-1', { level: 9 })),
    );
    await assertFails(
      setDoc(
        doc(alice, 'users/alice/transactions/t-1'),
        record('alice', 't-1', {
          kind: 'expense',
          category: 'food',
          amount_minor: -500,
          currency: 'INR',
          date: '2026-09-25',
        }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(alice, 'users/alice/transactions/t-2'),
        record('alice', 't-2', {
          kind: 'expense',
          category: 'food',
          amount_minor: 50000,
          currency: 'INR',
          date: '2026-09-25',
        }),
      ),
    );
  });

  it('keeps habit completion ids deterministic', async () => {
    const alice = db('alice');
    const completion = (id) =>
      record('alice', id, {
        habit_uid: 'h-1',
        date: '2026-09-25',
        level_at_completion: 1,
      });
    await assertSucceeds(
      setDoc(
        doc(alice, 'users/alice/habit_completions/h-1_2026-09-25'),
        completion('h-1_2026-09-25'),
      ),
    );
    await assertFails(
      setDoc(doc(alice, 'users/alice/habit_completions/random'), completion('random')),
    );
  });

  it('rejects unknown collections', async () => {
    await assertFails(
      setDoc(doc(db('alice'), 'users/alice/cheats/x'), record('alice', 'x', {})),
    );
    await assertFails(setDoc(doc(db('alice'), 'leaderboards/weekly'), { xp: 1 }));
  });
});

describe('xp ledger', () => {
  const entry = (id, extra = {}) =>
    record('alice', id, {
      source: 'food_entries/f-1',
      category: 'health',
      amount: 5,
      date: '2026-09-25',
      policy_version: 1,
      authority: 'client',
      ...extra,
    });

  it('accepts well-formed client entries', async () => {
    await assertSucceeds(
      setDoc(doc(db('alice'), 'users/alice/xp_ledger/food:f-1'), entry('food:f-1')),
    );
  });

  it('rejects oversized amounts, unknown ids and server claims', async () => {
    const alice = db('alice');
    await assertFails(
      setDoc(doc(alice, 'users/alice/xp_ledger/food:f-1'), entry('food:f-1', { amount: 5000 })),
    );
    await assertFails(
      setDoc(doc(alice, 'users/alice/xp_ledger/bonus:x'), entry('bonus:x')),
    );
    await assertFails(
      setDoc(
        doc(alice, 'users/alice/xp_ledger/food:f-1'),
        entry('food:f-1', { authority: 'server' }),
      ),
    );
  });
});

describe('rewards', () => {
  const session = (id, extra = {}) =>
    record('alice', id, {
      game: 'hop',
      date: '2026-09-25',
      slot: 2,
      score: 1200,
      motes: 12,
      duration_s: 95,
      ...extra,
    });
  const unlock = (id, extra = {}) =>
    record('alice', id, {
      kind: 'achievement',
      ref: 'first_steps',
      boss_id: null,
      date: '2026-09-25',
      motes: 25,
      ...extra,
    });
  const purchase = (id, extra = {}) =>
    record('alice', id, {
      item_id: 'lantern',
      price: 120,
      date: '2026-09-25',
      ...extra,
    });
  const put = (path, data) => setDoc(doc(db('alice'), path), data);

  it('accepts well-formed game sessions, unlocks and purchases', async () => {
    await assertSucceeds(
      put('users/alice/game_sessions/play:2026-09-25:2', session('play:2026-09-25:2')),
    );
    await assertSucceeds(
      put(
        'users/alice/game_sessions/play:2026-09-25:3',
        session('play:2026-09-25:3', { game: 'breathe', slot: 3 }),
      ),
    );
    await assertSucceeds(
      put(
        'users/alice/game_sessions/play:2026-09-25:1',
        session('play:2026-09-25:1', { game: 'firefly', slot: 1, score: 58 }),
      ),
    );
    await assertSucceeds(
      put(
        'users/alice/game_sessions/play:2026-09-26:1',
        session('play:2026-09-26:1', {
          game: 'glide',
          date: '2026-09-26',
          slot: 1,
          score: 24,
        }),
      ),
    );
    await assertSucceeds(
      put(
        'users/alice/game_sessions/play:2026-09-26:2',
        session('play:2026-09-26:2', {
          game: 'lantern',
          date: '2026-09-26',
          slot: 2,
          score: 7,
        }),
      ),
    );
    await assertSucceeds(
      put('users/alice/unlocks/ach:first_steps', unlock('ach:first_steps')),
    );
    await assertSucceeds(
      put(
        'users/alice/unlocks/boss:2026-W39',
        unlock('boss:2026-W39', { kind: 'boss', ref: '2026-W39', boss_id: 'sloth' }),
      ),
    );
    await assertSucceeds(
      put('users/alice/purchases/item:lantern', purchase('item:lantern')),
    );
  });

  it('accepts tombstone updates', async () => {
    const path = 'users/alice/purchases/item:lantern';
    await assertSucceeds(put(path, purchase('item:lantern')));
    await assertSucceeds(
      put(
        path,
        purchase('item:lantern', {
          updated_at: '2026-09-26T09:00:00.000Z',
          deleted_at: '2026-09-26T09:00:00.000Z',
        }),
      ),
    );
  });

  it('rejects out-of-range slots, motes, scores and durations', async () => {
    await assertFails(
      put(
        'users/alice/game_sessions/play:2026-09-25:4',
        session('play:2026-09-25:4', { slot: 4 }),
      ),
    );
    await assertFails(
      put(
        'users/alice/game_sessions/play:2026-09-25:0',
        session('play:2026-09-25:0', { slot: 0 }),
      ),
    );
    await assertFails(
      put('users/alice/game_sessions/play:2026-09-25:2', session('play:2026-09-25:2', { motes: 31 })),
    );
    await assertFails(
      put(
        'users/alice/game_sessions/play:2026-09-25:2',
        session('play:2026-09-25:2', { score: 100001 }),
      ),
    );
    await assertFails(
      put(
        'users/alice/game_sessions/play:2026-09-25:2',
        session('play:2026-09-25:2', { duration_s: 3601 }),
      ),
    );
    await assertFails(
      put('users/alice/unlocks/ach:first_steps', unlock('ach:first_steps', { motes: 101 })),
    );
  });

  it('rejects ids that do not match the record', async () => {
    await assertFails(
      put('users/alice/game_sessions/play:2026-09-25:1', session('play:2026-09-25:1')),
    );
    await assertFails(
      put('users/alice/game_sessions/random', session('random')),
    );
    await assertFails(
      put('users/alice/unlocks/boss:first_steps', unlock('boss:first_steps')),
    );
    await assertFails(
      put('users/alice/purchases/item:other', purchase('item:other')),
    );
  });

  it('rejects unknown games and unlock kinds', async () => {
    await assertFails(
      put(
        'users/alice/game_sessions/play:2026-09-25:2',
        session('play:2026-09-25:2', { game: 'slots' }),
      ),
    );
    await assertFails(
      put(
        'users/alice/unlocks/ach:first_steps',
        unlock('ach:first_steps', { kind: 'gift' }),
      ),
    );
  });

  it('rejects free or overpriced purchases', async () => {
    await assertFails(
      put('users/alice/purchases/item:lantern', purchase('item:lantern', { price: 0 })),
    );
    await assertFails(
      put('users/alice/purchases/item:lantern', purchase('item:lantern', { price: 2001 })),
    );
  });

  it('cannot write XP', async () => {
    const entry = record('alice', 'game:play:2026-09-25:2', {
      source: 'game_sessions/play:2026-09-25:2',
      category: 'custom',
      amount: 10,
      date: '2026-09-25',
      policy_version: 1,
      authority: 'client',
    });
    await assertFails(put('users/alice/xp_ledger/game:play:2026-09-25:2', entry));
  });
});

describe('food', () => {
  const put = (path, data) => setDoc(doc(db('alice'), path), data);
  const legacyEntry = (id, extra = {}) =>
    record('alice', id, {
      name: 'Poha',
      calories: 250,
      protein: 6,
      carbs: 45,
      fat: 7,
      meal_type: 'breakfast',
      date: '2026-09-25',
      ...extra,
    });
  const entry = (id, extra = {}) =>
    legacyEntry(id, {
      fiber: 3,
      grams: 236,
      food_id: 'banana',
      unit: 'medium',
      qty: 2,
      meal_id: 'm-1',
      ...extra,
    });
  const customFood = (id, extra = {}) =>
    record('alice', id, {
      name: 'Peanut chikki',
      kcal: 520,
      protein: 15,
      carbs: 55.5,
      fat: 27,
      fiber: 5,
      units: '[{"kind":"piece","grams":25}]',
      default_unit: 'piece',
      default_qty: 2,
      ...extra,
    });
  const savedMeal = (id, extra = {}) =>
    record('alice', id, {
      name: 'My usual breakfast',
      meal_type: 'breakfast',
      items: '[{"food_id":"poha","name":"Poha","unit":"katori","qty":1}]',
      ...extra,
    });

  it('accepts food entries from older builds and with amounts', async () => {
    await assertSucceeds(put('users/alice/food_entries/f-1', legacyEntry('f-1')));
    await assertSucceeds(put('users/alice/food_entries/f-2', entry('f-2')));
    // A quick item: typed values, no food, unit or quantity.
    await assertSucceeds(
      put(
        'users/alice/food_entries/f-3',
        entry('f-3', { grams: 0, food_id: null, unit: null, qty: null }),
      ),
    );
    // Weighed foods count grams, up to 5 kg.
    await assertSucceeds(
      put('users/alice/food_entries/f-4', entry('f-4', { unit: 'gram', qty: 450 })),
    );
    await assertSucceeds(
      put('users/alice/food_entries/f-5', entry('f-5', { unit: 'ml', qty: 5000 })),
    );
  });

  it('rejects bad fibre, amounts and references', async () => {
    const bad = [
      { fiber: -1 },
      { fiber: 2.5 },
      { grams: 5001 },
      { grams: -1 },
      { grams: 12.5 },
      { qty: -1 },
      { qty: 101 },
      { unit: 'gram', qty: 5001 },
      { qty: '2' },
      { unit: 'x'.repeat(21) },
      { food_id: 'x'.repeat(101) },
      { meal_id: 'x'.repeat(65) },
      { meal_id: 42 },
    ];
    for (const extra of bad) {
      await assertFails(put('users/alice/food_entries/f-1', entry('f-1', extra)));
    }
  });

  it('accepts custom foods and their tombstones', async () => {
    const path = 'users/alice/custom_foods/c-1';
    await assertSucceeds(put(path, customFood('c-1')));
    await assertSucceeds(
      put(
        path,
        customFood('c-1', {
          updated_at: '2026-09-26T09:00:00.000Z',
          deleted_at: '2026-09-26T09:00:00.000Z',
        }),
      ),
    );
  });

  it('rejects implausible custom foods', async () => {
    const bad = [
      { name: 'x'.repeat(81) },
      { kcal: 901 },
      { kcal: -1 },
      { protein: 101 },
      { carbs: 100.5 },
      { fat: -0.5 },
      { fiber: 101 },
      { kcal: '520' },
      { units: 'x'.repeat(1001) },
      { default_qty: 5001 },
      { default_unit: null },
    ];
    for (const extra of bad) {
      await assertFails(put('users/alice/custom_foods/c-1', customFood('c-1', extra)));
    }
  });

  it('accepts saved meals with or without a meal type', async () => {
    await assertSucceeds(put('users/alice/saved_meals/s-1', savedMeal('s-1')));
    await assertSucceeds(
      put('users/alice/saved_meals/s-2', savedMeal('s-2', { meal_type: null })),
    );
  });

  it('rejects oversized or unknown saved meals', async () => {
    const bad = [
      { name: 'x'.repeat(81) },
      { items: 'x'.repeat(8001) },
      { items: [] },
      { meal_type: 'brunch' },
    ];
    for (const extra of bad) {
      await assertFails(put('users/alice/saved_meals/s-1', savedMeal('s-1', extra)));
    }
  });

  it('keeps a meal one food log in the ledger', async () => {
    const entry = record('alice', 'food:m-1', {
      source: 'food_entries/m-1',
      category: 'health',
      amount: 5,
      date: '2026-09-25',
      policy_version: 1,
      authority: 'client',
    });
    await assertSucceeds(put('users/alice/xp_ledger/food:m-1', entry));
  });
});

describe('meal plan', () => {
  const put = (path, data) => setDoc(doc(db('alice'), path), data);
  const items = '[{"food_id":"rajma","name":"Rajma","unit":"katori","qty":1}]';
  const slot = (key, meal, extra = {}) =>
    record('alice', `plan:${key}:${meal}`, {
      key,
      meal_type: meal,
      items,
      ...extra,
    });
  const template = (id, extra = {}) =>
    record('alice', id, {
      name: 'Exam week',
      slots: `{"1":{"lunch":${items}}}`,
      ...extra,
    });
  const tick = (week, lineKey, extra = {}) =>
    record('alice', `groc:${week}:${lineKey}`, {
      week,
      line_key: lineKey,
      name: null,
      amount: 'n:6.0:medium',
      checked: true,
      ...extra,
    });
  const tombstone = {
    updated_at: '2026-09-26T09:00:00.000Z',
    deleted_at: '2026-09-26T09:00:00.000Z',
  };

  it('accepts weekly meals, one-day changes and their tombstones', async () => {
    await assertSucceeds(
      put('users/alice/meal_plan_slots/plan:w1:lunch', slot('w1', 'lunch')),
    );
    await assertSucceeds(
      put('users/alice/meal_plan_slots/plan:w7:snack', slot('w7', 'snack')),
    );
    // A one-day change, and one that clears the meal for that day.
    await assertSucceeds(
      put(
        'users/alice/meal_plan_slots/plan:d2026-09-28:dinner',
        slot('d2026-09-28', 'dinner'),
      ),
    );
    await assertSucceeds(
      put(
        'users/alice/meal_plan_slots/plan:d2026-09-29:breakfast',
        slot('d2026-09-29', 'breakfast', { items: '[]' }),
      ),
    );
    // Clearing a weekly meal tombstones it; planning it again revives it.
    await assertSucceeds(
      put('users/alice/meal_plan_slots/plan:w1:lunch', slot('w1', 'lunch', tombstone)),
    );
    await assertSucceeds(
      put(
        'users/alice/meal_plan_slots/plan:w1:lunch',
        slot('w1', 'lunch', { updated_at: '2026-09-27T09:00:00.000Z' }),
      ),
    );
  });

  it('rejects implausible plan slots', async () => {
    const bad = [
      ['plan:w8:lunch', slot('w8', 'lunch')],
      ['plan:w0:lunch', slot('w0', 'lunch')],
      ['plan:x1:lunch', slot('x1', 'lunch')],
      ['plan:d2026-9-28:lunch', slot('d2026-9-28', 'lunch')],
      ['plan:w1:brunch', slot('w1', 'brunch')],
      // The id must be plan:<key>:<meal>.
      ['plan:w2:lunch', { ...slot('w1', 'lunch'), uid: 'plan:w2:lunch' }],
      ['p-1', { ...slot('w1', 'lunch'), uid: 'p-1' }],
      ['plan:w1:lunch', slot('w1', 'lunch', { items: 'x'.repeat(8001) })],
      ['plan:w1:lunch', slot('w1', 'lunch', { items: [] })],
      ['plan:w1:lunch', slot('w1', 'lunch', { key: 1 })],
    ];
    for (const [id, data] of bad) {
      await assertFails(put(`users/alice/meal_plan_slots/${id}`, data));
    }
  });

  it('accepts week templates and their tombstones', async () => {
    const path = 'users/alice/meal_plan_templates/t-1';
    await assertSucceeds(put(path, template('t-1')));
    await assertSucceeds(put(path, template('t-1', { slots: '{}' })));
    await assertSucceeds(put(path, template('t-1', tombstone)));
  });

  it('rejects implausible templates', async () => {
    const bad = [
      { name: '' },
      { name: 'x'.repeat(81) },
      { name: null },
      { slots: 'x'.repeat(60001) },
      { slots: {} },
    ];
    for (const extra of bad) {
      await assertFails(
        put('users/alice/meal_plan_templates/t-1', template('t-1', extra)),
      );
    }
  });

  it('accepts grocery ticks, own lines and their tombstones', async () => {
    const week = '2026-W40';
    await assertSucceeds(
      put(`users/alice/grocery_items/groc:${week}:f:banana`, tick(week, 'f:banana')),
    );
    await assertSucceeds(
      put(
        `users/alice/grocery_items/groc:${week}:q:masala chai`,
        tick(week, 'q:masala chai', { amount: null, checked: false }),
      ),
    );
    const own = `c:0192f0c4-7d4e-7a51-9d6b-2f1c3e5a7b90`;
    await assertSucceeds(
      put(
        `users/alice/grocery_items/groc:${week}:${own}`,
        tick(week, own, { name: 'Dish soap', amount: '2 packs', checked: false }),
      ),
    );
    await assertSucceeds(
      put(
        `users/alice/grocery_items/groc:${week}:${own}`,
        tick(week, own, { name: 'Dish soap', amount: null, ...tombstone }),
      ),
    );
  });

  it('rejects implausible grocery items', async () => {
    const week = '2026-W40';
    const id = `groc:${week}:f:banana`;
    const bad = [
      { week: '2026-40' },
      { week: '2026-W4' },
      { checked: 'yes' },
      { checked: null },
      { line_key: 'f:milk' },
      { line_key: '' },
      { name: 'x'.repeat(81) },
      { amount: 'x'.repeat(41) },
      { amount: 6 },
    ];
    for (const extra of bad) {
      await assertFails(
        put(`users/alice/grocery_items/${id}`, tick(week, 'f:banana', extra)),
      );
    }
    // The id must be groc:<week>:<line key>.
    await assertFails(
      put('users/alice/grocery_items/g-1', {
        ...tick(week, 'f:banana'),
        uid: 'g-1',
      }),
    );
    await assertFails(
      put('users/alice/grocery_items/groc:2026-W41:f:banana', {
        ...tick(week, 'f:banana'),
        uid: 'groc:2026-W41:f:banana',
      }),
    );
    const longKey = 'q:' + 'x'.repeat(79);
    await assertFails(
      put(`users/alice/grocery_items/groc:${week}:${longKey}`, tick(week, longKey)),
    );
  });
});

describe('profile', () => {
  it('allows the main profile document only', async () => {
    const alice = db('alice');
    const profile = { settings: {}, server_updated_at: serverTimestamp() };
    await assertSucceeds(setDoc(doc(alice, 'users/alice/profile/main'), profile));
    await assertFails(setDoc(doc(alice, 'users/alice/profile/other'), profile));
  });
});
