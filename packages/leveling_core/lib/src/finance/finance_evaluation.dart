import '../time/local_date.dart';
import 'finance_category.dart';
import 'finance_policy.dart';

/// One transaction reduced to what the rules need, with its amount already
/// converted to INR-PPP.
class FinanceFact {
  const FinanceFact({
    required this.date,
    required this.category,
    required this.amountInr,
  });

  final LocalDate date;
  final FinanceCategory category;
  final double amountInr;

  TransactionKind get kind => category.kind;
}

/// Totals for one calendar month (INR-PPP).
class FinanceMonthSummary {
  FinanceMonthSummary._({
    required this.month,
    required this.loggingDays,
    required this.income,
    required this.spending,
    required this.transfers,
    required this.transferCount,
    required this.investmentIncome,
    required this.spendingByCategory,
    required this.categoriesUsed,
  });

  factory FinanceMonthSummary.of(YearMonth month, Iterable<FinanceFact> facts) {
    final days = <LocalDate>{};
    var income = 0.0, spending = 0.0, transfers = 0.0, investment = 0.0;
    var transferCount = 0;
    final byCategory = <FinanceCategory, double>{};
    final used = <FinanceCategory>{};
    for (final fact in facts) {
      if (!month.contains(fact.date)) continue;
      days.add(fact.date);
      used.add(fact.category);
      switch (fact.kind) {
        case TransactionKind.income:
          income += fact.amountInr;
          if (fact.category == FinanceCategory.investment) {
            investment += fact.amountInr;
          }
        case TransactionKind.expense:
          spending += fact.amountInr;
          byCategory[fact.category] =
              (byCategory[fact.category] ?? 0) + fact.amountInr;
        case TransactionKind.transfer:
          transfers += fact.amountInr;
          transferCount++;
      }
    }
    return FinanceMonthSummary._(
      month: month,
      loggingDays: days.length,
      income: income,
      spending: spending,
      transfers: transfers,
      transferCount: transferCount,
      investmentIncome: investment,
      spendingByCategory: byCategory,
      categoriesUsed: used,
    );
  }

  final YearMonth month;
  final int loggingDays;
  final double income;
  final double spending;
  final double transfers;
  final int transferCount;
  final double investmentIncome;
  final Map<FinanceCategory, double> spendingByCategory;
  final Set<FinanceCategory> categoriesUsed;

  /// What was not spent. Transfers are part of savings, not spending.
  double get savings => income - spending;

  double get savingsRate => income <= 0 ? 0 : savings / income;

  double get essentialSpending => spendingByCategory.entries
      .where((e) => e.key.isEssential)
      .fold(0.0, (sum, e) => sum + e.value);

  /// Categories whose spending exceeded their cap at [level].
  List<FinanceCategory> capBreaches(FinanceLevelPolicy level) => [
    for (final entry in level.monthlyCapsInr.entries)
      if ((spendingByCategory[entry.key] ?? 0) > entry.value) entry.key,
  ];
}

/// Result of checking one month against the level-up criteria.
class FinanceMonthCheck {
  const FinanceMonthCheck({
    required this.summary,
    required this.loggingOk,
    required this.savingsRateOk,
    required this.savingsAmountOk,
    required this.capsOk,
    required this.transferOk,
    required this.breachedCaps,
  });

  final FinanceMonthSummary summary;
  final bool loggingOk;
  final bool savingsRateOk;
  final bool savingsAmountOk;
  final bool capsOk;
  final bool transferOk;
  final List<FinanceCategory> breachedCaps;

  bool get passed =>
      loggingOk && savingsRateOk && savingsAmountOk && capsOk && transferOk;
}

/// Whether the user can claim the next finance level, and why (not).
class FinanceLevelUpStatus {
  const FinanceLevelUpStatus({
    required this.level,
    required this.criteria,
    required this.window,
    required this.passiveIncomeOk,
  });

  final int level;

  /// `null` at the max level.
  final FinanceLevelUpCriteria? criteria;

  /// The most recent complete months counted for this level (oldest first),
  /// at most `criteria.months` long.
  final List<FinanceMonthCheck> window;

  final bool passiveIncomeOk;

  /// Consecutive qualifying months ending with the latest complete month.
  int get qualifyingMonthsInRow {
    var count = 0;
    for (final check in window.reversed) {
      if (!check.passed) break;
      count++;
    }
    return count;
  }

  bool get eligible {
    final c = criteria;
    if (c == null) return false;
    return window.length >= c.months &&
        window.every((m) => m.passed) &&
        passiveIncomeOk;
  }
}

/// Evaluates whether [level] can be advanced from [facts].
///
/// Only complete months that started on or after [levelStartedOn] count, so
/// progress restarts after every level-up (months are the user's local
/// calendar months, [today] decides which month is still in progress).
FinanceLevelUpStatus evaluateFinanceLevelUp({
  required int level,
  required Iterable<FinanceFact> facts,
  required LocalDate today,
  required LocalDate levelStartedOn,
}) {
  final policy = FinancePolicy.forLevel(level);
  final criteria = policy.levelUp;
  if (criteria == null) {
    return FinanceLevelUpStatus(
      level: level,
      criteria: null,
      window: const [],
      passiveIncomeOk: false,
    );
  }

  final factList = facts.toList(growable: false);
  final months = <YearMonth>[];
  for (
    var month = today.yearMonth.previous;
    months.length < criteria.months && !month.firstDay.isBefore(levelStartedOn);
    month = month.previous
  ) {
    months.insert(0, month);
  }

  final window = [
    for (final month in months)
      _check(FinanceMonthSummary.of(month, factList), policy, criteria),
  ];

  var passiveOk = true;
  if (criteria.requirePassiveIncomeCoversEssentials) {
    final passive = window.fold(0.0, (s, m) => s + m.summary.investmentIncome);
    final essentials = window.isEmpty
        ? 0.0
        : window.fold(0.0, (s, m) => s + m.summary.essentialSpending) /
              window.length;
    passiveOk = window.isNotEmpty && passive > 0 && passive >= essentials;
  }

  return FinanceLevelUpStatus(
    level: level,
    criteria: criteria,
    window: window,
    passiveIncomeOk: passiveOk,
  );
}

FinanceMonthCheck _check(
  FinanceMonthSummary summary,
  FinanceLevelPolicy policy,
  FinanceLevelUpCriteria criteria,
) {
  final breaches = summary.capBreaches(policy);
  return FinanceMonthCheck(
    summary: summary,
    loggingOk: summary.loggingDays >= criteria.minLoggingDays,
    savingsRateOk:
        summary.income > 0 && summary.savingsRate >= criteria.minSavingsRate,
    savingsAmountOk: summary.savings >= criteria.minMonthlySavingsInr,
    capsOk: !criteria.requireCapsRespected || breaches.isEmpty,
    transferOk: !criteria.requireSavingsTransfer || summary.transferCount > 0,
    breachedCaps: breaches,
  );
}

/// A heads-up shown on the finance screen for the current month.
enum FinanceAlertKind { overCap, nearCap, spendingAboveIncome, lockedCategory }

class FinanceAlert {
  const FinanceAlert(this.kind, {this.category, this.spentInr, this.capInr});

  final FinanceAlertKind kind;
  final FinanceCategory? category;
  final double? spentInr;
  final int? capInr;
}

/// Alerts for the month in progress at [level].
List<FinanceAlert> financeAlerts({
  required int level,
  required FinanceMonthSummary month,
  double nearCapFraction = 0.8,
}) {
  final policy = FinancePolicy.forLevel(level);
  final alerts = <FinanceAlert>[];
  for (final entry in policy.monthlyCapsInr.entries) {
    final spent = month.spendingByCategory[entry.key] ?? 0;
    if (spent > entry.value) {
      alerts.add(
        FinanceAlert(
          FinanceAlertKind.overCap,
          category: entry.key,
          spentInr: spent,
          capInr: entry.value,
        ),
      );
    } else if (spent >= entry.value * nearCapFraction) {
      alerts.add(
        FinanceAlert(
          FinanceAlertKind.nearCap,
          category: entry.key,
          spentInr: spent,
          capInr: entry.value,
        ),
      );
    }
  }
  if (month.income > 0 && month.spending > month.income) {
    alerts.add(const FinanceAlert(FinanceAlertKind.spendingAboveIncome));
  }
  for (final category in month.categoriesUsed) {
    if (!policy.isUnlocked(category)) {
      alerts.add(
        FinanceAlert(FinanceAlertKind.lockedCategory, category: category),
      );
    }
  }
  return alerts;
}
