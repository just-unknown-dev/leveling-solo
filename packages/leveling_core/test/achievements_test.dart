import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

final LocalDate today = LocalDate(2026, 9, 26);

void main() {
  const catalog = AchievementCatalog.v1;

  group('AchievementCatalog.v1', () {
    test('defines every achievement exactly once', () {
      expect(catalog.defs.map((d) => d.id), AchievementId.values);
      for (final id in AchievementId.values) {
        expect(catalog.byId(id.name)?.id, id);
        expect(AchievementId.tryParse(id.name), id);
      }
      expect(catalog.byId('nope'), isNull);
      expect(AchievementId.tryParse(null), isNull);
    });

    test('tiers', () {
      Set<AchievementId> tier(AchievementTier t) => {
        for (final d in catalog.defs)
          if (d.tier == t) d.id,
      };
      expect(tier(AchievementTier.bronze), {
        AchievementId.firstHabit,
        AchievementId.meals50,
        AchievementId.moves25,
        AchievementId.spends100,
        AchievementId.milestones10,
        AchievementId.rankD,
        AchievementId.rankC,
        AchievementId.firstPlay,
        AchievementId.firstPurchase,
      });
      expect(tier(AchievementTier.silver), {
        AchievementId.streak7,
        AchievementId.questComplete,
        AchievementId.rankB,
        AchievementId.firstBoss,
      });
      expect(tier(AchievementTier.gold), {
        AchievementId.streak30,
        AchievementId.rankA,
        AchievementId.bossHunter,
      });
      expect(tier(AchievementTier.platinum), {
        AchievementId.rankS,
        AchievementId.fullyGrown,
      });
    });

    test('titles', () {
      expect(
        {
          for (final d in catalog.defs)
            if (d.grantsTitle) d.id,
        },
        {
          AchievementId.streak7,
          AchievementId.streak30,
          AchievementId.questComplete,
          AchievementId.rankB,
          AchievementId.rankA,
          AchievementId.rankS,
          AchievementId.firstBoss,
          AchievementId.bossHunter,
          AchievementId.fullyGrown,
        },
      );
    });

    test('rank achievements match PlayerRank', () {
      const ranks = {
        AchievementId.rankD: PlayerRank.d,
        AchievementId.rankC: PlayerRank.c,
        AchievementId.rankB: PlayerRank.b,
        AchievementId.rankA: PlayerRank.a,
        AchievementId.rankS: PlayerRank.s,
      };
      for (final MapEntry(key: id, value: rank) in ranks.entries) {
        final def = catalog.byId(id.name)!;
        expect(def.metric, AchievementMetric.level);
        expect(def.target, rank.minLevel);
        for (var level = 1; level <= 70; level++) {
          expect(
            def.isEarned(AchievementFacts(level: level)),
            PlayerRank.forLevel(level).index >= rank.index,
            reason: '$id at level $level',
          );
        }
      }
      expect(catalog.byId('fullyGrown')!.target, PipLook.fullyGrownLevel);
    });
  });

  group('earned', () {
    test('a new player has nothing', () {
      expect(catalog.earned(const AchievementFacts()), isEmpty);
    });

    test('thresholds', () {
      Set<AchievementId> earned(AchievementFacts f) => catalog.earned(f);

      expect(earned(const AchievementFacts(habitCompletions: 1)), {
        AchievementId.firstHabit,
      });
      expect(earned(const AchievementFacts(bestHabitStreak: 6)), isEmpty);
      expect(earned(const AchievementFacts(bestHabitStreak: 7)), {
        AchievementId.streak7,
      });
      expect(earned(const AchievementFacts(bestHabitStreak: 30)), {
        AchievementId.streak7,
        AchievementId.streak30,
      });
      expect(earned(const AchievementFacts(meals: 49)), isEmpty);
      expect(earned(const AchievementFacts(meals: 50)), {
        AchievementId.meals50,
      });
      expect(earned(const AchievementFacts(qualifyingMoves: 25)), {
        AchievementId.moves25,
      });
      expect(earned(const AchievementFacts(transactions: 99)), isEmpty);
      expect(earned(const AchievementFacts(transactions: 100)), {
        AchievementId.spends100,
      });
      expect(earned(const AchievementFacts(milestones: 10)), {
        AchievementId.milestones10,
      });
      expect(earned(const AchievementFacts(questsCompleted: 1)), {
        AchievementId.questComplete,
      });
      expect(earned(const AchievementFacts(bossesDefeated: 3)), {
        AchievementId.firstBoss,
      });
      expect(earned(const AchievementFacts(bossesDefeated: 4)), {
        AchievementId.firstBoss,
        AchievementId.bossHunter,
      });
      expect(earned(const AchievementFacts(rewardedPlays: 1)), {
        AchievementId.firstPlay,
      });
      expect(earned(const AchievementFacts(purchases: 1)), {
        AchievementId.firstPurchase,
      });
      expect(earned(const AchievementFacts(level: 59)), {
        AchievementId.rankD,
        AchievementId.rankC,
        AchievementId.rankB,
        AchievementId.rankA,
        AchievementId.rankS,
      });
      expect(
        earned(const AchievementFacts(level: 60)),
        contains(AchievementId.fullyGrown),
      );
    });

    test('progress is clamped to the target', () {
      final meals = catalog.byId('meals50')!;
      expect(meals.progress(const AchievementFacts(meals: 12)), 12);
      expect(meals.progress(const AchievementFacts(meals: 80)), 50);
      expect(meals.progress(const AchievementFacts(meals: -3)), 0);
    });
  });

  group('AchievementFacts.fromLedger', () {
    test('counts each kind of ledger entry once per id', () {
      final ledger = deriveLedger([
        HabitCompletionSource(habitUid: 'h', habitLevel: 1, date: today),
        HabitCompletionSource(habitUid: 'h', habitLevel: 1, date: today),
        HabitCompletionSource(
          habitUid: 'h',
          habitLevel: 1,
          date: today.addDays(-1),
        ),
        for (var i = 0; i < 3; i++) FoodLogSource(entryUid: 'f$i', date: today),
        ActivityLogSource(
          activityUid: 'short',
          minutes: 4,
          activityLevel: 1,
          date: today,
        ),
        ActivityLogSource(
          activityUid: 'long',
          minutes: 40,
          activityLevel: 1,
          date: today,
        ),
        TransactionLogSource(transactionUid: 't', date: today),
        MilestoneSource(milestoneUid: 'm1', date: today),
        MilestoneSource(milestoneUid: 'm2', date: today),
        LevelUpSource(
          domain: LevelDomain.habit,
          subjectUid: 'h',
          level: 2,
          date: today,
        ),
        QuestCompletionSource(questUid: 'q', date: today),
      ], today: today);

      final facts = AchievementFacts.fromLedger(
        [...ledger, ...ledger], // synced twice
        level: 7,
        bestHabitStreak: 2,
        bossesDefeated: 1,
        rewardedPlays: 4,
        purchases: 0,
      );
      expect(facts.habitCompletions, 2);
      expect(facts.meals, 3);
      expect(facts.qualifyingMoves, 1);
      expect(facts.transactions, 1);
      expect(facts.milestones, 2);
      expect(facts.questsCompleted, 1);
      expect(facts.level, 7);
      expect(facts.bestHabitStreak, 2);
      expect(facts.bossesDefeated, 1);
      expect(facts.rewardedPlays, 4);
      expect(facts.purchases, 0);

      expect(catalog.earned(facts), {
        AchievementId.firstHabit,
        AchievementId.questComplete,
        AchievementId.rankD,
        AchievementId.firstBoss,
        AchievementId.firstPlay,
      });
    });

    test('ignores entries without XP and unknown kinds', () {
      final facts = AchievementFacts.fromLedger(
        [
          LedgerEntry(
            id: 'activity:zero',
            source: 'activity_logs/zero',
            category: XpCategory.health,
            amount: 0,
            date: today,
            policyVersion: 1,
          ),
          LedgerEntry(
            id: 'mystery:x',
            source: 'x/x',
            category: XpCategory.custom,
            amount: 5,
            date: today,
            policyVersion: 1,
          ),
        ],
        level: 1,
        bestHabitStreak: 0,
        bossesDefeated: 0,
        rewardedPlays: 0,
        purchases: 0,
      );
      expect(facts.qualifyingMoves, 0);
      expect(catalog.earned(facts), isEmpty);
    });
  });

  group('LedgerEntryKind', () {
    test('matches the ledger ids of every XP source', () {
      final sources = <XpSource, LedgerEntryKind>{
        HabitCompletionSource(habitUid: 'h', habitLevel: 1, date: today):
            LedgerEntryKind.habitCompletion,
        FoodLogSource(entryUid: 'f', date: today): LedgerEntryKind.foodLog,
        ActivityLogSource(
          activityUid: 'a',
          minutes: 30,
          activityLevel: 1,
          date: today,
        ): LedgerEntryKind.activity,
        TransactionLogSource(transactionUid: 't', date: today):
            LedgerEntryKind.transaction,
        MilestoneSource(milestoneUid: 'm', date: today):
            LedgerEntryKind.milestone,
        LevelUpSource(
          domain: LevelDomain.finance,
          subjectUid: '',
          level: 2,
          date: today,
        ): LedgerEntryKind.levelUp,
        QuestCompletionSource(questUid: 'q', date: today):
            LedgerEntryKind.questCompletion,
      };
      for (final MapEntry(key: source, value: kind) in sources.entries) {
        expect(LedgerEntryKind.of(source.ledgerId), kind);
      }
      expect(LedgerEntryKind.of('unknown:x'), isNull);
    });
  });
}
