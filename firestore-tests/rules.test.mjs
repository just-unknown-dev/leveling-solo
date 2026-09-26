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

describe('profile', () => {
  it('allows the main profile document only', async () => {
    const alice = db('alice');
    const profile = { settings: {}, server_updated_at: serverTimestamp() };
    await assertSucceeds(setDoc(doc(alice, 'users/alice/profile/main'), profile));
    await assertFails(setDoc(doc(alice, 'users/alice/profile/other'), profile));
  });
});
