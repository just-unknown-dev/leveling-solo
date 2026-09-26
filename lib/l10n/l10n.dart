import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Access to the app's translated strings.
///
/// Widgets use `context.l10n`. Code without a [BuildContext] (domain labels,
/// controllers, notification text) uses [L10n.current], which the app keeps
/// in step with the active locale. Before the app builds, and in tests, it is
/// English.
abstract final class L10n {
  static AppLocalizations _current = lookupAppLocalizations(const Locale('en'));

  static AppLocalizations get current => _current;

  static const List<Locale> supportedLocales =
      AppLocalizations.supportedLocales;

  static const List<LocalizationsDelegate<dynamic>> delegates =
      AppLocalizations.localizationsDelegates;

  /// Language code of the active locale; listeners reload translated data
  /// that is not in the ARB files (the finance copy).
  static final ValueNotifier<String> language = ValueNotifier<String>('en');

  /// The supported language that best matches the device settings, for
  /// loading translated data before the app has built.
  static String deviceLanguage() => basicLocaleListResolution(
    WidgetsBinding.instance.platformDispatcher.locales,
    supportedLocales,
  ).languageCode;

  /// Called by the app whenever the resolved locale changes.
  ///
  /// Numbers and dates use the device's regional variant when it has the
  /// same language (en_IN keeps lakh grouping, de_CH its own format).
  static void update(Locale appLocale, AppLocalizations strings) {
    _current = strings;
    language.value = appLocale.languageCode;
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final candidate = device.languageCode == appLocale.languageCode
        ? Intl.canonicalizedLocale(device.toString())
        : Intl.canonicalizedLocale(appLocale.toString());
    Intl.defaultLocale = DateFormat.localeExists(candidate)
        ? candidate
        : Intl.canonicalizedLocale(appLocale.languageCode);
  }
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
