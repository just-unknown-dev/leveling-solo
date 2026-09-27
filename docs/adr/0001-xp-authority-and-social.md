# ADR 0001 — XP authority, the ledger contract, and room for social features

- **Status:** Accepted (this build ships the client side; the server side ships next build)
- **Date:** 2026-09-26

## Context

Leveling Solo will get leaderboards and friends in the next build. Once XP is
compared between people it can no longer be trusted from the client. This
build still has no server code (no Cloud Functions, no Blaze plan), but the data
model must not need a rewrite when the server takes over.

## Decision

1. **XP is a ledger derived from records.** Every award is a `LedgerEntry`
   produced by `deriveLedger(records, XpPolicy)` in `packages/leveling_core`
   (pure Dart). Records are the source of truth: habit completions, food and
   activity logs, transactions, milestones, quest completions and level events.
   XP is never incremented directly.
2. **Entry ids are deterministic.** The same real-world event always maps to the
   same id (`habit_complete:{habitUid}:{date}`, `milestone:{uid}`,
   `level:{domain}:{subject}:{level}`, …), so duplicates from two devices, retries
   or re-checks collapse into one entry. Revoking XP is a tombstone on the entry.
3. **The rules are versioned.** `XpPolicy.version` is stored on every entry.
   Changing any amount or cap means a new policy version.
4. **The golden file is the server contract.** `packages/leveling_core/test/
   goldens/ledger_v1.json` pins the exact ledger derived from a fixed set of
   sources. The server implementation must reproduce it byte for byte.
5. **Authority is a switch, not a migration.** `XpEngine.authority`
   (`XpAuthority.client | server`) decides who writes entries:
   - `client` (this build): the app derives entries per day and stores/syncs
     them (`xp_ledger`).
   - `server` (next build): the app stops writing entries, shows its own
     derivation as *pending*, and replaces it with the server's entries as they
     arrive (`XpEngine.acceptServerEntries`).

## Flip procedure (next build)

1. Deploy Dart Cloud Functions (or a Dart Cloud Run service on Eventarc if
   Firebase's Dart Functions are not ready) that import `leveling_core`, listen
   to record writes under `users/{uid}/…`, run the validators, and write
   `users/{uid}/xp_ledger/{entryId}` with `authority: server`.
2. Verify the server against the golden file and against production data in a
   shadow mode (server writes to a separate collection; compare).
3. Change `firestore.rules`: `xp_ledger`, totals and leaderboard paths become
   server-write-only.
4. Set the `xpAuthority` flag (profile doc / Remote Config) to `server`.
   Because ids are deterministic, entries the clients already wrote are simply
   overwritten by identical server entries — no data migration.

## Meals: one food log per meal (2026-09-27)

Food is logged as a meal of one or more items. Each item is its own
`food_entries` record; the items of a meal share `meal_id`, the uid of the
meal's first item (an item logged on its own is a meal of one). XP counts
**meals**, not items: `foodLogSources` in `leveling_core` groups a day's live
entries by `meal_id` and emits one `FoodLogSource` per meal, ledger id
`food:{mealId}` (source path `food_entries/{mealId}`).

- A meal earns `foodLog` XP once and uses one of the `foodLogsPerDay` slots,
  so amounts and caps are unchanged and `XpPolicy.v1` (and the golden file)
  still hold. Boss hits and the meals achievement count ledger entries, so
  they count meals too.
- The meal keeps its entry while any of its items is live, including when
  the first item (the one its id names) is deleted; deleting every item
  revokes it.
- Entries from before meals have no `meal_id` and are their own meal, so
  their ledger ids stay `food:{uid}`: no existing entry changes.
- The server derivation must group the same way (by `meal_id`, falling back
  to the entry's uid).

## Reserved collections (not created yet)

| Path | Purpose | Visibility |
|---|---|---|
| `publicProfiles/{uid}` | display name, avatar, overall level, per-category level, rank | public (read), owner (limited write), server (level fields) |
| `leaderboards/{period}/entries/{uid}` | weekly / monthly / all-time XP | public read, server write |
| `friendships/{id}` | requests and accepted friendships | participants only |

## Privacy rule

Finance and health records are **never** public and never copied into public
documents. Social features may show only level, XP, rank and category levels.

## Consequences

- Every feature that can earn XP must expose its records through an
  `XpSourceProvider` and call `XpEngine.reconcileDay` after changes.
- Streaks, levels and progress are derived from records; there are no counters
  to merge between devices.
- Environment separation for leaderboards will use an `env` field on synced
  documents (single Firebase project, added with the sync engine): non-PROD
  data never ranks.
