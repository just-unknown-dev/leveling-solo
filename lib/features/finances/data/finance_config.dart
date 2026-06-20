import '../domain/finance_framework.dart';

class FinanceConfigData {
  const FinanceConfigData({
    required this.meta,
    required this.levels,
    required this.categories,
    required this.tags,
  });

  final FinanceMetaConfig meta;
  final List<FinanceLevelConfig> levels;
  final List<FinanceCategoryConfig> categories;
  final List<FinanceTagConfig> tags;
}

class FinanceMetaConfig {
  const FinanceMetaConfig({
    required this.frameworkName,
    required this.version,
    required this.initialScore,
  });

  final String frameworkName;
  final String version;
  final InitialScoreConfig initialScore;
}

class InitialScoreConfig {
  const InitialScoreConfig({
    required this.incomeWeight,
    required this.balanceWeight,
    required this.bands,
  });

  final double incomeWeight;
  final double balanceWeight;
  final List<ScoreBand> bands;
}

class ScoreBand {
  const ScoreBand({
    required this.level,
    required this.min,
    required this.maxExclusive,
  });

  final int level;
  final double min;
  final double? maxExclusive;

  bool matches(double value) {
    final aboveMin = value >= min;
    final belowMax = maxExclusive == null || value < maxExclusive!;
    return aboveMin && belowMax;
  }
}

class FinanceLevelConfig {
  const FinanceLevelConfig({
    required this.level,
    required this.title,
    required this.stage,
    required this.focus,
    required this.objective,
    required this.levelUpRule,
    required this.tips,
    required this.creditStatus,
    required this.creditActions,
    required this.debitStatus,
    required this.debitActions,
    required this.inrTargets,
    required this.unlockIncomeCategories,
    required this.unlockExpenseCategories,
    required this.expenseCaps,
  });

  final int level;
  final String title;
  final String stage;
  final String focus;
  final String objective;
  final String levelUpRule;
  final List<String> tips;
  final String creditStatus;
  final List<String> creditActions;
  final String debitStatus;
  final List<String> debitActions;
  final FinanceLevelInrTargets inrTargets;
  final List<String> unlockIncomeCategories;
  final List<String> unlockExpenseCategories;
  final Map<String, double> expenseCaps;

  FinanceLevelInfo toDomain() => FinanceLevelInfo(
    level: level,
    title: title,
    stage: stage,
    focus: focus,
    objective: objective,
    levelUpRule: levelUpRule,
    tips: tips,
    creditStatus: creditStatus,
    creditActions: creditActions,
    debitStatus: debitStatus,
    debitActions: debitActions,
  );
}

class FinanceLevelInrTargets {
  const FinanceLevelInrTargets({
    required this.monthlyIncome,
    required this.monthlySavingsTarget,
  });

  final double monthlyIncome;
  final double monthlySavingsTarget;
}

class FinanceCategoryConfig {
  const FinanceCategoryConfig({
    required this.key,
    required this.type,
    required this.subcategories,
  });

  final String key;
  final String type;
  final List<String> subcategories;
}

class FinanceTagConfig {
  const FinanceTagConfig({
    required this.tag,
    required this.type,
    required this.category,
  });

  final String tag;
  final String type;
  final String category;
}
