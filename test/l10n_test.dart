import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:leveling_solo/core/data/config/config_registry.dart';
import 'package:leveling_solo/features/finances/data/finance_config_service.dart';
import 'package:leveling_solo/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const launchLanguages = {
    'en',
    'hi',
    'zh',
    'ko',
    'ja',
    'de',
    'pt',
    'sv',
    'fr',
  };

  test('every launch language is supported', () {
    expect(
      L10n.supportedLocales.map((l) => l.languageCode).toSet(),
      launchLanguages,
    );
  });

  for (final locale in L10n.supportedLocales) {
    test('$locale plurals, dates and placeholders format', () async {
      await initializeDateFormatting(locale.toLanguageTag());
      final l10n = lookupAppLocalizations(locale);
      expect(l10n.appTitle, 'Leveling Solo');
      final date = DateTime(2026, 9, 26);
      for (final n in [0, 1, 2, 5, 21]) {
        expect(l10n.commonDays(n), isNotEmpty);
        expect(l10n.commonWeeks(n), isNotEmpty);
        expect(l10n.dashboardTasksComplete(n, n + 1), contains('${n + 1}'));
        expect(l10n.habitsDueTodayProgress(n, n + 1), contains('$n'));
        expect(l10n.questsCardStatusProgress(2, 5, n, n + 1), isNotEmpty);
        expect(l10n.financeQualifyingMonths(n, 3, 'X'), contains('X'));
        expect(l10n.healthActivityProgress(n, 5, 'R'), contains('R'));
      }
      expect(l10n.questsCompletedOn(date), contains('2026'));
      expect(l10n.healthActivitySessionSummary(30, 'I', date), contains('30'));
    });
  }

  group('finance copy', () {
    test('loads the translated files for a supported language', () async {
      final english = FinanceConfigService(ConfigRegistry());
      await english.load();
      final hindi = FinanceConfigService(ConfigRegistry());
      await hindi.load(languageCode: 'hi');

      expect(hindi.config.levels, hasLength(english.config.levels.length));
      expect(
        hindi.config.levels.first.title,
        isNot(english.config.levels.first.title),
      );
      expect(
        hindi.config.categories.map((c) => c.key),
        english.config.categories.map((c) => c.key),
        reason: 'category keys are identifiers, not copy',
      );
    });

    test('falls back to English for other languages', () async {
      final english = FinanceConfigService(ConfigRegistry());
      await english.load();
      final other = FinanceConfigService(ConfigRegistry());
      await other.load(languageCode: 'xx');
      expect(other.config.frameworkName, english.config.frameworkName);
    });
  });
}
