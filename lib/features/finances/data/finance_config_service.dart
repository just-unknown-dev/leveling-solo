import '../../../core/data/config/config_parser.dart';
import '../../../core/data/config/config_registry.dart';
import '../domain/finance_framework.dart';
import 'finance_config.dart';

/// Loads the finance copy (level descriptions, subcategories, tags) in the
/// app language.
///
/// English lives in `assets/data/finances/`; translations mirror the same
/// files under `assets/data/finances/l10n/<language>/`. A missing translated
/// file falls back to English.
class FinanceConfigService {
  FinanceConfigService(this._registry);

  final ConfigRegistry _registry;

  static const String _dir = 'assets/data/finances';
  static const String levelsFile = 'finance_levels.json';
  static const String categoriesFile = 'finance_categories.json';
  static const String tagsFile = 'finance_tags.json';
  static const String metaFile = 'finances.json';

  late FinanceConfigData _config;
  String _language = 'en';

  /// Language of the loaded copy.
  String get language => _language;

  Future<void> load({String languageCode = 'en'}) async {
    _language = languageCode;
    final frameworkName = await _preload(
      metaFile,
      const FunctionConfigParser(_parseFrameworkName),
    );
    final levels = await _preload(
      levelsFile,
      const FunctionConfigParser(_parseLevels),
    );
    final categories = await _preload(
      categoriesFile,
      const FunctionConfigParser(_parseCategories),
    );
    final tags = await _preload(
      tagsFile,
      const FunctionConfigParser(_parseTags),
    );
    _config = FinanceConfigData(
      frameworkName: frameworkName,
      levels: [...levels]..sort((a, b) => a.level.compareTo(b.level)),
      categories: categories,
      tags: tags,
    );
  }

  Future<T> _preload<T>(String file, ConfigParser<T> parser) async {
    if (_language != 'en') {
      try {
        return await _registry.preload('$_dir/l10n/$_language/$file', parser);
      } catch (_) {
        // Not translated (yet): use English.
      }
    }
    return _registry.preload('$_dir/$file', parser);
  }

  FinanceConfigData get config => _config;

  static String _parseFrameworkName(Object? raw) =>
      (_asMap(raw, 'finances.json')['framework_name'] as String? ?? '').trim();

  static List<FinanceLevelInfo> _parseLevels(Object? raw) {
    final map = _asMap(raw, 'finance_levels.json');
    return _asList(map['levels'], 'levels').map((item) {
      final e = _asMap(item, 'level entry');
      final credit = _asMap(e['credit_control'], 'credit_control');
      final debit = _asMap(e['debit_control'], 'debit_control');
      return FinanceLevelInfo(
        level: _asInt(e['level'], 'level'),
        title: _asString(e['title'] ?? e['stage'], 'title'),
        stage: _asString(e['stage'], 'stage'),
        focus: _asString(e['focus'], 'focus'),
        objective: _asString(e['objective'], 'objective'),
        tips: _strings(e['tips'], 'tips'),
        creditStatus: _asString(credit['status'], 'credit.status'),
        creditActions: _strings(credit['actions'], 'credit.actions'),
        debitStatus: _asString(debit['status'], 'debit.status'),
        debitActions: _strings(debit['actions'], 'debit.actions'),
      );
    }).toList();
  }

  static List<FinanceCategoryConfig> _parseCategories(Object? raw) {
    final map = _asMap(raw, 'finance_categories.json');
    return _asList(map['categories'], 'categories').map((item) {
      final e = _asMap(item, 'category');
      return FinanceCategoryConfig(
        key: _asString(e['key'], 'category.key'),
        type: _asString(e['type'], 'category.type'),
        subcategories: _strings(e['subcategories'], 'subcategories'),
      );
    }).toList();
  }

  static List<FinanceTagConfig> _parseTags(Object? raw) {
    final map = _asMap(raw, 'finance_tags.json');
    return _asList(map['tags'], 'tags').map((item) {
      final e = _asMap(item, 'tag');
      return FinanceTagConfig(
        tag: _asString(e['tag'], 'tag.tag'),
        type: _asString(e['type'], 'tag.type'),
        category: _asString(e['category'], 'tag.category'),
      );
    }).toList();
  }

  static List<String> _strings(Object? value, String name) =>
      _asList(value, name).map((v) => _asString(v, name)).toList();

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
    if (value is num) return value.toInt();
    throw FormatException('Expected int for $name');
  }
}
