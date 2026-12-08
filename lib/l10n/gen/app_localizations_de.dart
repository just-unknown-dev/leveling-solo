// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonNotNow => 'Nicht jetzt';

  @override
  String get commonAllow => 'Erlauben';

  @override
  String get commonToday => 'Heute';

  @override
  String get commonYesterday => 'Gestern';

  @override
  String commonLevel(int level) {
    return 'Level $level';
  }

  @override
  String commonXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP';
  }

  @override
  String commonKcal(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal';
  }

  @override
  String commonGrams(int value) {
    return '$value g';
  }

  @override
  String commonMinutes(int count) {
    return '$count Min.';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen',
      one: '$count Woche',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong =>
      'Etwas ist schiefgelaufen. Bitte versuch es noch einmal.';

  @override
  String get financeKindIncome => 'Einnahme';

  @override
  String get financeKindExpense => 'Ausgabe';

  @override
  String get financeKindTransfer => 'Sparen';

  @override
  String get financeCategorySalary => 'Gehalt';

  @override
  String get financeCategoryBusiness => 'Geschäft';

  @override
  String get financeCategoryInvestment => 'Kapitalerträge';

  @override
  String get financeCategoryGift => 'Geschenk';

  @override
  String get financeCategoryFood => 'Essen';

  @override
  String get financeCategoryHousing => 'Wohnen';

  @override
  String get financeCategoryTransport => 'Mobilität';

  @override
  String get financeCategoryBills => 'Rechnungen';

  @override
  String get financeCategoryShopping => 'Einkäufe';

  @override
  String get financeCategoryHealth => 'Gesundheit';

  @override
  String get financeCategoryFun => 'Freizeit';

  @override
  String get financeCategoryEducation => 'Bildung';

  @override
  String get financeCategoryOther => 'Sonstiges';

  @override
  String get financeCategorySavings => 'Sparen & Anlegen';

  @override
  String get financeSettingsTitle => 'Budget & Währung';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category liegt über dem Limit ($spent / $cap).';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category ist nah am Limit ($spent / $cap).';
  }

  @override
  String get financeAlertSpendingAboveIncome =>
      'Du hast diesen Monat mehr ausgegeben als eingenommen.';

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'An $days+ Tagen im Monat Geld erfassen',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return 'Mindestens $percent % des Einkommens nicht ausgeben';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return 'Mindestens $amount im Monat sparen';
  }

  @override
  String get financeCriteriaCaps => 'Jedes Kategorielimit einhalten';

  @override
  String get financeCriteriaTransfer => 'Geld sparen oder anlegen';

  @override
  String get financeCriteriaPassiveIncome =>
      'Kapitalerträge decken einen Monat Grundbedarf';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Für Level $level: $months Monate am Stück mit',
      one: 'Für Level $level: $months Monat am Stück mit',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return 'Dein erster voller Monat zählt — er wird geprüft, sobald $month beginnt.';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count/$total erfüllte Monate am Stück (zuletzt geprüft: $date).',
      one: '$count/$total erfüllter Monat am Stück (zuletzt geprüft: $date).',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'Finanz-Level-up! Jetzt Level $level.';
  }

  @override
  String financeClaimLevel(int level) {
    return 'Level $level freischalten';
  }

  @override
  String get financeBreakdownTitle => 'Wohin das Geld fließt';

  @override
  String get financeAllTags => 'Alle Tags';

  @override
  String get financeNoSpendingThisMonth =>
      'Diesen Monat noch keine Ausgaben erfasst.';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent %)';
  }

  @override
  String get financeTopSpendingTags => 'Top-Tags nach Ausgaben';

  @override
  String get financeIncomeVsSpending => 'Einnahmen vs. Ausgaben';

  @override
  String get financePreviousMonth => 'Vorheriger Monat';

  @override
  String get financeNextMonth => 'Nächster Monat';

  @override
  String get financeStatIncome => 'Einnahmen';

  @override
  String get financeStatSpent => 'Ausgegeben';

  @override
  String get financeStatSaved => 'Gespart / angelegt';

  @override
  String get financeSpendingBudget => 'Ausgabenbudget';

  @override
  String get financeSavingsGoal => 'Sparziel';

  @override
  String get financeBackToThisMonth => 'Zum aktuellen Monat';

  @override
  String get financeNoTransactions => 'Noch keine Buchungen erfasst.';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'Keine Buchungen mit dem Tag „$tag“ gefunden.';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'Für die Region deines Geräts wurde keine Währung erkannt. Wähle unten eine aus.';

  @override
  String financeCurrencySetFromRegion(String code) {
    return 'Währung anhand deiner Geräteregion auf $code gesetzt.';
  }

  @override
  String get financeMonthlySpendingBudget => 'Monatliches Ausgabenbudget';

  @override
  String get financeMonthlySavingsGoal => 'Monatliches Sparziel';

  @override
  String get financeSavingsAboveBudgetWarning =>
      'Dein Sparziel ist höher als dein Ausgabenbudget — prüf lieber beides noch einmal.';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return 'Währung · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      'Eine Änderung benennt nur die Ziele um — frühere Buchungen behalten die Währung, in der sie erfasst wurden.';

  @override
  String get financeUseDeviceRegion => 'Geräteregion verwenden';

  @override
  String get financeAddTransactionTitle => 'Buchung hinzufügen';

  @override
  String get financeTransferExplainer =>
      'Geld, das auf Sparkonten, ins Festgeld oder in Anlagen fließt. Das ist keine Ausgabe — es zählt zu dem, was du behältst.';

  @override
  String get financeAmountLabel => 'Betrag';

  @override
  String get financeAmountWholeError => 'Gib einen ganzen Betrag ein';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Gib einen Betrag mit höchstens $digits Nachkommastellen ein',
      one: 'Gib einen Betrag mit höchstens $digits Nachkommastelle ein',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => 'Gib einen Betrag über null ein';

  @override
  String get financeCategoryLabel => 'Kategorie';

  @override
  String get financeSubcategoryLabel => 'Unterkategorie';

  @override
  String get financePopularTags => 'Beliebte Tags';

  @override
  String get financeCustomTagLabel => 'Eigener Tag';

  @override
  String get financeCustomTagHint => 'z. B. Teamessen';

  @override
  String get financeNoteLabel => 'Notiz (optional)';

  @override
  String get financeNoteHint => 'z. B. Mittagessen mit dem Team';

  @override
  String get financeAddIncome => 'Einnahme hinzufügen';

  @override
  String get financeAddExpense => 'Ausgabe hinzufügen';

  @override
  String get financeAddSavings => 'Sparbetrag hinzufügen';

  @override
  String get financeCapReachedTitle => 'Monatslimit erreicht';

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '$category hat auf Level $level ein Monatslimit von $cap, und dieser Eintrag überschreitet es. Innerhalb der Limits zu bleiben gehört dazu, das nächste Level zu verdienen.';
  }

  @override
  String get financeCapReview => 'Prüfen';

  @override
  String get financeCapLogAnyway => 'Trotzdem erfassen';

  @override
  String get financeEnterValidAmount => 'Gib einen gültigen Betrag ein';

  @override
  String get financeOnboardingHeadline => 'Leg deine Basis in 60 Sekunden fest';

  @override
  String get financeOnboardingIntro =>
      'Dein Startlevel gewichtet dein monatliches Einkommen (60 %) und deinen Kontostand (40 %), angepasst an die Kaufkraft an deinem Wohnort. Es bestimmt nur, wo du startest — jedes weitere Level verdienst du dir mit deinen erfassten Monaten.';

  @override
  String get financeOnboardingCurrencyChanged =>
      'Währung geändert. Gib Einkommen und Kontostand erneut ein, um dein empfohlenes Startlevel zu aktualisieren.';

  @override
  String get financeChooseCurrency => 'Wähle deine Währung';

  @override
  String get financeMonthlyIncome => 'Monatliches Einkommen';

  @override
  String get financeMonthlyIncomeHint => 'z. B. 50.000';

  @override
  String get financeBankBalance => 'Aktueller Kontostand';

  @override
  String get financeBankBalanceHint => 'z. B. 120.000';

  @override
  String get financeOnboardingStart => 'Meine Finanzreise starten';

  @override
  String get financeOnboardingSkip =>
      'Vorerst überspringen (Start auf Level 1)';

  @override
  String get financeOnboardingNextLevelsNote =>
      'Weitere Levels verdienst du dir mit deinen erfassten Monaten: Erfassen, Sparquote und Einhalten der Limits.';

  @override
  String get habitsScreenTitle => 'Gewohnheiten';

  @override
  String get habitsNewHabitButton => 'Neue Gewohnheit';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done von $total heute fälligen Gewohnheiten erledigt',
      one: '$done von $total heute fälligen Gewohnheit erledigt',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle =>
      'Starte mit einer Gewohnheit, die zu leicht zum Scheitern ist';

  @override
  String get habitsEmptyBody =>
      'Mach sie so klein, dass sie unter 2 Minuten dauert. Beständigkeit schlägt Intensität.';

  @override
  String get habitsDetailTitle => 'Gewohnheit';

  @override
  String get habitsNotFound => 'Gewohnheit nicht gefunden';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'Level $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Aktuelle Serie (Wochen)',
      'other': 'Aktuelle Serie (Tage)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Längste Serie (Wochen)',
      'other': 'Längste Serie (Tage)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'Level-Fortschritt';

  @override
  String get habitsMaxLevelNote => 'Höchstes Level — schütze deine Serie.';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen',
      one: '$count Woche',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack =>
      'Level-up! Neue Herausforderung freigeschaltet.';

  @override
  String habitsLevelUpButton(int level) {
    return 'Auf Lv$level aufsteigen';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'Zweimal verpasst — auf Lv$level zurückstufen';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Auf Lv$level zurückstufen';
  }

  @override
  String get habitsIfThenTitle => 'Wenn-dann-Plan';

  @override
  String get habitsCompleteForToday => 'Heute abhaken';

  @override
  String get habitsCompletedToday => 'Heute erledigt';

  @override
  String get habitsArchiveHabit => 'Gewohnheit archivieren';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'Auf Level $level zurückstufen?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      'Eine kleinere Gewohnheit, die du durchziehst, schlägt eine große, die du auslässt. Der Level-Fortschritt startet neu; deine verdienten XP bleiben.';

  @override
  String get habitsDropLevelConfirm => 'Zurückstufen';

  @override
  String get habitsLevelPathTitle => 'Der Level-Pfad';

  @override
  String get habitsEditorTitleNew => 'Neue Gewohnheit';

  @override
  String get habitsEditorTitleEdit => 'Gewohnheit bearbeiten';

  @override
  String get habitsNameLabel => 'Name der Gewohnheit';

  @override
  String get habitsNameHint => 'z. B. 1 Liegestütz nach dem Aufstehen';

  @override
  String get habitsNameRequired => 'Gib ihr einen Namen';

  @override
  String get habitsCategoryLabel => 'Kategorie';

  @override
  String get habitsScheduleLabel => 'Zeitplan';

  @override
  String get habitsScheduleDaily => 'Täglich';

  @override
  String get habitsSchedulePerWeek => 'Pro Woche';

  @override
  String get habitsScheduleWeekdays => 'Wochentage';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times× pro Woche',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne =>
      'Jede Gewohnheit startet auf Level 1 — du steigst auf, indem du dranbleibst.';

  @override
  String get habitsTargetMinutesLabel => 'Ziel in Minuten';

  @override
  String get habitsAnchorLabel => 'Anker (Gewohnheitskette)';

  @override
  String get habitsAnchorHint =>
      'Nachdem ich mir meinen Morgenkaffee eingeschenkt habe…';

  @override
  String get habitsIfThenLabel => 'Wenn-dann-Ausweichplan';

  @override
  String get habitsIfThenHint =>
      'Wenn ich unterwegs bin, dann mache ich 10 Kniebeugen.';

  @override
  String get habitsAddReminder => 'Erinnerung hinzufügen';

  @override
  String habitsReminderAt(String time) {
    return 'Erinnerung um $time';
  }

  @override
  String get habitsSaveChanges => 'Änderungen speichern';

  @override
  String get habitsCreateHabit => 'Gewohnheit erstellen';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Lv $level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '$count Tag in Folge',
      zero: 'Noch keine Serie',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wochen in Folge',
      one: '$count Woche in Folge',
      zero: 'Noch keine Serie',
    );
    return '$_temp0';
  }

  @override
  String get habitsReadyToLevelUp => 'Bereit zum Aufstieg';

  @override
  String get habitsNudgeMissedTwice =>
      'Zweimal verpasst — geh ein Level runter, statt aufzugeben.';

  @override
  String get habitsNudgeMissedOnce =>
      'Einmal verpasst — verpass es nie zweimal.';

  @override
  String get habitsHistoryTitle => 'Verlauf';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done-mal erledigt in den letzten $weeks Wochen',
      one: '$done-mal erledigt in den letzten $weeks Wochen',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => 'Erledigt';

  @override
  String get habitsLegendNotDone => 'Nicht erledigt';

  @override
  String get habitsLegendRestDay => 'Ruhetag';

  @override
  String get habitsScheduleEveryDay => 'Jeden Tag';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Schaff $times× pro Woche, $periods Wochen am Stück. Ein Aussetzer wird verziehen; zwei in Folge setzen den Fortschritt zurück.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Erledige $periods geplante Tage am Stück. Ein Aussetzer wird verziehen; zwei in Folge setzen den Fortschritt zurück.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Erledige sie $periods Tage am Stück. Ein Aussetzer wird verziehen; zwei in Folge setzen den Fortschritt zurück.',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'Fitness';

  @override
  String get habitsCategoryLearning => 'Fokus & Lernen';

  @override
  String get habitsCategoryMindfulness => 'Achtsamkeit';

  @override
  String get habitsCategoryOrganization => 'Ordnung';

  @override
  String get habitsLevel1Title => 'Mikro-Gewohnheiten';

  @override
  String get habitsLevel1Goal =>
      'Bau die Identität auf, ohne auf Willenskraft angewiesen zu sein. Unter 2 Minuten.';

  @override
  String get habitsLevel1Activity =>
      'Schrumpf die Gewohnheit auf das absolute Minimum — 1 Liegestütz, 1 Seite, 3 Atemzüge, 1 Gegenstand wegräumen.';

  @override
  String get habitsLevel2Title => 'Anker & Kette';

  @override
  String get habitsLevel2Goal =>
      'Verknüpfe eine 5-10-minütige Gewohnheit mit einer bestehenden, automatischen Routine.';

  @override
  String get habitsLevel2Activity =>
      'Nutze Gewohnheitsketten: „Nachdem ich [Anker], mache ich [neue Gewohnheit].“ 5-10 Minuten.';

  @override
  String get habitsLevel3Title => 'Tiefenfokus-Block';

  @override
  String get habitsLevel3Goal =>
      'Erweitere sie zu einem sinnvollen, ablenkungsfreien Block von 20-30 Minuten.';

  @override
  String get habitsLevel3Activity =>
      'Schütze einen festen Block von 20-30 Minuten und schalte Benachrichtigungen aus, bevor die Uhr läuft.';

  @override
  String get habitsLevel4Title => 'Der Bosskampf';

  @override
  String get habitsLevel4Goal =>
      'Bau sie voll aus — mit Tracking und einem Wenn-dann-Ausweichplan.';

  @override
  String get habitsLevel4Activity =>
      'Zieh eine volle Einheit von 45-60 Minuten durch. Ergänze einen „Wenn-dann“-Plan, damit die Gewohnheit jedes Chaos übersteht.';

  @override
  String get habitsReminderTitle => 'Halte deine Serie am Leben 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'Erinnerung entfernen';

  @override
  String get healthTitle => 'Gesundheit';

  @override
  String get healthTodaysNutrition => 'Deine Ernährung heute';

  @override
  String get healthCalories => 'Kalorien';

  @override
  String get healthProtein => 'Eiweiß';

  @override
  String get healthCarbs => 'Kohlenhydrate';

  @override
  String get healthFat => 'Fett';

  @override
  String get healthAddFood => 'Essen hinzufügen';

  @override
  String get healthNoFoodToday => 'Heute noch kein Essen eingetragen.';

  @override
  String healthActivityCardTitle(int level) {
    return 'Aktivität · Level $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diese Woche',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target gewertete Tage · $rule',
      one: '$progress / $target gewerteter Tag · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return 'Aktivitäts-Level-up! Jetzt Level $level.';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'Auf Level $level aufsteigen';
  }

  @override
  String get healthLogActivity => 'Aktivität erfassen';

  @override
  String get healthNoActivity => 'Noch keine Einheiten erfasst.';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes Min. · $intensity · $dateString';
  }

  @override
  String get healthFoodName => 'Name des Lebensmittels';

  @override
  String get healthFoodNameHint => 'z. B. Bowl mit gegrilltem Hähnchen';

  @override
  String get healthFoodNameRequired => 'Gib ihm einen Namen';

  @override
  String get healthProteinGrams => 'Eiweiß (g)';

  @override
  String get healthCarbsGrams => 'Kohlenhydrate (g)';

  @override
  String get healthFatGrams => 'Fett (g)';

  @override
  String get healthActivity => 'Aktivität';

  @override
  String get healthActivityLabelOptional => 'Bezeichnung (optional)';

  @override
  String get healthActivityLabelHint => 'z. B. Morgenrunde im Park';

  @override
  String get healthDuration => 'Dauer';

  @override
  String get healthSessionQualifies =>
      'Zählt für deinen Aktivitäts-Level-Fortschritt.';

  @override
  String healthSessionTip(int minutes) {
    return 'Tipp: Ab $minutes Minuten zählt es für den Level-Fortschritt.';
  }

  @override
  String get healthIntensity => 'Intensität';

  @override
  String get healthNotesOptional => 'Notizen (optional)';

  @override
  String get healthLogSession => 'Einheit erfassen';

  @override
  String get healthDailyCalories => 'Kalorien pro Tag';

  @override
  String get healthDailyProtein => 'Eiweiß pro Tag';

  @override
  String get healthSaveTargets => 'Ziele speichern';

  @override
  String get healthMealBreakfast => 'Frühstück';

  @override
  String get healthMealLunch => 'Mittagessen';

  @override
  String get healthMealDinner => 'Abendessen';

  @override
  String get healthMealSnack => 'Snack';

  @override
  String get healthActivityTypeWalking => 'Gehen';

  @override
  String get healthActivityTypeRunning => 'Laufen';

  @override
  String get healthActivityTypeCycling => 'Radfahren';

  @override
  String get healthActivityTypeSwimming => 'Schwimmen';

  @override
  String get healthActivityTypeStrength => 'Kraft';

  @override
  String get healthActivityTypeMobility => 'Beweglichkeit';

  @override
  String get healthActivityTypeSports => 'Sport';

  @override
  String get healthActivityTypeOther => 'Sonstiges';

  @override
  String get healthIntensityLight => 'Leicht';

  @override
  String get healthIntensityModerate => 'Moderat';

  @override
  String get healthIntensityVigorous => 'Intensiv';

  @override
  String get healthActivityLevel1Title => 'Fundament & Gewohnheit';

  @override
  String get healthActivityLevel1Focus =>
      'Raus aus dem Sitzalltag: täglich 10-15 Min. spazieren, Bewegungssnacks, Bewegung mit System.';

  @override
  String get healthActivityLevel1Rule =>
      'Beweg dich an 7 gewerteten Tagen, dann steigst du auf.';

  @override
  String get healthActivityLevel2Title => 'Ausdauerbasis aufbauen';

  @override
  String get healthActivityLevel2Focus =>
      'Zügiges Gehen 20-30 Min., 4-5 Tage/Woche; ergänze gelenkschonendes Schwimmen oder Radfahren.';

  @override
  String get healthActivityLevel2Rule =>
      'Halte die Ausdauerbasis 14 gewertete Tage lang.';

  @override
  String get healthActivityLevel3Title => 'Funktionelle Kraft';

  @override
  String get healthActivityLevel3Focus =>
      'Zirkeltraining mit Körpergewicht 2-3 Tage/Woche: Kniebeugen, erhöhte Liegestütze, Beckenheben, Unterarmstütz.';

  @override
  String get healthActivityLevel3Rule =>
      'Halte den Mix aus Cardio + Kraft 20 gewertete Tage lang.';

  @override
  String get healthActivityLevel4Title => 'Gesundheitsoptimierung';

  @override
  String get healthActivityLevel4Focus =>
      '150 Min. moderates Cardio/Woche + 2 Ganzkörper-Krafteinheiten.';

  @override
  String get healthActivityLevel4Rule =>
      'Optimierung hört nie auf — schütze deine Routine.';

  @override
  String get appDataResetNotice =>
      'Die Daten auf diesem Gerät konnten nicht gelesen werden und wurden daher zurückgesetzt. Wenn du ein Konto nutzt, wird dein Fortschritt aus deinem Backup wiederhergestellt.';

  @override
  String get appSaveFailedNotice =>
      'Deine letzten Änderungen konnten auf diesem Gerät nicht gespeichert werden. Prüf den freien Speicherplatz.';

  @override
  String get appStartingUp => 'Wird gestartet…';

  @override
  String get appStartupFailed => 'Start fehlgeschlagen';

  @override
  String get appUnknownError => 'Unbekannter Fehler';

  @override
  String get appHabitNotFound => 'Gewohnheit nicht gefunden.';

  @override
  String get appQuestNotFound => 'Quest nicht gefunden.';

  @override
  String get categoryFinances => 'Geld';

  @override
  String get categoryHealth => 'Gesundheit';

  @override
  String get categoryHabits => 'Gewohnheiten';

  @override
  String get categoryCustom => 'Quests';

  @override
  String get categoryFinancesTagline => 'Von Stabilität zu Wohlstand';

  @override
  String get categoryHealthTagline => 'Ernährung & Bewegung';

  @override
  String get categoryHabitsTagline => 'Identität aufbauen, Widerstand besiegen';

  @override
  String get categoryCustomTagline => 'Deine eigenen Quests';

  @override
  String get rankAwakened => 'Erwacht';

  @override
  String get rankSeeker => 'Sucher';

  @override
  String get rankAdept => 'Könner';

  @override
  String get rankVeteran => 'Veteran';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankSovereign => 'Souverän';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letter-Rang · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return '$letter-Rang ab Level $level';
  }

  @override
  String get sharedNotFoundTitle => 'Nicht gefunden';

  @override
  String get sharedPageNotFound => 'Diese Seite existiert nicht.';

  @override
  String get sharedLevelRingLabel => 'LVL';

  @override
  String sharedXpProgress(int current, int total) {
    return '$current/$total XP';
  }

  @override
  String sharedValueOfTarget(String value, String target) {
    return '$value / $target';
  }

  @override
  String get notifyAllowRemindersTitle => 'Erinnerungen erlauben?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName sendet nur die Erinnerungen, die du einstellst, zu der Zeit, die du wählst. Sonst nichts.';
  }

  @override
  String get notifyPermissionDenied =>
      'Benachrichtigungen sind aus. Du kannst sie in den Systemeinstellungen aktivieren.';

  @override
  String get notifyChannelHabitsName => 'Gewohnheits-Erinnerungen';

  @override
  String get notifyChannelHabitsDescription =>
      'Kleine Stupser, damit deine Serie weiterläuft';

  @override
  String get authNeedsConnection =>
      'Für Konten brauchst du eine Internetverbindung. Versuch es später noch einmal.';

  @override
  String get authGoogleFailed =>
      'Anmeldung mit Google fehlgeschlagen. Bitte versuch es noch einmal.';

  @override
  String get authInvalidEmail =>
      'Diese E-Mail-Adresse scheint ungültig zu sein.';

  @override
  String get authWrongCredentials => 'E-Mail oder Passwort ist falsch.';

  @override
  String get authEmailInUse =>
      'Diese E-Mail wird bereits von einem Konto verwendet.';

  @override
  String get authWeakPassword =>
      'Verwende ein Passwort mit mindestens 6 Zeichen.';

  @override
  String get authRecentLogin => 'Bitte melde dich erneut an, um fortzufahren.';

  @override
  String get authNetworkFailed =>
      'Keine Verbindung. Versuch es erneut, sobald du online bist.';

  @override
  String get authTooManyRequests =>
      'Zu viele Versuche. Warte kurz und versuch es dann erneut.';

  @override
  String get authFailed => 'Authentifizierung fehlgeschlagen.';

  @override
  String get authLocalHero => 'Lokaler Held';

  @override
  String get authGuestHero => 'Gastheld';

  @override
  String get authIntro =>
      'Melde dich an, um deinen Fortschritt zu sichern und auf all deinen Geräten zu nutzen. Alles, was du als Gast erfasst hast, bleibt erhalten.';

  @override
  String get authContinueWithGoogle => 'Weiter mit Google';

  @override
  String get authEmailLabel => 'E-Mail';

  @override
  String get authPasswordLabel => 'Passwort';

  @override
  String get authPleaseWait => 'Bitte warten…';

  @override
  String get authCreateAccount => 'Konto erstellen';

  @override
  String get authSignIn => 'Anmelden';

  @override
  String get authHaveAccount => 'Ich habe schon ein Konto';

  @override
  String get authCreateNewAccount => 'Neues Konto erstellen';

  @override
  String get authAccountsUnavailable =>
      'Konten sind gerade nicht verfügbar. Du kannst die App weiter nutzen — dein Fortschritt wird auf diesem Gerät gespeichert.';

  @override
  String get authContinueAsGuest => 'Als Gast fortfahren';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileDefaultName => 'Held';

  @override
  String get profileAccountSubtitleSignedIn =>
      'Backup, Abmelden, Konto löschen';

  @override
  String get profileAccountSubtitleGuest =>
      'Melde dich an, um deinen Fortschritt zu sichern';

  @override
  String get accountTitle => 'Konto & Sync';

  @override
  String get accountDeleteTitle => 'Konto löschen';

  @override
  String get accountSignInOrCreate => 'Anmelden oder Konto erstellen';

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountSignOutConfirmTitle => 'Abmelden?';

  @override
  String get accountSignOutConfirmBody =>
      'Dein Fortschritt bleibt in deinem Konto. Dieses Gerät wird geleert und startet eine neue Gastsitzung.';

  @override
  String get accountSignedOut => 'Abgemeldet.';

  @override
  String get accountSignedIn => 'Angemeldet';

  @override
  String get accountBackedUpToAccount =>
      'Dein Fortschritt ist in deinem Konto gesichert.';

  @override
  String get accountGuest => 'Gast';

  @override
  String get accountGuestCloudBody =>
      'Dein Fortschritt ist in dieser Gastsitzung gesichert. Melde dich an, um ihn zu behalten, wenn du die App neu installierst oder das Gerät wechselst.';

  @override
  String get accountGuestLocalTitle => 'Gast (nur dieses Gerät)';

  @override
  String get accountGuestLocalBody =>
      'Dein Fortschritt wird auf diesem Gerät gespeichert.';

  @override
  String get accountSyncOff =>
      'Sync ist aus — dein Fortschritt wird auf diesem Gerät gespeichert.';

  @override
  String get accountSyncOffline =>
      'Offline — Änderungen werden hochgeladen, sobald du wieder verbunden bist.';

  @override
  String get accountSyncing => 'Synchronisiere…';

  @override
  String get accountUpToDate => 'Auf dem neuesten Stand.';

  @override
  String accountUpToDateAt(String time) {
    return 'Aktuell · $time';
  }

  @override
  String get accountSyncError =>
      'Einige Änderungen wurden noch nicht hochgeladen — es wird automatisch erneut versucht.';

  @override
  String get accountSyncNow => 'Jetzt synchronisieren';

  @override
  String get accountDeleteConfirmTitle => 'Konto und Daten löschen?';

  @override
  String get accountDeleteConfirmBody =>
      'Damit werden dein Konto und alles, was du erfasst hast — Gewohnheiten, Gesundheit, Finanzen, Quests und XP — dauerhaft aus der Cloud und von diesem Gerät gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get accountDeleteGoogleReauth =>
      'Zur Bestätigung wirst du gebeten, dich erneut mit Google anzumelden.';

  @override
  String get accountConfirmPassword => 'Bestätige dein Passwort';

  @override
  String get accountDeleteForever => 'Endgültig löschen';

  @override
  String get accountDeleted => 'Dein Konto und deine Daten wurden gelöscht.';

  @override
  String get accountDeleteFailed =>
      'Löschen fehlgeschlagen. Bitte versuch es noch einmal.';

  @override
  String get accountDeleteDescription =>
      'Entfernt dein Konto und alle erfassten Daten aus der Cloud und von diesem Gerät.';

  @override
  String get accountDeleteButton => 'Konto und Daten löschen';

  @override
  String get privacyTitle => 'Datenschutzerklärung';

  @override
  String get questsScreenTitle => 'Quests';

  @override
  String get questsArchivedHeader => 'Archiviert';

  @override
  String get questsNewQuestButton => 'Neue Quest';

  @override
  String get questsDetailTitle => 'Quest-Details';

  @override
  String get questsNotFound => 'Quest nicht gefunden';

  @override
  String get questsDeleteDialogTitle => 'Quest löschen?';

  @override
  String questsDeleteDialogBody(String title) {
    return 'Damit werden „$title“, alle Meilensteine und die dafür verdienten XP entfernt.';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'Quest-Level-up! Level $level — füg jetzt seine Meilensteine hinzu.';
  }

  @override
  String get questsCompleteToast => 'Quest abgeschlossen! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'Meilensteine für Level $level';
  }

  @override
  String get questsAddMilestoneLabel => 'Meilenstein hinzufügen';

  @override
  String get questsEarlierLevelsHeader => 'Frühere Levels';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Quest abgeschlossen am $dateString.';
  }

  @override
  String get questsFinalLevelRequirement =>
      'Letztes Level: Schließ jeden Meilenstein ab, um die Quest zu beenden.';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'Schließ jeden Meilenstein von Level $level ab, um Level $nextLevel zu erreichen.';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'Level $level von $maxLevel';
  }

  @override
  String get questsCompletedButton => 'Abgeschlossen';

  @override
  String get questsCompleteQuestButton => 'Quest abschließen';

  @override
  String get questsLevelUpButton => 'Aufsteigen';

  @override
  String get questsArchiveQuestButton => 'Quest archivieren';

  @override
  String get questsDeleteQuestButton => 'Quest löschen';

  @override
  String get questsRenameMilestoneTitle => 'Meilenstein umbenennen';

  @override
  String get questsMilestoneTitleLabel => 'Titel des Meilensteins';

  @override
  String get questsEditorEditTitle => 'Quest bearbeiten';

  @override
  String get questsEditorNewTitle => 'Neue Quest';

  @override
  String get questsTitleLabel => 'Titel der Quest';

  @override
  String get questsTitleHint => 'z. B. Gitarrensoli lernen';

  @override
  String get questsTitleRequired => 'Gib der Quest einen Titel';

  @override
  String get questsDescriptionLabel => 'Beschreibung';

  @override
  String get questsDescriptionHint => 'Woran erkennst du deinen Erfolg?';

  @override
  String get questsEditorMilestonesHelp =>
      'Schließ alle ab, um Level 2 zu erreichen. Die Meilensteine für das nächste Level fügst du hinzu, wenn du dort ankommst.';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'Meilenstein $number';
  }

  @override
  String get questsSaveChangesButton => 'Änderungen speichern';

  @override
  String get questsCreateQuestButton => 'Quest erstellen';

  @override
  String get navToday => 'Heute';

  @override
  String get navHabits => 'Routinen';

  @override
  String get navHealth => 'Körper';

  @override
  String get navMoney => 'Geld';

  @override
  String get navQuests => 'Quests';

  @override
  String get undoAction => 'Rückgängig';

  @override
  String appRankGemLabel(String letter) {
    return '$letter-Rang';
  }

  @override
  String get appBackToToday => 'Zurück zu Heute';

  @override
  String get habitsDisciplineLabel => 'Disziplin';

  @override
  String habitsTodayDone(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return '$name abhaken';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, heute erledigt';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'diese Woche $count-mal erledigt',
      two: 'diese Woche zweimal erledigt',
      one: 'diese Woche einmal erledigt',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '$name für heute erledigt';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '$name archiviert';
  }

  @override
  String get habitsMoreOptions => 'Weitere Optionen';

  @override
  String get habitsFewerTimesPerWeek => 'Seltener pro Woche';

  @override
  String get habitsMoreTimesPerWeek => 'Öfter pro Woche';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSubtitle => 'Design, Ton und Begleiter';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeNight => 'Nacht';

  @override
  String get settingsThemeDay => 'Tag';

  @override
  String get settingsThemeHint =>
      '„System“ folgt der Hell- oder Dunkel-Einstellung deines Geräts.';

  @override
  String get settingsFeedback => 'Ton & Vibration';

  @override
  String get settingsSound => 'Soundeffekte';

  @override
  String get settingsSoundHint => 'Sanfte Töne, wenn du etwas abschließt.';

  @override
  String get settingsSoundWebNote => 'Ton ist im Web noch nicht verfügbar';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsHapticsHint =>
      'Sanfte Vibration beim Antippen und bei Belohnungen.';

  @override
  String get settingsCompanion => 'Begleiter';

  @override
  String settingsCompanionShow(String name) {
    return '$name anzeigen';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$name hinterlässt auf manchen Bildschirmen einen kurzen, freundlichen Satz.';
  }

  @override
  String get settingsPipName => 'Name des Begleiters';

  @override
  String get settingsPipNameHelper =>
      'Wird gespeichert, sobald du fertig getippt hast.';

  @override
  String settingsPipNameSaved(String name) {
    return '$name soll es sein.';
  }

  @override
  String get settingsAccountSection => 'Konto und Datenschutz';

  @override
  String get profileStatus => 'Status';

  @override
  String get profileLevelLabel => 'Level';

  @override
  String profileXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String profileXpToNext(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Noch $xpString XP bis Level $level';
  }

  @override
  String get profileXpByArea => 'XP nach Bereich';

  @override
  String get profileBadges => 'Abzeichen';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned von $total';
  }

  @override
  String get profileBadgesSeeAll => 'Alle ansehen';

  @override
  String get profileBadgesEmpty =>
      'Dein erstes Abzeichen ist nur einen kleinen Schritt entfernt.';

  @override
  String get profileShop => 'Shop';

  @override
  String get profileShopSubtitle =>
      'Gib Lichtlein für Geschenke an deinen Begleiter aus';

  @override
  String get achTitle => 'Erfolge';

  @override
  String achEarnedCount(int earned, int total) {
    return '$earned von $total freigeschaltet';
  }

  @override
  String get achTitleHint =>
      'Manche Abzeichen bringen einen Titel mit. Tippe auf ein verdientes Abzeichen, um seinen Titel zu tragen.';

  @override
  String achCurrentTitle(String title) {
    return 'Dein Titel: $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Erhalten am $dateString';
  }

  @override
  String get achLocked => 'Gesperrt';

  @override
  String achUnlocksTitle(String title) {
    return 'Titel: $title';
  }

  @override
  String get achWearing => 'Dein Titel';

  @override
  String get achUseTitle => 'Als Titel tragen';

  @override
  String get achRemoveTitle => 'Titel ablegen';

  @override
  String achTitleSet(String title) {
    return 'Dein neuer Titel: $title.';
  }

  @override
  String get achTitleCleared => 'Titel entfernt.';

  @override
  String get achTierBronze => 'Bronze';

  @override
  String get achTierSilver => 'Silber';

  @override
  String get achTierGold => 'Gold';

  @override
  String get achTierPlatinum => 'Platin';

  @override
  String get achFirstHabitName => 'Erster Schritt';

  @override
  String get achStreak7Name => 'Beständig';

  @override
  String get achStreak30Name => 'Ungebrochen';

  @override
  String get achMeals50Name => 'Gut genährt';

  @override
  String get achMoves25Name => 'In Bewegung';

  @override
  String get achSpends100Name => 'Buchhalter';

  @override
  String get achMilestones10Name => 'Meilenstein-Macher';

  @override
  String get achQuestCompleteName => 'Quest geschafft';

  @override
  String achRankName(String letter) {
    return '$letter-Rang';
  }

  @override
  String get achFirstBossName => 'Boss besiegt';

  @override
  String get achBossHunterName => 'Bossjäger';

  @override
  String get achFirstPlayName => 'Spielzeit';

  @override
  String get achFirstPurchaseName => 'Erster Schatz';

  @override
  String get achFullyGrownName => 'Ausgewachsen';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erledige $count Gewohnheiten.',
      one: 'Erledige zum ersten Mal eine Gewohnheit.',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'Erreiche bei einer Gewohnheit eine Serie von $count.';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trag $count Mahlzeiten ein.',
      one: 'Trag eine Mahlzeit ein.',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erfasse $count Aktivitäten, die XP bringen.',
      one: 'Erfasse eine Aktivität, die XP bringt.',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erfasse $count Buchungen.',
      one: 'Erfasse eine Buchung.',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erreiche $count Quest-Meilensteine.',
      one: 'Erreiche einen Quest-Meilenstein.',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Schließ $count Quests ab.',
      one: 'Schließ eine Quest ab.',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'Erreiche Level $level.';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Besiege $count Wochenbosse.',
      one: 'Besiege einen Wochenboss.',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Beende $count belohnte Runden im Hain.',
      one: 'Beende eine belohnte Runde im Hain.',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kauf $count Dinge im Shop.',
      one: 'Kauf etwas im Shop.',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return 'Hilf deinem Begleiter, ganz groß zu werden: Erreiche Level $level.';
  }

  @override
  String get achTitleSteady => 'Standhaft';

  @override
  String get achTitleUnbroken => 'Unerschütterlich';

  @override
  String get achTitlePathfinder => 'Wegfinder';

  @override
  String get achTitleBossbreaker => 'Bossbezwinger';

  @override
  String get achTitleBossHunter => 'Bossjäger';

  @override
  String get achTitleGroveKeeper => 'Hüter des Hains';

  @override
  String get authOr => 'oder';

  @override
  String get authShowPassword => 'Passwort anzeigen';

  @override
  String get authHidePassword => 'Passwort verbergen';

  @override
  String get authGuestNote =>
      'Du kannst dich jederzeit über dein Profil anmelden.';

  @override
  String get accountStatus => 'Konto';

  @override
  String get accountSync => 'Sync';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal übrig';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal darüber';
  }

  @override
  String get healthMealsToday => 'Heutige Mahlzeiten';

  @override
  String get healthRecentSessions => 'Letzte Einheiten';

  @override
  String healthDeleteTooltip(String name) {
    return '$name löschen';
  }

  @override
  String healthEntryRemoved(String name) {
    return '$name entfernt';
  }

  @override
  String get healthRecentFoods => 'Zuletzt';

  @override
  String healthStepDown(String amount) {
    return 'Um $amount verringern';
  }

  @override
  String healthStepUp(String amount) {
    return 'Um $amount erhöhen';
  }

  @override
  String get questsHudLabel => 'Questreihe';

  @override
  String get questsPipIntro =>
      'Quests sind große Ziele in kleinen Schritten. Such dir eine aus oder erstelle deine eigene.';

  @override
  String get questsStartWithHeader => 'Zum Einstieg';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps Schritten',
      one: '$steps Schritt',
    );
    return '$levels Levels · startet mit $_temp0';
  }

  @override
  String get questsTemplateRunTitle => '10 km laufen';

  @override
  String get questsTemplateRunStep1 => '2 km am Stück laufen';

  @override
  String get questsTemplateRunStep2 => 'In einer Woche dreimal laufen gehen';

  @override
  String get questsTemplateRunStep3 => 'Einen Termin für deine 10 km festlegen';

  @override
  String get questsTemplateReadTitle => 'Dieses Jahr 12 Bücher lesen';

  @override
  String get questsTemplateReadStep1 => 'Dein erstes Buch aussuchen';

  @override
  String get questsTemplateReadStep2 =>
      'Eine Woche lang täglich 20 Seiten lesen';

  @override
  String get questsTemplateReadStep3 => 'Dein erstes Buch zu Ende lesen';

  @override
  String get questsTemplateFundTitle => 'Notgroschen für 3 Monate aufbauen';

  @override
  String get questsTemplateFundStep1 =>
      'Einen Monat Grundbedarf zusammenrechnen';

  @override
  String get questsTemplateFundStep2 => 'Ein separates Sparkonto eröffnen';

  @override
  String get questsTemplateFundStep3 =>
      'Einen monatlichen Dauerauftrag einrichten';

  @override
  String get questsCreateOwnButton => 'Eigene Quest erstellen';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Lv $level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total Meilensteine',
      one: '$done/$total Meilenstein',
      zero: 'Noch keine Meilensteine',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => 'Abgeschlossen';

  @override
  String get questsCardReadyToLevelUp => 'Bereit zum Aufstieg';

  @override
  String get questsCardReadyToComplete => 'Bereit zum Abschluss';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done von $total Meilensteinen erledigt',
      one: '$done von $total Meilenstein erledigt',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'Level';

  @override
  String get questsQuestMenuTooltip => 'Quest-Optionen';

  @override
  String get questsMilestoneMenuTooltip => 'Meilenstein-Optionen';

  @override
  String get questsUnarchiveQuestButton => 'Quest reaktivieren';

  @override
  String get questsArchivedToast => 'Quest archiviert';

  @override
  String get questsDeletedToast => 'Quest gelöscht';

  @override
  String get questsMilestoneDeletedToast => 'Meilenstein gelöscht';

  @override
  String get questsArchivedNote =>
      'Diese Quest ist archiviert. Reaktiviere sie, um weiterzumachen.';

  @override
  String get questsNoMilestonesYet =>
      'Für dieses Level gibt es noch keine Meilensteine.';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'Bis zu $max Meilensteine pro Level.';
  }

  @override
  String get questsRenameMilestoneAction => 'Umbenennen';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'Meilenstein $number entfernen';
  }

  @override
  String get questsMilestoneRequired =>
      'Füg mindestens einen Meilenstein hinzu';

  @override
  String get financeMoneyPathLabel => 'Geldpfad';

  @override
  String get financeTipsLabel => 'Tipps';

  @override
  String get financeLevelGuideTitle => 'Karten, Kredite und Alltagsausgaben';

  @override
  String financeCardsLoansStatus(String status) {
    return 'Karten & Kredite · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return 'Alltagsausgaben · $status';
  }

  @override
  String get financeNotSpentLabel => 'Nicht ausgegeben';

  @override
  String get financeTransactionsTitle => 'Buchungen';

  @override
  String financeTransactionDeleted(String label) {
    return '$label gelöscht';
  }

  @override
  String get financeDateLabel => 'Datum';

  @override
  String get financeDateEarlier => 'Früher';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Bis zu $days Tage zurück erfassen',
      one: 'Bis zu $days Tag zurück erfassen',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'Tags & Notiz';

  @override
  String get financeBaselineTitle => 'Leg deine Basis fest';

  @override
  String get financeBaselineBody =>
      'Gib dein monatliches Einkommen und deinen Kontostand ein, um dein Startlevel zu finden. Dauert nur eine Minute.';

  @override
  String get financeBaselineAction => 'Basis festlegen';

  @override
  String get financeOnboardingPrivacy =>
      'Deine Zahlen bleiben auf deinem Gerät und in deinem privaten Backup.';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return 'Startziele: bis zu $budget ausgeben und $savings im Monat sparen. Du kannst sie jederzeit ändern.';
  }

  @override
  String get bossNameSnoozeSlime => 'Schlummerschleim';

  @override
  String get bossNameDoomscrollWisp => 'Wischwicht';

  @override
  String get bossNameClutterGolem => 'Gerümpelgolem';

  @override
  String get bossNameImpulseImp => 'Kaufkobold';

  @override
  String get bossFlavourSnoozeSlime =>
      'Er liebt die Schlummertaste ein kleines bisschen zu sehr.';

  @override
  String get bossFlavourDoomscrollWisp =>
      'Mit jedem „nur noch kurz wischen“ leuchtet er heller.';

  @override
  String get bossFlavourClutterGolem =>
      'Ein freundlicher Haufen Dinge, die nie weggeräumt wurden.';

  @override
  String get bossFlavourImpulseImp =>
      'Er schnappt sich Münzen für Dinge, die du nicht gebraucht hast.';

  @override
  String get bossSpriteSnoozeSlime =>
      'Schlummerschleim, ein verschlafener Schleim mit Schlafmütze';

  @override
  String get bossSpriteDoomscrollWisp =>
      'Wischwicht, ein kleines Irrlicht im Schein eines Handys';

  @override
  String get bossSpriteClutterGolem =>
      'Gerümpelgolem, ein freundlicher Stapel aus Kisten und Büchern';

  @override
  String get bossSpriteImpulseImp =>
      'Kaufkobold, ein kleiner Kobold, der eine Münze umarmt';

  @override
  String get bossScreenLabel => 'Wochenboss';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Letzter Tag',
    );
    return '$_temp0';
  }

  @override
  String get bossHpLabel => 'LP';

  @override
  String bossHpValue(int hp, int max) {
    return '$hp / $max';
  }

  @override
  String bossHpSemantics(int hp, int max) {
    return 'Lebenspunkte des Bosses: $hp von $max';
  }

  @override
  String bossRule(int cap) {
    return 'Gewohnheiten, Mahlzeiten, Workouts und Geld, die du diese Woche erfasst, treffen alle den Boss. Abgeschlossene Quests und Level-ups treffen am härtesten. Der Boss nimmt höchstens $cap Schaden pro Tag.';
  }

  @override
  String get bossLastHits => 'Letzte Treffer';

  @override
  String get bossNoHits =>
      'Noch keine Treffer. Erledige eine Gewohnheit oder trag eine Mahlzeit ein, um den ersten zu landen.';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, $damage Schaden';
  }

  @override
  String get bossHitHabit => 'Gewohnheit erledigt';

  @override
  String get bossHitMeal => 'Mahlzeit eingetragen';

  @override
  String get bossHitActivity => 'Aktivität';

  @override
  String get bossHitMoney => 'Geld erfasst';

  @override
  String get bossHitMilestone => 'Meilenstein';

  @override
  String get bossHitLevelUp => 'Level-up';

  @override
  String get bossHitQuest => 'Quest abgeschlossen';

  @override
  String get bossHitOther => 'Fortschritt';

  @override
  String get bossRewardTitle => 'Besiege ihn bis Sonntag';

  @override
  String bossRewardBody(int motes) {
    return '$motes Lichtlein. Dein erster und dein vierter Boss bringen auch einen Titel.';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Besiegt am $dateString';
  }

  @override
  String bossDefeatedBody(int motes) {
    return '+$motes Lichtlein für Pips Hain. Am Montag kommt ein neuer Boss.';
  }

  @override
  String get bossDefeatedBadge => 'Besiegt';

  @override
  String get bossLastWeekLabel => 'Letzte Woche';

  @override
  String bossLastWeekBeaten(String name) {
    return 'Du hast den $name besiegt.';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return 'Der $name ist mit $hp LP entwischt. Diese Woche beginnt ganz neu.';
  }

  @override
  String get shopScreenLabel => 'Shop';

  @override
  String get shopTitle => 'Geschenke für Pip';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lichtlein',
      one: '$count Lichtlein',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'Accessoires';

  @override
  String get shopTabDecorations => 'Deko';

  @override
  String get shopHint =>
      'Lichtlein gibt es für belohnte Runden in Pips Hain, für Erfolge und den Wochenboss. An deinen XP ändern sie nie etwas.';

  @override
  String get shopUnfundedTitle => 'Ein Kauf wartet auf Lichtlein';

  @override
  String shopUnfundedBody(String items) {
    return 'Auf einem anderen Gerät hast du $items gekauft, als nicht genug Lichtlein da waren. Die Freischaltung passiert von selbst, sobald du genug hast.';
  }

  @override
  String get shopStateWearing => 'Angelegt';

  @override
  String get shopStateOwned => 'Gekauft';

  @override
  String get shopStateInGrove => 'Im Hain';

  @override
  String get shopStateHidden => 'Versteckt';

  @override
  String shopStateLocked(String letter) {
    return 'Frei ab $letter-Rang';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Lichtlein',
      one: 'Noch $count Lichtlein',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'Wartet auf Lichtlein';

  @override
  String get shopItemBandana => 'Halstuch';

  @override
  String get shopItemBell => 'Glöckchen';

  @override
  String get shopItemCape => 'Umhang';

  @override
  String get shopItemLeafWings => 'Blattflügel';

  @override
  String get shopItemLantern => 'Laterne';

  @override
  String get shopItemBook => 'Büchlein';

  @override
  String get shopItemLanternPost => 'Laternenpfahl';

  @override
  String get shopItemFlowerBed => 'Blumenbeet';

  @override
  String get shopItemBench => 'Holzbank';

  @override
  String get shopItemStonePath => 'Steinpfad';

  @override
  String get shopItemStarMobile => 'Sternenmobile';

  @override
  String get shopItemKoi => 'Koi';

  @override
  String get shopDescBandana => 'Ein weiches Tuch für kleine Abenteuer.';

  @override
  String get shopDescBell => 'Ein Glöckchen, das bimmelt, wenn Pip hüpft.';

  @override
  String get shopDescCape => 'Ein kurzer Umhang für mutige Tage.';

  @override
  String get shopDescLeafWings => 'Zwei Blätter, die wie Flügel flattern.';

  @override
  String get shopDescLantern => 'Eine winzige Laterne für späte Spaziergänge.';

  @override
  String get shopDescBook => 'Ein kleines Buch für stille Momente.';

  @override
  String get shopDescLanternPost => 'Ein warmes Licht am Wegesrand.';

  @override
  String get shopDescFlowerBed => 'Ein Fleckchen voller ruhiger Blüten.';

  @override
  String get shopDescBench => 'Ein Plätzchen, um eine Weile auszuruhen.';

  @override
  String get shopDescStonePath => 'Trittsteine durchs Gras.';

  @override
  String get shopDescStarMobile => 'Kleine Sterne, die sich im Wind drehen.';

  @override
  String get shopDescKoi => 'Ein gemächlicher, fröhlicher Koi für den Teich.';

  @override
  String get shopSlotNeck => 'Am Hals getragen';

  @override
  String get shopSlotBack => 'Auf dem Rücken getragen';

  @override
  String get shopSlotHeld => 'Von Pip gehalten';

  @override
  String get shopDecorationNote => 'Kommt in Pips Hain';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip mit $item';
  }

  @override
  String shopBuyButton(int price) {
    return 'Für $price Lichtlein kaufen';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return '$item kaufen?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return 'Kostet $price Lichtlein. Danach hast du noch $left.';
  }

  @override
  String get shopBuyConfirm => 'Kaufen';

  @override
  String shopResultOk(String item) {
    return 'Gekauft: $item. Viel Freude!';
  }

  @override
  String get shopResultNotEnough => 'Noch nicht genug Lichtlein.';

  @override
  String shopResultRankLocked(String letter) {
    return 'Das wird ab $letter-Rang freigeschaltet.';
  }

  @override
  String get shopResultAlreadyOwned => 'Das hast du schon.';

  @override
  String get shopResultUnknown => 'Diesen Artikel gibt es im Shop nicht mehr.';

  @override
  String shopNotEnoughHint(int balance) {
    return 'Du hast $balance Lichtlein. Mehr gibt es für belohnte Runden im Hain und den Wochenboss.';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return 'Erreiche den $letter-Rang (Level $level), um das zu kaufen.';
  }

  @override
  String shopWaitingHint(int price) {
    return 'Auf einem anderen Gerät gekauft. Wird freigeschaltet, sobald du $price Lichtlein hast.';
  }

  @override
  String get shopLockedButton => 'Gesperrt';

  @override
  String get shopWear => 'Anlegen';

  @override
  String get shopTakeOff => 'Ablegen';

  @override
  String shopWearReplaces(String item) {
    return 'Pip legt dafür ab: $item';
  }

  @override
  String get shopShowInGrove => 'Im Hain zeigen';

  @override
  String get shopHideFromGrove => 'Im Hain verstecken';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, Form: $form';
  }

  @override
  String get pipMoodNeutral => 'ruhig';

  @override
  String get pipMoodHappy => 'fröhlich';

  @override
  String get pipMoodCheer => 'jubelnd';

  @override
  String get pipMoodThinking => 'nachdenklich';

  @override
  String get pipMoodSleepy => 'schläfrig';

  @override
  String get pipFormSprout => 'Keimling';

  @override
  String get pipFormTwoLeaves => 'Zwei Blätter';

  @override
  String get pipFormBud => 'Knospe';

  @override
  String get pipFormBloom => 'Blüte';

  @override
  String get pipFormLeafCrown => 'Blätterkrone';

  @override
  String get pipFormCrown => 'Krone';

  @override
  String pipNoticeHint(String name) {
    return 'Öffnet den Hain von $name';
  }

  @override
  String get pipLineAllDone => 'Alles erledigt für heute. Gut gemacht.';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Gewohnheiten heute, dann laufen ihre Serien weiter.',
      one: 'Noch eine Gewohnheit heute, dann läuft ihre Serie weiter.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight =>
      'Es ist spät. Was noch offen ist, kann bis morgen warten.';

  @override
  String get pipLineMissedYesterday =>
      'Gestern verpasst? Einmal ist okay. Nur nicht zweimal.';

  @override
  String get pipLineMealNotLogged =>
      'Heute noch keine Mahlzeit eingetragen. Magst du eine hinzufügen?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Noch $xpString XP bis Level $level. Du bist ganz nah dran.';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Levels bis zu meiner nächsten Form.',
      one: 'Noch ein Level bis zu meiner nächsten Form.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay =>
      'Heute sind keine Gewohnheiten fällig. Ruhe zählt auch.';

  @override
  String get pipLineNewUser =>
      'Fang mit einer kleinen Sache an. Ich behalte den Überblick.';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tagesquests offen. Kleine Schritte zählen.',
      one: 'Noch eine Tagesquest offen. Kleine Schritte zählen.',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$weekday · $date';
  }

  @override
  String todayGreetingMorning(String name) {
    return 'Guten Morgen, $name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return 'Guten Tag, $name';
  }

  @override
  String todayGreetingEvening(String name) {
    return 'Guten Abend, $name';
  }

  @override
  String get todayGreetingMorningPlain => 'Guten Morgen';

  @override
  String get todayGreetingAfternoonPlain => 'Guten Tag';

  @override
  String get todayGreetingEveningPlain => 'Guten Abend';

  @override
  String get todayProfileTooltip => 'Profil';

  @override
  String get todayStatusLabel => 'Status';

  @override
  String get todayLevelLabel => 'Level';

  @override
  String todayXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String todayXpToNext(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Noch $xpString XP bis Level $level';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'XP bis Level $level';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return 'Gewohnheiten: heute $done von $total erledigt';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Gesundheit: heute $kcalString kcal eingetragen';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'Geld: $amount netto in diesem Monat';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quests: $count aktiv',
      one: 'Quests: $count aktiv',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area: noch nichts';
  }

  @override
  String get todayDailyQuests => 'Tagesquests';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get todayQuestsEmpty =>
      'Heute steht nichts auf der Liste. Genieß die Ruhe.';

  @override
  String get todayQuestMeal => 'Mahlzeit eintragen';

  @override
  String todayQuestMove(int minutes) {
    return '$minutes Minuten bewegen';
  }

  @override
  String get todayQuestSpend => 'Heutige Ausgaben erfassen';

  @override
  String get todayQuestSetupHabit => 'Starte deine erste Gewohnheit';

  @override
  String get todayQuestSetupHabitSubtitle =>
      'Etwas Kleines, das du jeden Tag schaffst';

  @override
  String get todayQuestSetupQuest => 'Starte eine Quest';

  @override
  String get todayQuestSetupQuestSubtitle =>
      'Ein großes Ziel in kleinen Schritten';

  @override
  String get todayQuestSetupMoney => 'Finanzen einrichten';

  @override
  String get todayQuestSetupMoneySubtitle => 'Dauert etwa eine Minute';

  @override
  String todayRewardXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '+$xpString XP';
  }

  @override
  String todayCompleteAction(String title) {
    return 'Abhaken: $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, erledigt';
  }

  @override
  String todayUndoAction(String title) {
    return 'Als nicht erledigt markieren: $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '$title erledigt';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$title erledigt · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String onboardingMeetPip(String name) {
    return 'Hi, ich bin $name. Ich behalte deinen Fortschritt im Blick und stupse dich sanft an.';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rank-Rang · $form';
  }

  @override
  String get onboardingNameQuestion => 'Wie soll ich dich nennen?';

  @override
  String get onboardingNameHint => 'Dein Name';

  @override
  String get onboardingNameNote => 'Du kannst das später im Profil ändern.';

  @override
  String onboardingFocusGreeting(String name) {
    return 'Schön, dich kennenzulernen, $name.';
  }

  @override
  String get onboardingFocusQuestion => 'Woran möchtest du arbeiten?';

  @override
  String get onboardingFocusNote =>
      'Wähle beliebig viele. Deine Tagesquests richten sich danach; ohne Auswahl gilt alles.';

  @override
  String get onboardingHabitQuestion => 'Wähle eine erste Gewohnheit';

  @override
  String get onboardingHabitNote =>
      'Klein ist genau richtig. Du kannst sie jederzeit ändern.';

  @override
  String get onboardingHabitStart => 'Mit dieser Gewohnheit starten';

  @override
  String get onboardingFinish => 'Los geht’s';

  @override
  String get onboardingHabitRead => '10 Seiten lesen';

  @override
  String get onboardingHabitWater => 'Ein Glas Wasser trinken';

  @override
  String get onboardingHabitWalk => '10 Minuten spazieren gehen';

  @override
  String get onboardingHabitStretch => '5 Minuten dehnen';

  @override
  String get onboardingHabitMeditate => '5 Minuten meditieren';

  @override
  String get onboardingHabitPlan => 'Den nächsten Tag planen';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · $minutes Min. täglich';
  }

  @override
  String get onboardingHabitCreateError =>
      'Die Gewohnheit konnte nicht hinzugefügt werden. Du kannst sie später unter „Routinen“ hinzufügen.';

  @override
  String get groveHud => 'Pips Hain';

  @override
  String get groveTitle => 'Mach mal Pause';

  @override
  String get groveSceneLabel =>
      'Pips Hain: ein Teich, ein leuchtender Baum und das Schwarze Brett der Woche';

  @override
  String get groveHop => 'Hüpf, Pip!';

  @override
  String get groveHopHint => 'Hüpfspiel am Teich spielen';

  @override
  String get groveBreathe => 'Atmen';

  @override
  String get groveBreatheHint => 'Langsam mit Pip atmen';

  @override
  String get groveBoss => 'Wochenboss';

  @override
  String get groveBossHint => 'Den Boss dieser Woche ansehen';

  @override
  String get groveShop => 'Shop';

  @override
  String get groveGames => 'Spiele';

  @override
  String get groveShopHint => 'Lichtlein für Deko und Accessoires ausgeben';

  @override
  String get grovePlaysTitle => 'Belohnte Runden heute';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left von $max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return 'Belohnte Runden heute noch übrig: $left von $max. Heute gespielt: $used.';
  }

  @override
  String get grovePlaysBody =>
      'Jede erledigte Tagesquest bringt dir eine Runde. Spiele geben Lichtlein für Pips Hain, niemals XP.';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lichtlein',
      one: '$count Lichtlein',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lichtlein',
      one: 'Lichtlein',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'Runde wird gespeichert…';

  @override
  String groveRewardEarned(int motes) {
    return '+$motes Lichtlein für Pips Hain';
  }

  @override
  String get groveRewardPractice =>
      'Übungsrunde. Erledige eine Tagesquest, um dir eine belohnte Runde zu verdienen.';

  @override
  String groveRewardAllUsed(int max) {
    return 'Übungsrunde. Alle $max belohnten Runden sind für heute aufgebraucht.';
  }

  @override
  String get groveBackToGrove => 'Zurück zum Hain';

  @override
  String get grovePause => 'Pausieren';

  @override
  String get grovePaused => 'Pausiert';

  @override
  String get groveResume => 'Weiter';

  @override
  String get groveStartOver => 'Neu starten';

  @override
  String get hopHint => 'Tippen zum Hüpfen · halten für höhere Sprünge';

  @override
  String get hopGameLabel =>
      'Hüpf, Pip! Tippen zum Hüpfen, halten für einen höheren Sprung.';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Noch $seconds Sekunden',
      one: 'Noch $seconds Sekunde',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return 'Noch $left von $total Herzen';
  }

  @override
  String get hopTimeUp => 'Zeit ist um!';

  @override
  String get hopOutOfHearts => 'Keine Herzen mehr';

  @override
  String get hopScore => 'Punkte';

  @override
  String get hopMotes => 'Lichtlein';

  @override
  String get hopPads => 'Seerosen';

  @override
  String get hopBest => 'Rekord';

  @override
  String get hopNewBest => 'Neuer Rekord!';

  @override
  String get hopPlayAgain => 'Nochmal spielen';

  @override
  String get breatheHud => 'Atmen mit Pip';

  @override
  String get breathePattern => 'Quadrat · 4-4-4-4';

  @override
  String get breathePatternLabel =>
      'Quadratatmung: einatmen, halten, ausatmen und halten, je 4 Sekunden';

  @override
  String get breatheGetReady => 'Mach dich bereit';

  @override
  String get breatheIn => 'Einatmen';

  @override
  String get breatheHold => 'Halten';

  @override
  String get breatheOut => 'Ausatmen';

  @override
  String breatheCycle(int current, int total) {
    return 'Atemzug $current von $total';
  }

  @override
  String get breatheHint =>
      'Halte irgendwo gedrückt, während du einatmest.\nLass los, um auszuatmen.';

  @override
  String breatheCountsToward(String habit) {
    return 'Abschließen zählt für $habit';
  }

  @override
  String get breatheFinishedTitle => 'Schön gemacht';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count langsame Atemzüge mit Pip.',
      one: 'Ein langsamer Atemzug mit Pip.',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return '$habit abhaken';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '$habit ist für heute erledigt';
  }

  @override
  String get breatheAgain => 'Noch einmal atmen';

  @override
  String get celebrateLevelUp => 'Level-up';

  @override
  String get celebrateLevel => 'Level';

  @override
  String celebrateLevelShort(int level) {
    return 'Lv $level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name ist von Level $from auf Level $to aufgestiegen';
  }

  @override
  String get celebrateMarkSpot => 'Tupfer';

  @override
  String get celebrateMarkSash => 'Schärpe';

  @override
  String get celebrateMarkSpark => 'Funke';

  @override
  String get celebrateMarkArms => 'Ärmchen';

  @override
  String get celebrateMarkTassel => 'Quaste';

  @override
  String get celebrateMarkEyeGlint => 'Augenglanz';

  @override
  String get celebrateMarkBlush => 'Rotbäckchen';

  @override
  String get celebrateMarkRankPin => 'Rangnadel';

  @override
  String get celebrateMarkAura => 'Schimmer';

  @override
  String get celebrateMarkGoldRim => 'Goldrand';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name hat einen neuen Tupfer entdeckt';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name hat eine Schärpe entdeckt';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name hat einen Funken entdeckt';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name sind kleine Ärmchen gewachsen';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name hat eine Quaste entdeckt';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$name hat jetzt Glanz in den Augen';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name hat zarte Rotbäckchen bekommen';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name hat sich eine Rangnadel verdient';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name hat einen sanften Schimmer entdeckt';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name hat sich einen Goldrand verdient';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name hat $count neue Merkmale entdeckt',
      one: '$name hat ein neues Merkmal entdeckt',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name ist ausgewachsen und stolz auf dich';
  }

  @override
  String get celebrateMarkPerLevel => 'Ein neues Wachstumsmerkmal pro Level.';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Noch $count Levels, bis $name mit dem $letter-Rang zwei Blätter wachsen.',
      one:
          'Noch $count Level, bis $name mit dem $letter-Rang zwei Blätter wachsen.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Noch $count Levels, bis $name mit dem $letter-Rang eine Knospe bekommt.',
      one:
          'Noch $count Level, bis $name mit dem $letter-Rang eine Knospe bekommt.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Levels, bis $name mit dem $letter-Rang erblüht.',
      one: 'Noch $count Level, bis $name mit dem $letter-Rang erblüht.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Noch $count Levels, bis $name mit dem $letter-Rang eine Blätterkrone bekommt.',
      one:
          'Noch $count Level, bis $name mit dem $letter-Rang eine Blätterkrone bekommt.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Noch $count Levels, bis sich $name mit dem $letter-Rang seine Krone verdient.',
      one:
          'Noch $count Level, bis sich $name mit dem $letter-Rang seine Krone verdient.',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name ist in seiner Endform. Jedes Level bringt trotzdem ein neues Merkmal.';
  }

  @override
  String celebrateXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString / $totalString XP';
  }

  @override
  String celebrateToLevel(int level) {
    return 'bis Level $level';
  }

  @override
  String get celebrateNice => 'Super';

  @override
  String get celebrateSystemNotice => 'Systemmeldung';

  @override
  String get celebrateRankUp => 'Rangaufstieg';

  @override
  String celebrateRankReached(int level) {
    return 'Du hast Level $level erreicht. Jede Gewohnheit, Mahlzeit, Ausgabe und jeder Meilenstein, den du erfasst hast, hat dich hierher gebracht.';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name sind zwei Blätter gewachsen';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name ist eine Knospe gewachsen';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name ist erblüht';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name ist eine Blätterkrone gewachsen';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name ist eine Krone gewachsen';
  }

  @override
  String get celebrateGrowthRule =>
      'Mit jedem Rang eine neue Form, mit jedem Level ein neues Merkmal.';

  @override
  String get celebrateTotalXp => 'XP gesamt';

  @override
  String get celebrateNextRank => 'Nächster Rang';

  @override
  String get celebrateTopRank => 'Höchster Rang erreicht';

  @override
  String get celebrateContinue => 'Weiter';

  @override
  String get celebrateSkip => 'Überspringen';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'Level-up! Du hast Level $level erreicht.';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'Rangaufstieg! Dein neuer Rang: $rank.';
  }

  @override
  String get todayQuestMealHint => 'Mahlzeit oder Snack';

  @override
  String get todayQuestMoveHint => 'Ein Spaziergang zählt';

  @override
  String get todayQuestSpendHint =>
      'Alles, was du ausgegeben oder eingenommen hast';

  @override
  String get todayAttrSetUp => 'Einrichten';

  @override
  String get todayAttrStartOne => 'Jetzt starten';

  @override
  String get fireflyTitle => 'Glühwürmchenfang';

  @override
  String get fireflyHotspotHint =>
      'Fange auf der Wiese Glühwürmchen in einem Glas';

  @override
  String get fireflyGameLabel =>
      'Glühwürmchenfang. Ziehe, um Pip zu bewegen, und fange die Glühwürmchen im Glas.';

  @override
  String get fireflyHint =>
      'Ziehen, um Pip zu bewegen · fange die Glühwürmchen';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Glühwürmchen im Glas',
      one: '$count Glühwürmchen im Glas',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'Leuchten';

  @override
  String fireflyGlowAt(int count) {
    return '×2 ab $count';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'Leuchtserie: $count von $total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leuchtendes Glas: Die nächsten $count Fänge zählen doppelt',
      one: 'Leuchtendes Glas: Der nächste Fang zählt doppelt',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'Glühwürmchen';

  @override
  String get fireflyGolden => 'Goldene';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Die Zeit ist um! Du hast $score Punkte geholt.',
      one: 'Die Zeit ist um! Du hast $score Punkt geholt.',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'Blattgleiter';

  @override
  String get glideHotspotHint =>
      'Reite auf einem fallenden Blatt durch die Zweige';

  @override
  String get glideGameLabel =>
      'Blattgleiter. Tippe, um aufzusteigen, und gleite durch die Lücken zwischen den Zweigen.';

  @override
  String get glideHint => 'Tippen zum Aufsteigen · gleite durch die Lücken';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Punktestand: $count Punkte',
      one: 'Punktestand: $count Punkt',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'Lücken';

  @override
  String get glideDew => 'Tau';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Keine Herzen mehr. Du hast $score Punkte geholt.',
      one: 'Keine Herzen mehr. Du hast $score Punkt geholt.',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'Laternenecho';

  @override
  String get lanternHotspotHint =>
      'Sieh zu, wie die Laternen aufleuchten, und wiederhole sie in derselben Reihenfolge';

  @override
  String get lanternGameLabel =>
      'Laternenecho. Sieh zu, wie die Laternen aufleuchten, und tippe sie dann in derselben Reihenfolge an.';

  @override
  String get lanternHint =>
      'Sieh den Laternen zu · tippe sie dann der Reihe nach an';

  @override
  String get lanternRound => 'Runde';

  @override
  String lanternRoundLabel(int round) {
    return 'Runde $round';
  }

  @override
  String get lanternWatch => 'Zuschauen';

  @override
  String get lanternYourTurn => 'Du bist dran';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return 'Zuschauen: Schritt $step von $total';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'Du bist dran: Schritt $step von $total';
  }

  @override
  String get lanternLeaf => 'Blatt';

  @override
  String get lanternMoon => 'Mond';

  @override
  String get lanternStar => 'Stern';

  @override
  String get lanternDrop => 'Tropfen';

  @override
  String lanternButton(String name) {
    return 'Laterne $name';
  }

  @override
  String lanternButtonLit(String name) {
    return 'Laterne $name, leuchtet';
  }

  @override
  String get lanternMistakeAnnounce => 'Nicht diese. Sieh noch einmal zu.';

  @override
  String get lanternLanterns => 'Laternen';

  @override
  String get lanternPerfect => 'Perfektes Echo!';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Keine Herzen mehr. Du hast $score Runden wiederholt.',
      one: 'Keine Herzen mehr. Du hast $score Runde wiederholt.',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Perfektes Echo! Du hast alle $score Runden wiederholt.',
      one: 'Perfektes Echo! Du hast $score Runde wiederholt.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning =>
      'Guten Morgen! Der Teich wacht gerade erst auf.';

  @override
  String get grovePipGreetAfternoon =>
      'Guten Tag. Das Gras ist heute schön warm.';

  @override
  String get grovePipGreetEvening =>
      'Guten Abend. Im Hain ist es jetzt ganz still.';

  @override
  String grovePipGreetName(String name) {
    return 'Hallo, $name. Schön, dass du vorbeischaust.';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count belohnte Runden. $game?',
      one: 'Noch $count belohnte Runde. $game?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lichtlein gespart. Das summiert sich.',
      one: '$count Lichtlein gespart. Das summiert sich.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone =>
      'Noch keine Lichtlein. Belohnte Runden bringen ein paar.';

  @override
  String get grovePipIdleFireflies =>
      'Heute Nacht sind die Glühwürmchen unterwegs.';

  @override
  String get grovePipIdlePollen => 'Schau, der Blütenstaub tanzt.';

  @override
  String get grovePipIdleHere => 'Ich mag es hier.';

  @override
  String get grovePipIdlePond => 'Der Teich ist so still. Schön, oder?';

  @override
  String get grovePipIdleTree => 'Der alte Baum summt, wenn der Wind weht.';

  @override
  String get grovePipTickles => 'Das kitzelt!';

  @override
  String get grovePipWake => 'Oh! Ich hab nur kurz die Augen ausgeruht.';

  @override
  String grovePipLabel(String name) {
    return '$name. Tippen zum Plaudern, lange drücken für die Karte von $name';
  }

  @override
  String grovePipPetAction(String name) {
    return '$name streicheln';
  }

  @override
  String grovePipCardForm(String form) {
    return 'Form: $form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '$count von $total Wachstumsmerkmalen';
  }

  @override
  String get grovePipCardWearingNone =>
      'Noch nichts. Im Shop gibt es ein paar Kleinigkeiten.';

  @override
  String grovePipRenameTitle(String name) {
    return '$name umbenennen';
  }

  @override
  String get foodCategoryBreakfast => 'Frühstück';

  @override
  String get foodCategoryBreadsRice => 'Reis & Brot';

  @override
  String get foodCategoryDals => 'Dals';

  @override
  String get foodCategoryCurries => 'Currys';

  @override
  String get foodCategorySouthIndian => 'Südindisch';

  @override
  String get foodCategorySnacks => 'Snacks';

  @override
  String get foodCategorySweets => 'Süßes';

  @override
  String get foodCategoryDrinks => 'Getränke';

  @override
  String get foodCategoryFruitsVeg => 'Obst & Gemüse';

  @override
  String get foodCategoryProtein => 'Milch, Eier & Nüsse';

  @override
  String get foodCategoryGlobal => 'Alltag & international';

  @override
  String get foodCategoryMine => 'Mein Lebensmittel';

  @override
  String get foodFilterAll => 'Alle';

  @override
  String get foodFilterMine => 'Meine Lebensmittel';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'klein',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mittel',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'groß',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stück',
      one: 'Stück',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Katoris',
      one: 'Katori',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Schüsseln',
      one: 'Schüssel',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teller',
      one: 'Teller',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tassen',
      one: 'Tasse',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gläser',
      one: 'Glas',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'EL',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'TL',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scheiben',
      one: 'Scheibe',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Messlöffel',
      one: 'Messlöffel',
    );
    return '$_temp0';
  }

  @override
  String foodAmount(String qty, String unit) {
    return '$qty $unit';
  }

  @override
  String foodAmountWithWeight(String amount, String weight) {
    return '$amount ($weight)';
  }

  @override
  String foodProteinAmount(String value) {
    return '$value g Eiweiß';
  }

  @override
  String foodFibreAmount(String value) {
    return '$value g Ballaststoffe';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · $protein g Eiweiß · $fibre g Ballaststoffe';
  }

  @override
  String foodPer100g(String values) {
    return 'Pro 100 g: $values';
  }

  @override
  String foodPer100ml(String values) {
    return 'Pro 100 ml: $values';
  }

  @override
  String get foodFibre => 'Ballaststoffe';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · Heute';
  }

  @override
  String get foodChangeMeal => 'Mahlzeit ändern';

  @override
  String get foodQuickAdd => 'Schnelleintrag';

  @override
  String get foodSearchHint => 'Lebensmittel suchen: poha, dal, chawal…';

  @override
  String get foodSearchClear => 'Suche leeren';

  @override
  String get foodMyMeals => 'Meine Mahlzeiten';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Lebensmittel · $kcal kcal',
      one: '1 Lebensmittel · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'Alle hinzufügen';

  @override
  String foodAddAllOf(String name) {
    return 'Alles aus $name auf den Teller legen';
  }

  @override
  String foodOptionsFor(String name) {
    return 'Optionen für $name';
  }

  @override
  String get foodDeleteSavedMeal => 'Gespeicherte Mahlzeit löschen';

  @override
  String foodDeleted(String name) {
    return '$name gelöscht';
  }

  @override
  String get foodSavePlateTitle => 'Teller speichern';

  @override
  String get foodSavePlateBody => 'Mit einem Tippen wieder eintragen';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bibliothek · $countString Lebensmittel',
      one: 'Bibliothek · 1 Lebensmittel',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Treffer',
      one: '1 Treffer',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return '$name hinzufügen';
  }

  @override
  String foodAdded(String name) {
    return '$name hinzugefügt';
  }

  @override
  String get foodYours => 'Eigenes';

  @override
  String get foodCantFind => 'Nicht dabei?';

  @override
  String get foodCreateFood => 'Lebensmittel erstellen';

  @override
  String foodNoMatches(String query) {
    return 'Keine Treffer für „$query“';
  }

  @override
  String get foodNoMatchesBody =>
      'Erstell es einmal, dann ist es beim nächsten Mal da. Oder trag die Werte per Schnelleintrag ein.';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teller · $count Lebensmittel',
      one: 'Teller · 1 Lebensmittel',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => 'Prüfen';

  @override
  String get foodDiscardTitle => 'Diesen Teller verwerfen?';

  @override
  String get foodDiscardBody =>
      'Die Lebensmittel darauf werden nicht eingetragen.';

  @override
  String get foodDiscard => 'Verwerfen';

  @override
  String get foodLoading => 'Lebensmittel werden geladen';

  @override
  String get foodSize => 'Größe';

  @override
  String get foodMeasure => 'Einheit';

  @override
  String get foodGramsChip => 'Gramm';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => 'Gesamtgewicht';

  @override
  String get foodAddToPlate => 'Auf den Teller';

  @override
  String get foodLogJustThis => 'Nur das eintragen';

  @override
  String get foodUpdate => 'Aktualisieren';

  @override
  String get foodRemove => 'Entfernen';

  @override
  String get foodEditFood => 'Lebensmittel bearbeiten';

  @override
  String get foodYourPlate => 'Dein Teller';

  @override
  String get foodBackToSearch => 'Zurück zur Suche';

  @override
  String foodChangeAmountOf(String name) {
    return 'Menge von $name ändern';
  }

  @override
  String foodRemoveItem(String name) {
    return '$name entfernen';
  }

  @override
  String get foodAddMore => 'Mehr Essen hinzufügen';

  @override
  String get foodPlateEmpty => 'Dein Teller ist leer.';

  @override
  String get foodOnThisPlate => 'kcal auf diesem Teller';

  @override
  String get foodAfterThisMeal => 'Nach dieser Mahlzeit';

  @override
  String get foodEstimates => 'Werte sind geschätzt';

  @override
  String get foodSaveAsMeal => 'Als eigene Mahlzeit speichern';

  @override
  String get foodSaveAsMealBody =>
      'Diesen Teller mit einem Tippen wieder eintragen';

  @override
  String get foodMealName => 'Name der Mahlzeit';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Mein Frühstück',
      'lunch': 'Mein Mittagessen',
      'dinner': 'Mein Abendessen',
      'other': 'Mein Snack',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return 'Mahlzeit eintragen · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal eingetragen · $kcal kcal';
  }

  @override
  String foodMealSaved(String name) {
    return 'Als „$name“ gespeichert';
  }

  @override
  String get foodQuickAddBody =>
      'Trag die Werte von der Verpackung oder der Speisekarte ein.';

  @override
  String get foodKcalLabel => 'Kalorien (kcal)';

  @override
  String get foodKcalRequired => 'Gib die Kalorien ein';

  @override
  String get foodFibreGrams => 'Ballaststoffe (g)';

  @override
  String foodValueTooHigh(String max) {
    return 'Höchstens $max';
  }

  @override
  String get foodEditorPer100 => 'Werte pro 100 g';

  @override
  String get foodEditorPer100Hint =>
      'Übernimm sie von der Verpackung oder aus einem Rezept. Du kannst sie später ändern.';

  @override
  String get foodPieceWeight => 'Gewicht pro Stück (optional)';

  @override
  String get foodPieceWeightHelp => 'So kannst du es stückweise eintragen.';

  @override
  String get foodSaveFood => 'Lebensmittel speichern';

  @override
  String get foodNotFound => 'Dieses Lebensmittel gibt es nicht mehr.';

  @override
  String foodEditItem(String name) {
    return '$name bearbeiten';
  }

  @override
  String foodMoveTo(String meal) {
    return 'Zum $meal verschieben';
  }

  @override
  String get foodDeleteMeal => 'Mahlzeit löschen';

  @override
  String get healthDailyFibre => 'Ballaststoffe pro Tag';

  @override
  String get foodEnterNumber => 'Gib eine Zahl ein';

  @override
  String get notifyChannelMealsName => 'Mahlzeiten-Erinnerungen';

  @override
  String get notifyChannelMealsDescription =>
      'Ein kleiner Stupser zur Essenszeit, wenn eine geplante Mahlzeit noch nicht eingetragen ist';

  @override
  String get mealReminderTitleBreakfast => 'Zeit fürs Frühstück';

  @override
  String get mealReminderTitleLunch => 'Zeit fürs Mittagessen';

  @override
  String get mealReminderTitleDinner => 'Zeit fürs Abendessen';

  @override
  String get mealReminderTitleSnack => 'Zeit für einen Snack';

  @override
  String mealReminderBody(String foods) {
    return 'Geplant: $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal eingetragen · $kcal kcal';
  }

  @override
  String get dietVeg => 'Vegetarisch';

  @override
  String get dietEgg => 'Enthält Ei';

  @override
  String get dietNonVeg => 'Nicht vegetarisch';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString wegen deiner Ernährungsweise ausgeblendet',
      one: '1 wegen deiner Ernährungsweise ausgeblendet',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'Alle zeigen';

  @override
  String get dietShowingAll => 'Alle Lebensmittel werden gezeigt';

  @override
  String get dietHideAgain => 'Wieder ausblenden';

  @override
  String get dietNoMatchesTitle =>
      'Hier passt nichts zu deiner Ernährungsweise';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString Lebensmittel passen zu „$query“, aber nicht zu deiner Ernährungsweise.',
      one:
          '1 Lebensmittel passt zu „$query“, aber nicht zu deiner Ernährungsweise.',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Frühstück planen',
      'lunch': 'Mittagessen planen',
      'dinner': 'Abendessen planen',
      'other': 'Snack planen',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'Für den Tag geplant';

  @override
  String get foodPlanRepeat => 'Einplanen für';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return 'Jeden $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return 'Nur $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return 'Im Plan speichern · $kcal kcal';
  }

  @override
  String get foodPlanTooBig =>
      'Dieser Teller ist zu voll zum Planen. Nimm ein paar Lebensmittel herunter.';

  @override
  String get foodPlanPastDay => 'Vergangene Tage lassen sich nicht ändern.';

  @override
  String get foodPlanDiscardTitle => 'Diese Änderungen verwerfen?';

  @override
  String get foodPlanDiscardBody => 'Der Plan bleibt, wie er war.';

  @override
  String get planTitle => 'Essensplan';

  @override
  String planWeekLabel(int week, String range) {
    return 'KW $week · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => 'Vorherige Woche';

  @override
  String get planNextWeek => 'Nächste Woche';

  @override
  String get planMoreOptions => 'Weitere Optionen';

  @override
  String get planCopyDay => 'Tag kopieren';

  @override
  String get planTemplates => 'Vorlagen';

  @override
  String get planClearDay => 'Tag leeren';

  @override
  String get planUseWeekly => 'Wochenplan verwenden';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget kcal · $fibre / $fibreTarget g Ballaststoffe';
  }

  @override
  String get planChangedToday => 'Für heute geändert';

  @override
  String get planChangedThisDay => 'Für diesen Tag geändert';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Frühstück planen',
      'lunch': 'Mittagessen planen',
      'dinner': 'Abendessen planen',
      'other': 'Snack planen',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => 'Nichts geplant';

  @override
  String get planCopyToDays => 'Auf andere Tage kopieren';

  @override
  String get planClearThisDay => 'Für diesen Tag entfernen';

  @override
  String planClearEveryWeek(String weekday) {
    return 'Für jeden $weekday entfernen';
  }

  @override
  String planMealCleared(String meal) {
    return '$meal entfernt';
  }

  @override
  String planDayCleared(String day) {
    return '$day geleert';
  }

  @override
  String planBackToWeekly(String day) {
    return '$day folgt wieder deinem Wochenplan';
  }

  @override
  String get planRepeatsNote =>
      'Dein Plan wiederholt sich jede Woche. Tippe auf eine Mahlzeit, um sie zu ändern.';

  @override
  String planItemCounted(String qty, String food) {
    return '$qty $food';
  }

  @override
  String get planEmptyTitle => 'Plane deine Mahlzeiten nur einmal';

  @override
  String get planEmptyBody =>
      'Der Plan wiederholt sich jede Woche, und jeden Tag kannst du einzeln ändern.';

  @override
  String get planEmptyStart => 'Heutige Mahlzeiten planen';

  @override
  String get planEmptyTemplate => 'Mit einer Vorlage starten';

  @override
  String get planEmptyMyMeals =>
      'Deine gespeicherten Mahlzeiten (Meine Mahlzeiten) stehen zur Auswahl.';

  @override
  String planClearDayTitle(String day) {
    return '$day leeren?';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'Nur dieses Datum leeren oder jeden $weekday in deinem Wochenplan?';
  }

  @override
  String get planClearOnlyThisDate => 'Nur dieses Datum';

  @override
  String planCopyDayTitle(String day) {
    return '$day kopieren';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Frühstück von $day kopieren',
      'lunch': 'Mittagessen von $day kopieren',
      'dinner': 'Abendessen von $day kopieren',
      'other': 'Snack von $day kopieren',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'Kopieren auf';

  @override
  String get planCopyRepeat => 'Wiederholen';

  @override
  String get planCopyEveryWeek => 'Jede Woche';

  @override
  String get planCopyOnlyDates => 'Nur an diesen Tagen';

  @override
  String get planCopyReplaces =>
      'Das ersetzt, was an diesen Tagen geplant ist.';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auf $count Tage kopieren',
      one: 'Auf 1 Tag kopieren',
      zero: 'Kopieren',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auf $count Tage kopiert',
      one: 'Auf 1 Tag kopiert',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'An diesem Tag ist noch nichts geplant.';

  @override
  String planDayPast(String day) {
    return '$day, vorbei';
  }

  @override
  String get planTemplatesEmpty =>
      'Speichere eine Woche, die dir gefällt, und nutze sie jederzeit wieder.';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mahlzeiten',
      one: '1 Mahlzeit',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => 'Anwenden';

  @override
  String get planTemplateRename => 'Umbenennen';

  @override
  String get planTemplateSaveWeek => 'Diese Woche als Vorlage speichern';

  @override
  String planTemplateDefaultName(String date) {
    return 'Woche vom $date';
  }

  @override
  String get planTemplateName => 'Name der Vorlage';

  @override
  String get planTemplateNameRequired => 'Gib ihr einen Namen';

  @override
  String planTemplateLimit(int count) {
    return 'Du kannst bis zu $count Vorlagen behalten. Lösch eine, um eine neue zu speichern.';
  }

  @override
  String get planTemplateEmptyWeek =>
      'Plane ein paar Mahlzeiten, dann kannst du diese Woche speichern.';

  @override
  String planTemplateApplyTitle(String name) {
    return '„$name“ anwenden?';
  }

  @override
  String get planTemplateApplyBody =>
      'Die Vorlage ersetzt deinen Wochenplan. Vergangene Tage bleiben, wie sie waren.';

  @override
  String get planTemplateResetChanged => 'Auch geänderte Tage zurücksetzen';

  @override
  String planTemplateApplied(String name) {
    return '„$name“ angewendet';
  }

  @override
  String planTemplateDeleted(String name) {
    return '„$name“ gelöscht';
  }

  @override
  String get planPlannedTag => 'Geplant';

  @override
  String get planAteThis => 'Gegessen';

  @override
  String get planChange => 'Ändern';

  @override
  String planLogMeal(String meal) {
    return '$meal wie geplant eintragen';
  }

  @override
  String get planInvite =>
      'Mahlzeiten einmal planen, sie wiederholen sich jede Woche';

  @override
  String get planInviteAction => 'Essensplan öffnen';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return 'Nach Plan essen · $done von $total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return 'Als Nächstes $meal: $foods';
  }

  @override
  String get todayQuestPlanDone => 'Alle geplanten Mahlzeiten eingetragen';

  @override
  String todayQuestPlanLog(String meal) {
    return '$meal wie geplant eintragen';
  }

  @override
  String get groceryTitle => 'Einkaufsliste';

  @override
  String get groceryThisWeek => 'Diese Woche';

  @override
  String get groceryNextWeek => 'Nächste Woche';

  @override
  String get groceryToBuy => 'Zu kaufen';

  @override
  String get groceryToCook => 'Zu kochen';

  @override
  String get groceryMine => 'Meine Einträge';

  @override
  String groceryTicked(int done, int total) {
    return '$done von $total abgehakt';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mahlzeiten',
      one: '1 Mahlzeit',
    );
    return '$_temp0';
  }

  @override
  String groceryTimes(String count) {
    return '× $count';
  }

  @override
  String groceryKg(String value) {
    return '$value kg';
  }

  @override
  String groceryLitres(String value) {
    return '$value l';
  }

  @override
  String get groceryAddHint => 'Eintrag hinzufügen';

  @override
  String get groceryAmountHint => 'Menge';

  @override
  String get groceryAdd => 'Zur Liste hinzufügen';

  @override
  String groceryRemove(String name) {
    return '$name entfernen';
  }

  @override
  String get groceryEmpty => 'Für diese Woche ist noch nichts geplant.';

  @override
  String groceryNoteToday(String sunday) {
    return 'Aus deinem Essensplan, heute bis $sunday. Mengen sind aufgerundet.';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return 'Aus deinem Essensplan, $monday bis $sunday. Mengen sind aufgerundet.';
  }

  @override
  String get groceryCopy => 'Kopieren';

  @override
  String get groceryCopied => 'Einkaufsliste kopiert';

  @override
  String get groceryLoading => 'Deine Liste wird vorbereitet';

  @override
  String get healthDietTitle => 'Ernährungsweise';

  @override
  String get healthDietEverything => 'Alles';

  @override
  String get healthDietEgg => 'Vegetarisch mit Ei';

  @override
  String get healthDietVeg => 'Vegetarisch';

  @override
  String get healthDietNote =>
      'Blendet Lebensmittel aus der Bibliothek aus, die nicht passen. Bei der Suche kannst du trotzdem alle zeigen.';

  @override
  String get healthDietAppliesNow => 'Gilt sofort';

  @override
  String get healthReminderTitle => 'Mahlzeiten-Erinnerungen';

  @override
  String get healthReminderSwitch => 'Zu den Essenszeiten erinnern';

  @override
  String get healthReminderNote =>
      'Nur wenn die Mahlzeit geplant und noch nicht eingetragen ist.';

  @override
  String get healthReminderOff => 'Aus';

  @override
  String healthReminderTimeFor(String meal) {
    return 'Erinnerungszeit für $meal';
  }

  @override
  String healthReminderFor(String meal) {
    return 'Erinnerung für $meal';
  }

  @override
  String get healthSettingsTitle => 'Gesundheitseinstellungen';
}
