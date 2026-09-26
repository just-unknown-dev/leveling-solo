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
  String get commonDone => 'Fertig';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonConfirm => 'Bestätigen';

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
  String commonLevelShort(int level) {
    return 'Lv$level';
  }

  @override
  String commonXp(int xp) {
    return '$xp XP';
  }

  @override
  String commonKcal(int value) {
    return '$value kcal';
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
  String get dashboardFocusLanesTitle => 'Fokusbereiche';

  @override
  String get dashboardFocusLanesSubtitle =>
      'Wähle den Bereich, der heute Aufmerksamkeit braucht, und halte die anderen parallel in Bewegung.';

  @override
  String dashboardWelcomeBack(String name) {
    return 'Willkommen zurück, $name';
  }

  @override
  String get dashboardDefaultName => 'Held';

  @override
  String get dashboardHeaderTagline =>
      'Dein aufgeräumter Ort, um in allen Bereichen Schwung aufzubauen.';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return 'Noch $xpLeft XP bis Level $nextLevel, $name. Ein starker Push in irgendeinem Bereich bringt dich sofort dorthin.';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return 'Alle Bereiche stehen auf Grün, $name. Level $level läuft auf Hochtouren — noch $xpLeft XP bis zum nächsten Meilenstein. Nutze den Vorsprung, um tiefer zu gehen.';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return 'Gewohnheitskette erledigt, $name. Trag noch $kcalLeft kcal ein, dann ist der Gesundheitsbereich geschafft — auf Level $level warten noch $xpLeft XP.';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return 'Gewohnheiten sitzen, $name. Bring den Finanzbereich ins Plus und sichere dir die XP — noch $xpLeft bis Level $nextLevel.';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return 'Gewohnheiten erledigt, $name. Starte eine eigene Quest, um den vierten Bereich anzutreiben und die restlichen $xpLeft XP schneller zu holen.';
  }

  @override
  String dashboardNarrativeHabitsNearlyDone(
    int remaining,
    String name,
    int level,
    int xpLeft,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Noch $remaining Gewohnheiten',
      one: 'Noch $remaining Gewohnheit',
    );
    return '$_temp0, $name. Level $level ist $xpLeft XP vom nächsten entfernt — schließ die Kette ab und lass den Schwung die anderen Bereiche mitziehen.';
  }

  @override
  String dashboardNarrativeHabitsOpen(
    String name,
    int remaining,
    int level,
    int xpLeft,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining offene Gewohnheiten',
      one: '$remaining offene Gewohnheit',
    );
    return '$name hat heute noch $_temp0. Auf Level $level treibt jede konsequente Wiederholung den XP-Zähler an — noch $xpLeft übrig.';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return 'Hol dir den Monat zurück, $name — die Finanzlücke ist gerade dein klarster Gewinn. Noch $xpLeft XP bis Level $nextLevel, und die Werte im Bereich wachsen schnell, sobald der Trend ins Plus dreht.';
  }

  @override
  String dashboardNarrativeMilestones(
    int count,
    String name,
    int xpLeft,
    int level,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meilensteine geschafft',
      one: '$count Meilenstein geschafft',
    );
    return '$_temp0, $name. Halte deine Quest-Kette neben deinen Gewohnheiten in Bewegung — noch $xpLeft XP auf Level $level.';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name ist auf Level $level. Noch $xpLeft XP bis zum nächsten — heute zählt saubere Umsetzung in jedem Bereich. Eins nach dem anderen.';
  }

  @override
  String get dashboardSnapshotTitle => 'Überblick';

  @override
  String get dashboardSnapshotSubtitle =>
      'Ein schneller Blick auf alles, was gerade läuft.';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '$completed/$total heute erledigt';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal erfasst';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '$amount netto diesen Monat';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests aktive Quests',
      one: '$quests aktive Quest',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '$milestones Meilensteine geschafft',
      one: '$milestones Meilenstein geschafft',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '$amount netto';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Quests aktiv',
      one: '$count Quest aktiv',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => 'Alle Gewohnheiten erledigt';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return 'Erledigen: $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '$completed/$total heute erledigt';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute noch $count Gewohnheiten offen',
      one: 'Heute noch $count Gewohnheit offen',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => 'Gewohnheitskette für morgen planen';

  @override
  String get dashboardTaskCompleteRemainingHabits =>
      'Alle restlichen Gewohnheiten erledigen';

  @override
  String get dashboardTaskCalorieTargetReached => 'Kalorienziel erreicht';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'Noch etwa $kcal kcal eintragen';
  }

  @override
  String get dashboardTaskNoFoodYet => 'Heute noch kein Essen eingetragen';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Essenseinträge heute',
      one: '$count Essenseintrag heute',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity =>
      'Erste Aktivität für heute eintragen';

  @override
  String dashboardTaskActivityStreak(int count) {
    return 'Aktivitätsserie: heute $count erfasst';
  }

  @override
  String get dashboardTaskMovementSubtitle =>
      'Bewegung eintragen lässt deine Gesundheits-XP stetig wachsen';

  @override
  String get dashboardTaskLogFirstTransaction =>
      'Erste Buchung des Tages erfassen';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute: $count Buchungen erfasst',
      one: 'Heute: $count Buchung erfasst',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle =>
      'Tägliches Erfassen hält dein Budget genau';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get dashboardTaskStayInSurplus => 'Diesen Monat im Plus bleiben';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return 'Noch $amount bis zur schwarzen Null';
  }

  @override
  String get dashboardTaskCreateQuest => 'Quest für heute erstellen';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return 'Voranbringen: $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Quests',
      one: '$count aktive Quest',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone =>
      'Einen offenen Meilenstein abschließen';

  @override
  String get dashboardTaskAllMilestonesComplete =>
      'Alle Meilensteine geschafft';

  @override
  String get dashboardTaskAddMilestones =>
      'Meilensteine zu deiner Quest hinzufügen';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meilensteine insgesamt geschafft',
      one: '$count Meilenstein insgesamt geschafft',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total Aufgaben erledigt',
      one: '$completed/$total Aufgabe erledigt',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'Bereich öffnen';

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
  String get financeTitle => 'Finanzen';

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
  String financeAlertLockedCategory(String category, int level) {
    return 'Ausgaben für $category gehören zu Level $level — sie können die Ziele dieses Levels bremsen.';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'Finanzpfad · Level $level';
  }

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
  String financeCreditStatus(String status) {
    return 'Kredit — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return 'Ausgaben — $status';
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
  String financeSummaryTitle(String month) {
    return '$month · nicht ausgegeben';
  }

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
  String get financeDeleteTransactionTitle => 'Buchung löschen?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount. Die dafür erhaltenen XP werden ebenfalls entfernt.';
  }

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
  String financeCategoryLockedTooltip(int level) {
    return 'Teil von Level $level';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category ist eine Level-$level-Kategorie';
  }

  @override
  String get financeCapReachedTitle => 'Monatslimit erreicht';

  @override
  String financeLockedCategoryBody(int level) {
    return 'Auf Level $level konzentriert sich der Pfad auf das Nötigste. Du kannst das trotzdem erfassen — es zählt nur gegen die Ziele dieses Levels.';
  }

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
  String get financeOnboardingLabel => 'Finanz-Einrichtung';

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
  String get habitsTodaysMomentum => 'Dein Schwung heute';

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
  String get habitsCompleteForToday => 'Für heute abhaken';

  @override
  String get habitsCompletedToday => 'Heute erledigt ✓';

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
    return 'Lv$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '$count Tag in Folge',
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
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · Ruhetag';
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
  String get healthDailyTargets => 'Tagesziele';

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
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · $protein g Eiweiß';
  }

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
  String get healthFoodFromLibrary => 'Aus Bibliothek';

  @override
  String get healthFoodManual => 'Manuell';

  @override
  String get healthMeal => 'Mahlzeit';

  @override
  String get healthAddToLog => 'Eintragen';

  @override
  String get healthSearchFoods => 'Lebensmittel suchen';

  @override
  String get healthRegionAll => 'Alle';

  @override
  String get healthFoodNoMatches =>
      'Keine Treffer. Wechsle zu „Manuell“, um einen eigenen Eintrag hinzuzufügen.';

  @override
  String get healthFoodPickRequired =>
      'Wähle ein Lebensmittel oder nutze „Manuell“';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · $protein g Eiweiß · $serving';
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
  String get healthRegionGlobal => 'International';

  @override
  String get healthRegionSouthAsian => 'Südasiatisch';

  @override
  String get healthRegionEastAsian => 'Ostasiatisch';

  @override
  String get healthRegionMediterranean => 'Mediterran';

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
  String get categoryFinances => 'Finanzen';

  @override
  String get categoryHealth => 'Gesundheit';

  @override
  String get categoryHabits => 'Gewohnheiten';

  @override
  String get categoryCustom => 'Persönlich';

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
  String get sharedBackToDashboard => 'Zurück zum Dashboard';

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
  String sharedLevelUpBanner(int level) {
    return 'LEVEL UP! Du hast Level $level erreicht.';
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
  String get profileGuest => 'Gast';

  @override
  String get profileXpByCategory => 'XP nach Bereich';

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
  String get questsScreenTitle => 'Persönlich';

  @override
  String get questsEmptyHint =>
      'Noch keine eigenen Quests. Erstelle eine, um XP zu sammeln.';

  @override
  String get questsArchivedHeader => 'Archiviert';

  @override
  String get questsNewQuestButton => 'Neue Quest';

  @override
  String get questsSummaryTitle => 'Gestalte deine eigene Questreihe';

  @override
  String get questsSummaryBody =>
      'Setz dir ein persönliches Ziel, teile jedes Level in Meilensteine auf und steig auf, indem du sie abschließt. Nach fünf Levels ist die Quest geschafft.';

  @override
  String get questsActiveQuestsStat => 'Aktive Quests';

  @override
  String get questsCompletedMilestonesStat => 'Geschaffte Meilensteine';

  @override
  String questsCardStatusCompleted(int level) {
    return 'Abgeschlossen · Level $level';
  }

  @override
  String questsCardStatusProgress(
    int level,
    int maxLevel,
    int completed,
    int total,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total Meilensteine',
      one: '$completed/$total Meilenstein',
    );
    return 'Level $level/$maxLevel · $_temp0';
  }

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
  String get questsNoMilestonesHint =>
      'Für dieses Level gibt es noch keine Meilensteine. Füg oben einen hinzu.';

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
  String get questsRestoreQuestButton => 'Quest wiederherstellen';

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
  String get questsOptionalHint => 'Optional';

  @override
  String get questsSaveChangesButton => 'Änderungen speichern';

  @override
  String get questsCreateQuestButton => 'Quest erstellen';
}
