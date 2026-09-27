# ADR 0002 — Motes: a cosmetic economy derived from synced records

- **Status:** Accepted
- **Date:** 2026-09-26

## Context

The "Calm System + Pip" release adds play: Pip's Grove, two mini games
(Pip Hop, Breathe), a Weekly Boss, achievements and a shop of cosmetic items
for Pip and the grove. These need a reward currency ("motes") that:

- never touches XP or levels, which measure real-life progress (ADR 0001);
- works offline on several devices and converges after sync, like XP;
- can't drift through lost increments or double-counting;
- can move to a server later without a data migration.

## Decision

1. **Motes are derived, never stored as a counter.** The balance is computed by
   `deriveMotes(earnings, purchases, ShopCatalog)` in `packages/leveling_core`
   from three synced collections. There is no `balance` field anywhere.
2. **Every earning and spend is a record with a deterministic id**, so the same
   event on two devices collapses into one document:

   | Collection | Id | Meaning |
   |---|---|---|
   | `game_sessions` | `play:<date>:<slot 1–3>` | a rewarded play (Hop pays `min(30, 5 + score)`, Firefly Catch `min(30, 5 + score ÷ 3)`, Leaf Glide `min(30, 5 + score)`, Lantern Echo `min(30, 5 + 3 × rounds)`, Breathe 15) |
   | `unlocks` | `ach:<achievementId>` | an achievement (motes by tier) |
   | `unlocks` | `boss:<isoWeek>` | a defeated weekly boss (50) |
   | `purchases` | `item:<shopItemId>` | a shop item bought (catalog price) |

3. **Rewarded plays are earned by real-life progress.** Plays allowed today =
   `min(3, daily quests done today)`, checked when a game ends. Unrewarded
   ("practice") plays are not stored. Games, the boss and the shop never write
   XP; `firestore.rules` keep the XP ledger id formats unchanged, so a game
   record can't pass as XP.
4. **Overspending resolves the same way everywhere.** Two offline devices can
   spend the same motes. `deriveMotes` walks purchases in `(createdAt, uid)`
   order and marks any it can't afford as *unfunded*: kept, not deleted, shown
   as "unlocks once you have enough motes", and owned automatically once
   earnings cover it. Every device computes the same result from the same
   records.
5. **The boss is derived too.** Boss HP for an ISO week comes from
   `deriveBoss(week, xp.entriesBetween(Monday, Sunday))` with per-kind damage and
   a daily cap (`BossPolicy.v1`). Only the defeat is stored (`boss:<week>`), to
   pay once.
6. **Achievements are add-only.** `AchievementsController` evaluates the ledger
   facts and writes `ach:<id>` unlocks; it never removes one.
7. **Device-only state stays on the device**: which boss hits were already
   shown, the best Pip Hop score, theme, sound and haptics
   (`StorageKeys.deviceGameState`, cleared on sign-out).

## Consequences

- A new device shows the right balance as soon as the three collections sync.
- A purchase made offline on one device may show as unfunded on another until
  both have synced; no motes are lost or created.
- Changing prices or payouts needs a new `MotePolicy` / `ShopCatalog` version,
  like `XpPolicy`.
- Server authority (ADR 0001) can take over later: the server writes the same
  ids, and `firestore.rules` make the three collections server-write-only.
- Security rules bound the fields (`slot` 1–3, `motes` 0–30 per play and 0–100
  per unlock, `price` 1–2000, known `kind`s), so a modified client can inflate
  its own cosmetic balance only within those bounds. That is acceptable while
  motes buy nothing that affects other people.
