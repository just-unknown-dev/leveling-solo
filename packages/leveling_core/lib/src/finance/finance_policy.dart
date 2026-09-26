import 'finance_category.dart';

/// What a month of data must show before a finance level can be claimed.
class FinanceLevelUpCriteria {
  const FinanceLevelUpCriteria({
    required this.months,
    required this.minLoggingDays,
    required this.minSavingsRate,
    required this.minMonthlySavingsInr,
    this.requireCapsRespected = true,
    this.requireSavingsTransfer = false,
    this.requirePassiveIncomeCoversEssentials = false,
  });

  /// Consecutive complete calendar months that must all qualify.
  final int months;

  /// Distinct days with at least one logged transaction, per month.
  final int minLoggingDays;

  /// (income − spending) / income, per month. Transfers are not spending.
  final double minSavingsRate;

  /// Minimum (income − spending) per month, in INR-PPP.
  final int minMonthlySavingsInr;

  /// No category over its monthly cap.
  final bool requireCapsRespected;

  /// At least one savings / investment transfer logged each month.
  final bool requireSavingsTransfer;

  /// Investment income over the whole window covers at least one average
  /// month of essential spending.
  final bool requirePassiveIncomeCoversEssentials;
}

/// Everything that changes with the user's finance level.
class FinanceLevelPolicy {
  const FinanceLevelPolicy({
    required this.level,
    required this.monthlyIncomeTargetInr,
    required this.monthlySavingsTargetInr,
    required this.unlockedIncome,
    required this.unlockedExpense,
    required this.monthlyCapsInr,
    required this.levelUp,
  });

  final int level;

  /// Typical monthly income at this level (INR-PPP); shown as a target.
  final int monthlyIncomeTargetInr;

  /// Suggested monthly savings at this level (INR-PPP).
  final int monthlySavingsTargetInr;

  /// Categories available at this level (cumulative). Savings transfers are
  /// always available. Using a locked category is allowed but flagged.
  final Set<FinanceCategory> unlockedIncome;
  final Set<FinanceCategory> unlockedExpense;

  /// Monthly spending caps (INR-PPP). Categories not listed are uncapped.
  final Map<FinanceCategory, int> monthlyCapsInr;

  /// Criteria to advance; `null` at the max level.
  final FinanceLevelUpCriteria? levelUp;

  bool isUnlocked(FinanceCategory category) => switch (category.kind) {
    TransactionKind.income => unlockedIncome.contains(category),
    TransactionKind.expense => unlockedExpense.contains(category),
    TransactionKind.transfer => true,
  };
}

/// India-first finance progression (version [version]).
///
/// All money values are INR purchasing-power parity (INR-PPP): other
/// currencies are converted with [PppTable], so "₹50,000" means "what ₹50,000
/// buys in India".
abstract final class FinancePolicy {
  static const int version = 1;
  static const int maxLevel = 5;

  static const Set<FinanceCategory> _income1 = {FinanceCategory.salary};
  static const Set<FinanceCategory> _income2 = {
    ..._income1,
    FinanceCategory.gift,
  };
  static const Set<FinanceCategory> _income3 = {
    ..._income2,
    FinanceCategory.business,
  };
  static const Set<FinanceCategory> _income4 = {
    ..._income3,
    FinanceCategory.investment,
  };

  static const Set<FinanceCategory> _expense1 = {
    FinanceCategory.food,
    FinanceCategory.housing,
    FinanceCategory.transport,
    FinanceCategory.bills,
    FinanceCategory.other,
  };
  static const Set<FinanceCategory> _expense2 = {
    ..._expense1,
    FinanceCategory.healthCare,
  };
  static const Set<FinanceCategory> _expense3 = {
    ..._expense2,
    FinanceCategory.education,
    FinanceCategory.entertainment,
  };
  static const Set<FinanceCategory> _expense4 = {
    ..._expense3,
    FinanceCategory.shopping,
  };

  static const List<FinanceLevelPolicy> levels = [
    FinanceLevelPolicy(
      level: 1,
      monthlyIncomeTargetInr: 25000,
      monthlySavingsTargetInr: 5000,
      unlockedIncome: _income1,
      unlockedExpense: _expense1,
      monthlyCapsInr: {
        FinanceCategory.food: 6000,
        FinanceCategory.housing: 8000,
        FinanceCategory.transport: 2000,
        FinanceCategory.bills: 2500,
        FinanceCategory.other: 1500,
      },
      levelUp: FinanceLevelUpCriteria(
        months: 1,
        minLoggingDays: 20,
        minSavingsRate: 0.20,
        minMonthlySavingsInr: 3000,
      ),
    ),
    FinanceLevelPolicy(
      level: 2,
      monthlyIncomeTargetInr: 50000,
      monthlySavingsTargetInr: 12000,
      unlockedIncome: _income2,
      unlockedExpense: _expense2,
      monthlyCapsInr: {
        FinanceCategory.food: 9000,
        FinanceCategory.housing: 15000,
        FinanceCategory.transport: 3500,
        FinanceCategory.bills: 4000,
        FinanceCategory.healthCare: 2500,
        FinanceCategory.other: 2000,
      },
      levelUp: FinanceLevelUpCriteria(
        months: 3,
        minLoggingDays: 15,
        minSavingsRate: 0.24,
        minMonthlySavingsInr: 8000,
        requireSavingsTransfer: true,
      ),
    ),
    FinanceLevelPolicy(
      level: 3,
      monthlyIncomeTargetInr: 100000,
      monthlySavingsTargetInr: 30000,
      unlockedIncome: _income3,
      unlockedExpense: _expense3,
      monthlyCapsInr: {
        FinanceCategory.food: 14000,
        FinanceCategory.housing: 25000,
        FinanceCategory.transport: 6000,
        FinanceCategory.bills: 6000,
        FinanceCategory.entertainment: 5000,
        FinanceCategory.other: 4000,
      },
      levelUp: FinanceLevelUpCriteria(
        months: 3,
        minLoggingDays: 12,
        minSavingsRate: 0.30,
        minMonthlySavingsInr: 20000,
        requireSavingsTransfer: true,
      ),
    ),
    FinanceLevelPolicy(
      level: 4,
      monthlyIncomeTargetInr: 250000,
      monthlySavingsTargetInr: 95000,
      unlockedIncome: _income4,
      unlockedExpense: _expense4,
      monthlyCapsInr: {FinanceCategory.shopping: 15000},
      levelUp: FinanceLevelUpCriteria(
        months: 6,
        minLoggingDays: 10,
        minSavingsRate: 0.38,
        minMonthlySavingsInr: 60000,
        requireSavingsTransfer: true,
        requirePassiveIncomeCoversEssentials: true,
      ),
    ),
    FinanceLevelPolicy(
      level: 5,
      monthlyIncomeTargetInr: 600000,
      monthlySavingsTargetInr: 270000,
      unlockedIncome: {..._income4},
      unlockedExpense: {..._expense4},
      monthlyCapsInr: {},
      levelUp: null,
    ),
  ];

  static FinanceLevelPolicy forLevel(int level) =>
      levels[level.clamp(1, maxLevel) - 1];

  // --- Starting level from onboarding answers ---

  // Weights and cut-offs in tenths (0.6 / 0.4; 0.6, 1.4, 2.2, 3.0) so the
  // weighted score is exact integer arithmetic.
  static const int _incomeWeight = 6;
  static const int _balanceWeight = 4;

  /// Score cut-offs for levels 2..5 (score = weighted tiers, 0..40).
  static const List<int> _bands = [6, 14, 22, 30];

  /// Recommended starting level from self-reported monthly income and bank
  /// balance (both INR-PPP).
  ///
  /// Each input earns one tier per *next* level whose target it meets: income
  /// against levels 2–5 income targets, balance against three months of levels
  /// 2–5 savings targets. The weighted score then maps onto a level. This only
  /// sets where the user starts; it never grants XP.
  static int startLevel({
    required double monthlyIncomeInr,
    required double bankBalanceInr,
  }) {
    final higher = levels.skip(1);
    final incomeTier = _tier(
      monthlyIncomeInr,
      higher.map((l) => l.monthlyIncomeTargetInr * 1.0),
    );
    final balanceTier = _tier(
      bankBalanceInr,
      higher.map((l) => l.monthlySavingsTargetInr * 3.0),
    );
    final score = incomeTier * _incomeWeight + balanceTier * _balanceWeight;
    var level = 1;
    for (final cutoff in _bands) {
      if (score >= cutoff) level++;
    }
    return level;
  }

  static int _tier(double value, Iterable<double> thresholds) =>
      thresholds.where((t) => value >= t).length;
}
