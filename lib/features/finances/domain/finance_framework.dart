import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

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
  });

  final int level;
  final String title;
  final String focus;
  final String levelUpRule;
  final List<String> tips;
}

/// The fixed 4-level financial framework, coaching the user from foundational
/// stability toward long-term wealth. Progression is manual (the user decides
/// when they have met the milestone), mirroring the activity path.
abstract final class FinanceFramework {
  static const List<FinanceLevelInfo> levels = [
    FinanceLevelInfo(
      level: 1,
      title: 'Foundation',
      focus:
          'Audit outflow, build a mini emergency fund, move cash to a HYSA, clear toxic debt.',
      levelUpRule:
          'Advance once you hold a starter emergency fund and track every expense.',
      tips: [
        'Log every expense for a full month to see where money actually goes.',
        'Build a starter emergency fund of one month of essentials.',
        'Move idle cash to a high-yield savings account.',
        'Attack the highest-interest debt first.',
      ],
    ),
    FinanceLevelInfo(
      level: 2,
      title: 'Framework',
      focus:
          'Automate savings, capture the full employer match, grow a 3-6 month fund, optimize fixed costs.',
      levelUpRule:
          'Advance once savings are automated and you have a 3-month fund.',
      tips: [
        'Automate a transfer to savings on payday.',
        'Contribute enough to capture the full employer match.',
        'Grow the emergency fund to 3-6 months of expenses.',
        'Renegotiate or cut recurring fixed costs.',
      ],
    ),
    FinanceLevelInfo(
      level: 3,
      title: 'The Engine',
      focus:
          'Invest in low-cost index funds, fill tax-advantaged accounts, spend on what you value.',
      levelUpRule:
          'Advance once you invest consistently across tax-advantaged accounts.',
      tips: [
        'Invest regularly in broad, low-cost index funds.',
        'Maximize tax-advantaged accounts before taxable ones.',
        'Align spending with your values; cut the rest.',
        'Increase your savings rate with every raise.',
      ],
    ),
    FinanceLevelInfo(
      level: 4,
      title: 'The Horizon',
      focus:
          'Refine asset allocation, build income streams, run proactive tax strategy.',
      levelUpRule: 'The horizon is ongoing — protect and rebalance the engine.',
      tips: [
        'Rebalance your asset allocation on a schedule.',
        'Build additional income streams.',
        'Plan taxes proactively, not at the deadline.',
        'Review your plan against long-term goals each year.',
      ],
    ),
  ];

  static const int maxLevel = 4;

  static FinanceLevelInfo forLevel(int level) =>
      levels[(level.clamp(1, maxLevel)) - 1];

  static bool canLevelUp(int level) => level < maxLevel;
}
