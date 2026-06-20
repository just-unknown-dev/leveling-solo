import 'finance_framework.dart';
import '../data/finance_config.dart';

/// Per-level category unlock policy and monthly spending cap data.
///
/// Categories at each level are the *cumulative* set of allowed categories.
/// A category not in the allowed set for the user's current level is "locked" —
/// it still appears in the picker but with a visual lock badge and a soft
/// warning that requires explicit confirmation before saving.
///
/// Spending caps are fixed monthly maximums per category.  [null] means
/// uncapped (the cap has been removed at that level).
abstract final class FinanceCategoryPolicy {
  static const Map<int, List<TransactionCategory>> _defaultUnlockedIncome = {
    1: [TransactionCategory.salary],
    2: [TransactionCategory.salary, TransactionCategory.gift],
    3: [
      TransactionCategory.salary,
      TransactionCategory.gift,
      TransactionCategory.business,
    ],
    4: [
      TransactionCategory.salary,
      TransactionCategory.gift,
      TransactionCategory.business,
      TransactionCategory.investment,
    ],
    5: [
      TransactionCategory.salary,
      TransactionCategory.gift,
      TransactionCategory.business,
      TransactionCategory.investment,
    ],
  };

  static const Map<int, List<TransactionCategory>> _defaultUnlockedExpense = {
    1: [
      TransactionCategory.food,
      TransactionCategory.housing,
      TransactionCategory.transport,
      TransactionCategory.bills,
      TransactionCategory.other,
    ],
    2: [
      TransactionCategory.food,
      TransactionCategory.housing,
      TransactionCategory.transport,
      TransactionCategory.bills,
      TransactionCategory.savings,
      TransactionCategory.healthCare,
      TransactionCategory.other,
    ],
    3: [
      TransactionCategory.food,
      TransactionCategory.housing,
      TransactionCategory.transport,
      TransactionCategory.bills,
      TransactionCategory.savings,
      TransactionCategory.healthCare,
      TransactionCategory.education,
      TransactionCategory.entertainment,
      TransactionCategory.other,
    ],
    4: [
      TransactionCategory.food,
      TransactionCategory.housing,
      TransactionCategory.transport,
      TransactionCategory.bills,
      TransactionCategory.savings,
      TransactionCategory.healthCare,
      TransactionCategory.education,
      TransactionCategory.entertainment,
      TransactionCategory.shopping,
      TransactionCategory.other,
    ],
    5: TransactionCategory.values,
  };

  static const Map<int, Map<TransactionCategory, double?>> _defaultMonthlyCaps =
      {
        1: {
          TransactionCategory.food: 300,
          TransactionCategory.housing: 1200,
          TransactionCategory.transport: 150,
          TransactionCategory.bills: 250,
          TransactionCategory.other: 100,
        },
        2: {
          TransactionCategory.food: 450,
          TransactionCategory.housing: 1500,
          TransactionCategory.transport: 250,
          TransactionCategory.bills: 350,
          TransactionCategory.savings: 600,
          TransactionCategory.healthCare: 200,
          TransactionCategory.other: 200,
        },
        3: {
          TransactionCategory.food: 600,
          TransactionCategory.housing: 2000,
          TransactionCategory.transport: 350,
          TransactionCategory.bills: 500,
          TransactionCategory.savings: null,
          TransactionCategory.healthCare: null,
          TransactionCategory.education: null,
          TransactionCategory.entertainment: 400,
          TransactionCategory.other: 300,
        },
        4: {
          TransactionCategory.food: null,
          TransactionCategory.housing: null,
          TransactionCategory.transport: null,
          TransactionCategory.bills: null,
          TransactionCategory.savings: null,
          TransactionCategory.healthCare: null,
          TransactionCategory.education: null,
          TransactionCategory.entertainment: null,
          TransactionCategory.shopping: 800,
          TransactionCategory.other: null,
        },
        5: {},
      };

  static Map<int, List<TransactionCategory>> _unlockedIncome =
      Map<int, List<TransactionCategory>>.from(_defaultUnlockedIncome);
  static Map<int, List<TransactionCategory>> _unlockedExpense =
      Map<int, List<TransactionCategory>>.from(_defaultUnlockedExpense);
  static Map<int, Map<TransactionCategory, double?>> _monthlyCaps =
      Map<int, Map<TransactionCategory, double?>>.from(_defaultMonthlyCaps);

  static InitialScoreConfig _initialScore = const InitialScoreConfig(
    incomeWeight: 0.6,
    balanceWeight: 0.4,
    bands: [
      ScoreBand(level: 1, min: 0, maxExclusive: 0.6),
      ScoreBand(level: 2, min: 0.6, maxExclusive: 1.4),
      ScoreBand(level: 3, min: 1.4, maxExclusive: 2.2),
      ScoreBand(level: 4, min: 2.2, maxExclusive: 3.0),
      ScoreBand(level: 5, min: 3.0, maxExclusive: null),
    ],
  );

  static List<double> _incomeTierThresholds = const [1000, 3000, 7000, 20000];
  static List<double> _balanceTierThresholds = const [500, 3000, 15000, 50000];

  static void configureFromJson(FinanceConfigData config) {
    final income = <int, List<TransactionCategory>>{};
    final expense = <int, List<TransactionCategory>>{};
    final caps = <int, Map<TransactionCategory, double?>>{};

    for (final levelConfig in config.levels) {
      final level = levelConfig.level.clamp(1, FinanceFramework.maxLevel);

      final resolvedIncome = <TransactionCategory>{};
      for (final key in levelConfig.unlockIncomeCategories) {
        if (key == '*') {
          resolvedIncome.addAll(
            TransactionCategory.values.where((c) => c.isIncome),
          );
          continue;
        }
        resolvedIncome.add(TransactionCategory.fromName(key));
      }
      income[level] = resolvedIncome.toList(growable: false);

      final resolvedExpense = <TransactionCategory>{};
      for (final key in levelConfig.unlockExpenseCategories) {
        if (key == '*') {
          resolvedExpense.addAll(
            TransactionCategory.values.where((c) => !c.isIncome),
          );
          continue;
        }
        resolvedExpense.add(TransactionCategory.fromName(key));
      }
      expense[level] = resolvedExpense.toList(growable: false);

      // Parse expense caps for this level
      final levelCaps = <TransactionCategory, double?>{};
      for (final entry in levelConfig.expenseCaps.entries) {
        final category = TransactionCategory.fromName(entry.key);
        levelCaps[category] = entry.value;
      }
      if (levelCaps.isNotEmpty) {
        caps[level] = levelCaps;
      }
    }

    if (income.isNotEmpty) {
      _unlockedIncome = income;
    }
    if (expense.isNotEmpty) {
      _unlockedExpense = expense;
    }
    if (caps.isNotEmpty) {
      _monthlyCaps = caps;
    }
    _initialScore = config.meta.initialScore;

    final levelTargets = config.levels.toList()
      ..sort((a, b) => a.level.compareTo(b.level));
    if (levelTargets.length >= 4) {
      _incomeTierThresholds = levelTargets
          .take(4)
          .map((e) => e.inrTargets.monthlyIncome)
          .toList(growable: false);

      // Bank-balance tiers are derived from monthly savings targets.
      // We use a 3x monthly buffer as the baseline balance expectation.
      _balanceTierThresholds = levelTargets
          .take(4)
          .map((e) => e.inrTargets.monthlySavingsTarget * 3)
          .toList(growable: false);
    }
  }

  static bool isUnlocked(
    int level,
    TransactionType type,
    TransactionCategory category,
  ) {
    final map = type == TransactionType.income
        ? _unlockedIncome
        : _unlockedExpense;
    final allowed = map[level.clamp(1, FinanceFramework.maxLevel)] ?? const [];
    return allowed.contains(category);
  }

  static double? monthlyCapFor(int level, TransactionCategory category) {
    final levelCaps = _monthlyCaps[level.clamp(1, FinanceFramework.maxLevel)];
    if (levelCaps == null) return null;
    if (!levelCaps.containsKey(category)) return null;
    return levelCaps[category];
  }

  static int minLevelFor(TransactionType type, TransactionCategory category) {
    final map = type == TransactionType.income
        ? _unlockedIncome
        : _unlockedExpense;
    for (var lvl = 1; lvl <= FinanceFramework.maxLevel; lvl++) {
      final allowed = map[lvl] ?? const [];
      if (allowed.contains(category)) return lvl;
    }
    return FinanceFramework.maxLevel;
  }
}

/// Calculates the recommended starting finance level from onboarding inputs.
///
/// Uses Option B weighted score:
///   score = 0.6 * incomeTier + 0.4 * balanceTier
/// then maps score bands to level 1..5.
int calculateFinanceStartLevel({
  required double monthlyIncome,
  required double bankBalance,
  double currencyModifier = 1.0,
}) {
  final safeModifier = currencyModifier <= 0 ? 1.0 : currencyModifier;
  final adjustedIncome = monthlyIncome * safeModifier;
  final adjustedBalance = bankBalance * safeModifier;

  final incomeTier = _tierFor(
    adjustedIncome,
    FinanceCategoryPolicy._incomeTierThresholds,
  );

  final balanceTier = _tierFor(
    adjustedBalance,
    FinanceCategoryPolicy._balanceTierThresholds,
  );

  final score =
      (incomeTier * FinanceCategoryPolicy._initialScore.incomeWeight) +
      (balanceTier * FinanceCategoryPolicy._initialScore.balanceWeight);

  for (final band in FinanceCategoryPolicy._initialScore.bands) {
    if (band.matches(score)) return band.level;
  }

  return FinanceFramework.maxLevel;
}

int _tierFor(double value, List<double> thresholds) {
  var tier = 0;
  for (final threshold in thresholds) {
    if (value < threshold) return tier;
    tier++;
  }
  return thresholds.length;
}
