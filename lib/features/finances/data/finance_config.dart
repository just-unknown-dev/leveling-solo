import '../domain/finance_framework.dart';

/// Descriptive finance content loaded from `assets/data/finances/`.
///
/// Only copy lives here (level text, subcategories, suggested tags). Every
/// number the rules use is in `FinancePolicy` (leveling_core).
class FinanceConfigData {
  const FinanceConfigData({
    required this.frameworkName,
    required this.levels,
    required this.categories,
    required this.tags,
  });

  final String frameworkName;
  final List<FinanceLevelInfo> levels;
  final List<FinanceCategoryConfig> categories;
  final List<FinanceTagConfig> tags;

  FinanceLevelInfo levelInfo(int level) {
    for (final info in levels) {
      if (info.level == level) return info;
    }
    return FinanceLevelInfo.placeholder(level);
  }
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
