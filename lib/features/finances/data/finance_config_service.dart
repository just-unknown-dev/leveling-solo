import '../../../core/data/config/config_parser.dart';
import '../../../core/data/config/config_registry.dart';
import '../domain/finance_categories.dart';
import '../domain/finance_framework.dart';
import 'finance_config.dart';

class FinanceConfigService {
  FinanceConfigService(this._registry);

  final ConfigRegistry _registry;

  static const String levelsPath = 'assets/data/finances/finance_levels.json';
  static const String categoriesPath =
      'assets/data/finances/finance_categories.json';
  static const String tagsPath = 'assets/data/finances/finance_tags.json';
  static const String metaPath = 'assets/data/finances/finances.json';

  late final FinanceConfigData _config;

  Future<void> load() async {
    final meta = await _registry.preload<FinanceMetaConfig>(
      metaPath,
      const FunctionConfigParser(_parseMeta),
    );
    final levels = await _registry.preload<List<FinanceLevelConfig>>(
      levelsPath,
      const FunctionConfigParser(_parseLevels),
    );
    final categories = await _registry.preload<List<FinanceCategoryConfig>>(
      categoriesPath,
      const FunctionConfigParser(_parseCategories),
    );
    final tags = await _registry.preload<List<FinanceTagConfig>>(
      tagsPath,
      const FunctionConfigParser(_parseTags),
    );

    _config = FinanceConfigData(
      meta: meta,
      levels: levels,
      categories: categories,
      tags: tags,
    );

    // Push runtime configuration into existing finance domain accessors.
    FinanceFramework.configureFromJson(_config);
    FinanceCategoryPolicy.configureFromJson(_config);
  }

  FinanceConfigData get config => _config;

  static FinanceMetaConfig _parseMeta(Object? raw) {
    final map = _asMap(raw, 'finances.json');
    final initial = _asMap(map['initial_score'], 'initial_score');
    final bandsRaw = _asList(initial['bands'], 'initial_score.bands');
    final bands = bandsRaw.map((item) {
      final b = _asMap(item, 'score band');
      return ScoreBand(
        level: _asInt(b['level'], 'band.level'),
        min: _asDouble(b['min'], 'band.min'),
        maxExclusive: b['max_exclusive'] == null
            ? null
            : _asDouble(b['max_exclusive'], 'band.max_exclusive'),
      );
    }).toList();

    return FinanceMetaConfig(
      frameworkName: (map['framework_name'] as String? ?? '').trim(),
      version: (map['version'] as String? ?? '').trim(),
      initialScore: InitialScoreConfig(
        incomeWeight: _asDouble(initial['income_weight'], 'income_weight'),
        balanceWeight: _asDouble(initial['balance_weight'], 'balance_weight'),
        bands: bands,
      ),
    );
  }

  static List<FinanceLevelConfig> _parseLevels(Object? raw) {
    final map = _asMap(raw, 'finance_levels.json');
    final levelsRaw = _asList(map['levels'], 'levels');
    return levelsRaw.map((item) {
      final e = _asMap(item, 'level entry');
      final credit = _asMap(e['credit_control'], 'credit_control');
      final debit = _asMap(e['debit_control'], 'debit_control');
      final inrTargets = _asMap(e['inr_targets'], 'inr_targets');
      final unlock = _asMap(e['unlock_categories'], 'unlock_categories');
      final capsRaw = _asMap(e['expense_caps'] ?? {}, 'expense_caps');
      final caps = <String, double>{};
      for (final entry in capsRaw.entries) {
        final value = entry.value;
        if (value is! num) continue;
        caps[entry.key] = value.toDouble();
      }
      return FinanceLevelConfig(
        level: _asInt(e['level'], 'level'),
        title: _asString(e['title'] ?? e['stage'], 'title'),
        stage: _asString(e['stage'], 'stage'),
        focus: _asString(e['focus'], 'focus'),
        objective: _asString(e['objective'], 'objective'),
        levelUpRule: _asString(e['level_up_rule'], 'level_up_rule'),
        tips: _asList(
          e['tips'],
          'tips',
        ).map((v) => _asString(v, 'tip')).toList(),
        creditStatus: _asString(credit['status'], 'credit.status'),
        creditActions: _asList(
          credit['actions'],
          'credit.actions',
        ).map((v) => _asString(v, 'credit action')).toList(),
        debitStatus: _asString(debit['status'], 'debit.status'),
        debitActions: _asList(
          debit['actions'],
          'debit.actions',
        ).map((v) => _asString(v, 'debit action')).toList(),
        inrTargets: FinanceLevelInrTargets(
          monthlyIncome: _asDouble(
            inrTargets['monthly_income'],
            'inr_targets.monthly_income',
          ),
          monthlySavingsTarget: _asDouble(
            inrTargets['monthly_savings_target'],
            'inr_targets.monthly_savings_target',
          ),
        ),
        unlockIncomeCategories: _asList(
          unlock['income'],
          'unlock_categories.income',
        ).map((v) => _asString(v, 'unlock income category')).toList(),
        unlockExpenseCategories: _asList(
          unlock['expense'],
          'unlock_categories.expense',
        ).map((v) => _asString(v, 'unlock expense category')).toList(),
        expenseCaps: caps,
      );
    }).toList();
  }

  static List<FinanceCategoryConfig> _parseCategories(Object? raw) {
    final map = _asMap(raw, 'finance_categories.json');
    final entries = _asList(map['categories'], 'categories');
    return entries.map((item) {
      final e = _asMap(item, 'category');
      return FinanceCategoryConfig(
        key: _asString(e['key'], 'category.key'),
        type: _asString(e['type'], 'category.type'),
        subcategories: _asList(
          e['subcategories'],
          'subcategories',
        ).map((v) => _asString(v, 'subcategory')).toList(),
      );
    }).toList();
  }

  static List<FinanceTagConfig> _parseTags(Object? raw) {
    final map = _asMap(raw, 'finance_tags.json');
    final entries = _asList(map['tags'], 'tags');
    return entries.map((item) {
      final e = _asMap(item, 'tag');
      return FinanceTagConfig(
        tag: _asString(e['tag'], 'tag.tag'),
        type: _asString(e['type'], 'tag.type'),
        category: _asString(e['category'], 'tag.category'),
      );
    }).toList();
  }

  static Map<String, dynamic> _asMap(Object? value, String name) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    throw FormatException('Expected object for $name');
  }

  static List<dynamic> _asList(Object? value, String name) {
    if (value is List) return value;
    throw FormatException('Expected list for $name');
  }

  static String _asString(Object? value, String name) {
    if (value is String && value.trim().isNotEmpty) return value;
    throw FormatException('Expected non-empty string for $name');
  }

  static int _asInt(Object? value, String name) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw FormatException('Expected int for $name');
  }

  static double _asDouble(Object? value, String name) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    throw FormatException('Expected number for $name');
  }
}
