import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';

/// Display properties for [TransactionKind] (rules live in leveling_core).
extension TransactionKindUi on TransactionKind {
  String get title => switch (this) {
    TransactionKind.income => L10n.current.financeKindIncome,
    TransactionKind.expense => L10n.current.financeKindExpense,
    TransactionKind.transfer => L10n.current.financeKindTransfer,
  };

  IconData get icon => switch (this) {
    TransactionKind.income => Icons.south_west_rounded,
    TransactionKind.expense => Icons.north_east_rounded,
    TransactionKind.transfer => Icons.savings_rounded,
  };

  /// The kind's accent in the active theme: calm colours, so everyday
  /// spending never reads as an error (danger is kept for real warnings).
  Color colorIn(AppTokens t) => switch (this) {
    TransactionKind.income => t.positive,
    TransactionKind.expense => t.areaMoney,
    TransactionKind.transfer => t.mana,
  };

  /// Sign shown before amounts in lists.
  String get sign => switch (this) {
    TransactionKind.income => '+',
    TransactionKind.expense => '-',
    TransactionKind.transfer => '→',
  };
}

/// Display properties for [FinanceCategory].
extension FinanceCategoryUi on FinanceCategory {
  String get title => switch (this) {
    FinanceCategory.salary => L10n.current.financeCategorySalary,
    FinanceCategory.business => L10n.current.financeCategoryBusiness,
    FinanceCategory.investment => L10n.current.financeCategoryInvestment,
    FinanceCategory.gift => L10n.current.financeCategoryGift,
    FinanceCategory.food => L10n.current.financeCategoryFood,
    FinanceCategory.housing => L10n.current.financeCategoryHousing,
    FinanceCategory.transport => L10n.current.financeCategoryTransport,
    FinanceCategory.bills => L10n.current.financeCategoryBills,
    FinanceCategory.shopping => L10n.current.financeCategoryShopping,
    FinanceCategory.healthCare => L10n.current.financeCategoryHealth,
    FinanceCategory.entertainment => L10n.current.financeCategoryFun,
    FinanceCategory.education => L10n.current.financeCategoryEducation,
    FinanceCategory.other => L10n.current.financeCategoryOther,
    FinanceCategory.savings => L10n.current.financeCategorySavings,
  };

  IconData get icon => switch (this) {
    FinanceCategory.salary => Icons.payments_rounded,
    FinanceCategory.business => Icons.storefront_rounded,
    FinanceCategory.investment => Icons.trending_up_rounded,
    FinanceCategory.gift => Icons.card_giftcard_rounded,
    FinanceCategory.food => Icons.restaurant_rounded,
    FinanceCategory.housing => Icons.home_rounded,
    FinanceCategory.transport => Icons.directions_bus_rounded,
    FinanceCategory.bills => Icons.receipt_long_rounded,
    FinanceCategory.shopping => Icons.shopping_bag_rounded,
    FinanceCategory.healthCare => Icons.local_hospital_rounded,
    FinanceCategory.entertainment => Icons.movie_rounded,
    FinanceCategory.education => Icons.school_rounded,
    FinanceCategory.other => Icons.category_rounded,
    FinanceCategory.savings => Icons.savings_rounded,
  };

  /// A stable accent for chart slices and icons, taken from the theme's
  /// tokens. Expense categories (the only ones in the spending chart) all
  /// get distinct hues.
  Color colorIn(AppTokens t) => switch (this) {
    FinanceCategory.salary => t.positive,
    FinanceCategory.business => t.areaHabits,
    FinanceCategory.investment => t.mana,
    FinanceCategory.gift => t.areaQuests,
    FinanceCategory.food => t.gem(PlayerRank.a).stroke,
    FinanceCategory.housing => t.areaHabits,
    FinanceCategory.transport => t.mana,
    FinanceCategory.bills => t.reward,
    FinanceCategory.shopping => t.areaQuests,
    FinanceCategory.healthCare => t.areaHealth,
    FinanceCategory.entertainment => t.gem(PlayerRank.b).stroke,
    FinanceCategory.education => t.danger,
    FinanceCategory.other => t.muted,
    FinanceCategory.savings => t.areaMoney,
  };
}

/// Descriptive copy for one stage of the finance path. The numbers (targets,
/// caps, criteria) live in [FinancePolicy].
class FinanceLevelInfo {
  const FinanceLevelInfo({
    required this.level,
    required this.title,
    required this.focus,
    required this.tips,
    required this.stage,
    required this.objective,
    required this.creditStatus,
    required this.creditActions,
    required this.debitStatus,
    required this.debitActions,
  });

  /// Placeholder used only if the level copy failed to load.
  factory FinanceLevelInfo.placeholder(int level) => FinanceLevelInfo(
    level: level,
    title: L10n.current.commonLevel(level),
    focus: '',
    tips: const [],
    stage: '',
    objective: '',
    creditStatus: '',
    creditActions: const [],
    debitStatus: '',
    debitActions: const [],
  );

  final int level;
  final String title;
  final String focus;
  final List<String> tips;
  final String stage;
  final String objective;
  final String creditStatus;
  final List<String> creditActions;
  final String debitStatus;
  final List<String> debitActions;
}
