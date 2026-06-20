import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../data/finance_config.dart';

/// Whether a transaction adds to or subtracts from the balance.
enum TransactionType {
  income,
  expense;

  String get title => switch (this) {
    TransactionType.income => 'Income',
    TransactionType.expense => 'Expense',
  };

  IconData get icon => switch (this) {
    TransactionType.income => Icons.south_west_rounded,
    TransactionType.expense => Icons.north_east_rounded,
  };

  Color get color => switch (this) {
    TransactionType.income => AppColors.success,
    TransactionType.expense => AppColors.danger,
  };

  /// +1 for income, -1 for expense — used to compute signed amounts.
  int get sign => this == TransactionType.income ? 1 : -1;

  static TransactionType fromName(String name) => TransactionType.values
      .firstWhere((t) => t.name == name, orElse: () => TransactionType.expense);
}

/// A spending or earning category. Income categories feed [TransactionType.income];
/// the rest are expense buckets used for the breakdown chart.
enum TransactionCategory {
  // Income
  salary,
  business,
  investment,
  gift,
  // Expense
  food,
  housing,
  transport,
  bills,
  shopping,
  healthCare,
  entertainment,
  education,
  savings,
  other;

  String get title => switch (this) {
    TransactionCategory.salary => 'Salary',
    TransactionCategory.business => 'Business',
    TransactionCategory.investment => 'Investment',
    TransactionCategory.gift => 'Gift',
    TransactionCategory.food => 'Food',
    TransactionCategory.housing => 'Housing',
    TransactionCategory.transport => 'Transport',
    TransactionCategory.bills => 'Bills',
    TransactionCategory.shopping => 'Shopping',
    TransactionCategory.healthCare => 'Health',
    TransactionCategory.entertainment => 'Fun',
    TransactionCategory.education => 'Education',
    TransactionCategory.savings => 'Savings',
    TransactionCategory.other => 'Other',
  };

  IconData get icon => switch (this) {
    TransactionCategory.salary => Icons.payments_rounded,
    TransactionCategory.business => Icons.storefront_rounded,
    TransactionCategory.investment => Icons.trending_up_rounded,
    TransactionCategory.gift => Icons.card_giftcard_rounded,
    TransactionCategory.food => Icons.restaurant_rounded,
    TransactionCategory.housing => Icons.home_rounded,
    TransactionCategory.transport => Icons.directions_bus_rounded,
    TransactionCategory.bills => Icons.receipt_long_rounded,
    TransactionCategory.shopping => Icons.shopping_bag_rounded,
    TransactionCategory.healthCare => Icons.local_hospital_rounded,
    TransactionCategory.entertainment => Icons.movie_rounded,
    TransactionCategory.education => Icons.school_rounded,
    TransactionCategory.savings => Icons.savings_rounded,
    TransactionCategory.other => Icons.category_rounded,
  };

  /// A stable accent color used for chart slices and chips.
  Color get color => switch (this) {
    TransactionCategory.salary => AppColors.success,
    TransactionCategory.business => AppColors.secondary,
    TransactionCategory.investment => AppColors.primaryBright,
    TransactionCategory.gift => AppColors.tertiary,
    TransactionCategory.food => const Color(0xFFFF8A5C),
    TransactionCategory.housing => const Color(0xFF6C8BFF),
    TransactionCategory.transport => const Color(0xFF4ECDC4),
    TransactionCategory.bills => const Color(0xFFFFB020),
    TransactionCategory.shopping => const Color(0xFFFF7AC6),
    TransactionCategory.healthCare => const Color(0xFF26DE81),
    TransactionCategory.entertainment => const Color(0xFFB08BFF),
    TransactionCategory.education => const Color(0xFF5C9DFF),
    TransactionCategory.savings => const Color(0xFFFFD166),
    TransactionCategory.other => AppColors.textMuted,
  };

  bool get isIncome => switch (this) {
    TransactionCategory.salary ||
    TransactionCategory.business ||
    TransactionCategory.investment ||
    TransactionCategory.gift => true,
    _ => false,
  };

  static TransactionCategory fromName(String name) =>
      TransactionCategory.values.firstWhere(
        (c) => c.name == name,
        orElse: () => TransactionCategory.other,
      );

  /// Categories appropriate for the given [type].
  static List<TransactionCategory> forType(TransactionType type) =>
      TransactionCategory.values
          .where((c) => c.isIncome == (type == TransactionType.income))
          .toList();
}

/// Convenience list of expense categories (used for the breakdown chart).
List<TransactionCategory> get expenseCategories =>
    TransactionCategory.values.where((c) => !c.isIncome).toList();

/// One stage of the 4-level financial growth path.
class FinanceLevelInfo {
  const FinanceLevelInfo({
    required this.level,
    required this.title,
    required this.focus,
    required this.levelUpRule,
    required this.tips,
    required this.stage,
    required this.objective,
    required this.creditStatus,
    required this.creditActions,
    required this.debitStatus,
    required this.debitActions,
  });

  final int level;
  final String title;
  final String focus;
  final String levelUpRule;
  final List<String> tips;
  final String stage;
  final String objective;
  final String creditStatus;
  final List<String> creditActions;
  final String debitStatus;
  final List<String> debitActions;
}

/// The 5-level Progressive Financial Evolution Framework, from foundational
/// stability to corporate asset architecture and absolute autonomy.
/// Progression is manual — the user decides when the milestone is met.
abstract final class FinanceFramework {
  static const List<FinanceLevelInfo> _defaultLevels = [
    FinanceLevelInfo(
      level: 1,
      title: 'The Foundation',
      stage: 'Survival & Stability',
      focus:
          'Stop financial bleeding, eliminate high-risk liabilities, and establish basic liquidity.',
      objective:
          'Track 100% of outflows, maintain zero-tolerance for new high-interest debt, and keep emergency cash strictly isolated.',
      levelUpRule:
          'Advance once you hold a starter emergency fund and have tracked every expense for 30 days.',
      tips: [
        'Track 100% of outflows for a consecutive 30-day window to build accurate baselines.',
        'Maintain zero-tolerance for new high-interest consumer debt.',
        'Build a mini emergency fund (1 month essentials) in a separate account.',
        'Deploy Debt Avalanche (highest interest first) or Debt Snowball (lowest balance first).',
        'Conduct a subscription audit — terminate all ghost or underutilized recurring services.',
      ],
      creditStatus: 'Restrictive / Defensive',
      creditActions: [
        'Freeze all non-essential credit card utilization immediately.',
        'Deploy Debt Avalanche or Debt Snowball method.',
        'Negotiate with creditors for lower rates or consolidated payment structures.',
      ],
      debitStatus: 'Aggressive Reduction',
      debitActions: [
        'Conduct a comprehensive subscription audit; terminate all ghost services.',
        'Enforce strict caps on variable discretionary spending.',
        'Transition all debit card use to manual transaction logging to enforce friction.',
      ],
    ),
    FinanceLevelInfo(
      level: 2,
      title: 'The Framework',
      stage: 'Automation & Optimization',
      focus:
          'Remove human willpower from the savings loop, optimize structural bills, and shield core stability.',
      objective:
          'Pay yourself first via automation, never leave employer match unutilized, and scale liquidity reserves.',
      levelUpRule:
          'Advance once savings are fully automated and you hold a 3-month emergency fund.',
      tips: [
        'Pay yourself first: automate investment allocations to trigger the exact day income lands.',
        'Never leave an employer retirement match unutilized — it is a guaranteed 100% return.',
        'Scale liquidity to shield against macro disruptions like job transitions.',
        'Ensure credit cards are paid in full automatically every billing cycle.',
        'Run annual renegotiations for fixed baseline costs (internet, insurance, software).',
      ],
      creditStatus: 'Monitored Optimization',
      creditActions: [
        'Ensure credit cards are paid in full automatically every billing cycle.',
        'Maintain aggregate credit utilization below 30%.',
        'Avoid opening unnecessary store cards or consumer lines.',
      ],
      debitStatus: 'Systematized Automation',
      debitActions: [
        'Automate fixed monthly bills to prevent late fees.',
        'Run annual renegotiations for fixed baseline costs.',
        'Establish a secondary isolated debit account for automated discretionary spending.',
      ],
    ),
    FinanceLevelInfo(
      level: 3,
      title: 'The Engine',
      stage: 'Investing & Growth',
      focus:
          'Transition from cash hoarding to purchasing productive, compounding assets.',
      objective:
          'Prioritize low-cost index funds, max tax-advantaged accounts, adopt value-based spending.',
      levelUpRule:
          'Advance once you invest consistently in index funds and max tax-advantaged account contributions.',
      tips: [
        'Prioritize low-cost, broad-market index funds and ETFs over speculative stock picking.',
        'Max out tax-advantaged accounts before deploying to fully taxable environments.',
        'Adopt value-based spending: cut low-fulfillment categories to fund high-fulfillment ones.',
        'Utilize credit instruments solely for cash flow timing and reward ecosystems.',
        'Execute automated monthly sweeps of surplus checking into brokerage.',
      ],
      creditStatus: 'Strategic Leverage',
      creditActions: [
        'Utilize premium credit instruments solely for cash flow timing and reward ecosystems.',
        'Keep consumer debt exposure at zero.',
        'Monitor credit reports quarterly for inaccuracies or unauthorized inquiries.',
      ],
      debitStatus: 'Value-Based Arbitrage',
      debitActions: [
        'Uncap spending on categories that directly boost health, education, or efficiency.',
        'Execute automated monthly sweeps of surplus checking into brokerage.',
        'Establish a firm cap on lifestyle inflation whenever active income jumps.',
      ],
    ),
    FinanceLevelInfo(
      level: 4,
      title: 'The Horizon',
      stage: 'Advanced Wealth & Freedom',
      focus:
          'Decouple passive cash flow from active physical time by scaling income ceilings.',
      objective:
          'Treat active income as a tool to purchase equity, deploy capital into asymmetric risk, and buy back time.',
      levelUpRule:
          'Advance once passive income covers at least one month of living expenses independently.',
      tips: [
        'Treat active income as a tool to purchase equity or launch scalable digital assets.',
        'Deploy capital into asymmetric risk profiles — capped downside, multifold upside.',
        'Buy back time by outsourcing non-core, low-value tasks.',
        'Explore asset-backed lending where interest sits well below asset growth rates.',
        'Shift debit allocations from consumer purchases to high-quality operational inputs.',
      ],
      creditStatus: 'Asset-Collateralized Leverage',
      creditActions: [
        'Explore structured asset-backed lending against secure securities or real estate equity.',
        'Utilize business credit lines to accelerate projects without draining personal cash.',
        'Strictly isolate personal assets from liability risks of speculative ventures.',
      ],
      debitStatus: 'Operational Scaling',
      debitActions: [
        'Shift debit allocations to high-quality operational inputs: contractors, AI tools, infrastructure.',
        'Transition personal spending into tax-deductible operational outlays where viable.',
        'Implement high-friction frameworks for large-scale capital deployments.',
      ],
    ),
    FinanceLevelInfo(
      level: 5,
      title: 'The Architecture',
      stage: 'Legacy, Autonomy & Enterprise',
      focus:
          'Establish bulletproof entity systems, achieve absolute sovereign mobility, ensure multi-generational preservation.',
      objective:
          'Transition from individual taxpayer to enterprise framework, protect via geographic arbitrage, orchestrate systemic wealth platforms.',
      levelUpRule:
          'Architecture is ongoing — orchestrate, protect, and compound across generations.',
      tips: [
        'Transition financial identity to an enterprise framework using corporate holdings.',
        'Protect against localized exposure through geographic arbitrage and multi-currency holdings.',
        'Orchestrate systemic wealth platforms that compound independently of your active input.',
        'Deploy institutional-grade credit lines and syndication strategies to scale enterprises.',
        'Direct capital to philanthropic foundations or legacy endowments to minimize tax drag.',
      ],
      creditStatus: 'Institutional & Venture Leverage',
      creditActions: [
        'Deploy institutional-grade lines of credit, corporate venture debt, and syndication.',
        'Utilize complex corporate credit architectures across parent companies and subsidiaries.',
        'Insulate personal credit profiles through structured corporate limited liability protections.',
      ],
      debitStatus: 'Capital Orchestration',
      debitActions: [
        'Manage outflows through corporate board allocations and CapEx strategies.',
        'Direct capital to legal, tax, and trust advisory panels to safeguard systemic value.',
        'Deploy capital into philanthropic foundations or legacy endowments.',
      ],
    ),
  ];

  static List<FinanceLevelInfo> _levels = List<FinanceLevelInfo>.from(
    _defaultLevels,
  );

  static List<FinanceLevelInfo> get levels => _levels;

  static int get maxLevel => _levels.length;

  static void configureFromJson(FinanceConfigData config) {
    final mapped = config.levels.map((entry) => entry.toDomain()).toList()
      ..sort((a, b) => a.level.compareTo(b.level));
    if (mapped.isNotEmpty) {
      _levels = mapped;
    }
  }

  static void resetToDefaults() {
    _levels = List<FinanceLevelInfo>.from(_defaultLevels);
  }

  static FinanceLevelInfo forLevel(int level) =>
      levels[level.clamp(1, maxLevel) - 1];

  static bool canLevelUp(int level) => level < maxLevel;
}
