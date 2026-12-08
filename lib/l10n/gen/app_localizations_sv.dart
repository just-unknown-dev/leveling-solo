// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'Avbryt';

  @override
  String get commonDelete => 'Radera';

  @override
  String get commonSave => 'Spara';

  @override
  String get commonEdit => 'Redigera';

  @override
  String get commonAdd => 'Lägg till';

  @override
  String get commonClose => 'Stäng';

  @override
  String get commonNotNow => 'Inte nu';

  @override
  String get commonAllow => 'Tillåt';

  @override
  String get commonToday => 'Idag';

  @override
  String get commonYesterday => 'Igår';

  @override
  String commonLevel(int level) {
    return 'Nivå $level';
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
    return '$count min';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veckor',
      one: '$count vecka',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => 'Något gick fel. Försök igen.';

  @override
  String get financeKindIncome => 'Inkomst';

  @override
  String get financeKindExpense => 'Utgift';

  @override
  String get financeKindTransfer => 'Sparande';

  @override
  String get financeCategorySalary => 'Lön';

  @override
  String get financeCategoryBusiness => 'Företag';

  @override
  String get financeCategoryInvestment => 'Investering';

  @override
  String get financeCategoryGift => 'Gåva';

  @override
  String get financeCategoryFood => 'Mat';

  @override
  String get financeCategoryHousing => 'Boende';

  @override
  String get financeCategoryTransport => 'Transport';

  @override
  String get financeCategoryBills => 'Räkningar';

  @override
  String get financeCategoryShopping => 'Shopping';

  @override
  String get financeCategoryHealth => 'Hälsa';

  @override
  String get financeCategoryFun => 'Nöje';

  @override
  String get financeCategoryEducation => 'Utbildning';

  @override
  String get financeCategoryOther => 'Övrigt';

  @override
  String get financeCategorySavings => 'Sparande & investeringar';

  @override
  String get financeSettingsTitle => 'Budget & valuta';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category har gått över sitt tak ($spent / $cap).';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category är nära sitt tak ($spent / $cap).';
  }

  @override
  String get financeAlertSpendingAboveIncome =>
      'Du har spenderat mer än du tjänat den här månaden.';

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Logga pengar $days+ dagar i månaden',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return 'Behåll minst $percent % av inkomsten';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return 'Spara minst $amount i månaden';
  }

  @override
  String get financeCriteriaCaps => 'Håll dig inom alla kategoritak';

  @override
  String get financeCriteriaTransfer =>
      'Flytta pengar till sparande eller investeringar';

  @override
  String get financeCriteriaPassiveIncome =>
      'Investeringsinkomster täcker en månads nödvändiga utgifter';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'För att nå nivå $level: $months månader i rad med',
      one: 'För att nå nivå $level: $months månad i rad med',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return 'Din första hela månad räknas — den kontrolleras när $month börjar.';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other:
          '$count/$total godkända månader i rad (senast kontrollerad: $date).',
      one: '$count/$total godkänd månad i rad (senast kontrollerad: $date).',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'Ny ekonominivå! Nu är du på nivå $level.';
  }

  @override
  String financeClaimLevel(int level) {
    return 'Lås upp nivå $level';
  }

  @override
  String get financeBreakdownTitle => 'Vart pengarna går';

  @override
  String get financeAllTags => 'Alla taggar';

  @override
  String get financeNoSpendingThisMonth =>
      'Inga utgifter loggade den här månaden än.';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent %)';
  }

  @override
  String get financeTopSpendingTags => 'Taggar med mest utgifter';

  @override
  String get financeIncomeVsSpending => 'Inkomster mot utgifter';

  @override
  String get financePreviousMonth => 'Föregående månad';

  @override
  String get financeNextMonth => 'Nästa månad';

  @override
  String get financeStatIncome => 'Inkomster';

  @override
  String get financeStatSpent => 'Spenderat';

  @override
  String get financeStatSaved => 'Sparat / investerat';

  @override
  String get financeSpendingBudget => 'Utgiftsbudget';

  @override
  String get financeSavingsGoal => 'Sparmål';

  @override
  String get financeBackToThisMonth => 'Tillbaka till denna månad';

  @override
  String get financeNoTransactions => 'Inga transaktioner loggade än.';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'Inga transaktioner hittades för taggen ”$tag”.';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'Kunde inte hitta en valuta för enhetens region. Välj en nedan.';

  @override
  String financeCurrencySetFromRegion(String code) {
    return 'Valutan är satt till $code utifrån enhetens region.';
  }

  @override
  String get financeMonthlySpendingBudget => 'Månatlig utgiftsbudget';

  @override
  String get financeMonthlySavingsGoal => 'Månatligt sparmål';

  @override
  String get financeSavingsAboveBudgetWarning =>
      'Ditt sparmål är högre än din utgiftsbudget — dubbelkolla båda.';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return 'Valuta · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      'Byter du valuta ändras bara etiketterna på målen — tidigare transaktioner behåller valutan de loggades i.';

  @override
  String get financeUseDeviceRegion => 'Använd enhetens region';

  @override
  String get financeAddTransactionTitle => 'Lägg till transaktion';

  @override
  String get financeTransferExplainer =>
      'Pengar som flyttas till sparande, insättningar eller investeringar. Det är ingen utgift — det räknas till det du behåller.';

  @override
  String get financeAmountLabel => 'Belopp';

  @override
  String get financeAmountWholeError => 'Ange ett helt belopp';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Ange ett belopp med högst $digits decimaler',
      one: 'Ange ett belopp med högst $digits decimal',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => 'Ange ett belopp större än noll';

  @override
  String get financeCategoryLabel => 'Kategori';

  @override
  String get financeSubcategoryLabel => 'Underkategori';

  @override
  String get financePopularTags => 'Populära taggar';

  @override
  String get financeCustomTagLabel => 'Egen tagg';

  @override
  String get financeCustomTagHint => 't.ex. teamlunch';

  @override
  String get financeNoteLabel => 'Anteckning (valfritt)';

  @override
  String get financeNoteHint => 't.ex. Lunch med teamet';

  @override
  String get financeAddIncome => 'Lägg till inkomst';

  @override
  String get financeAddExpense => 'Lägg till utgift';

  @override
  String get financeAddSavings => 'Lägg till sparande';

  @override
  String get financeCapReachedTitle => 'Månadstaket är nått';

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '$category har ett månadstak på $cap på nivå $level, och den här posten går över det. Att hålla sig inom taken är en del av att nå nästa nivå.';
  }

  @override
  String get financeCapReview => 'Ändra';

  @override
  String get financeCapLogAnyway => 'Logga ändå';

  @override
  String get financeEnterValidAmount => 'Ange ett giltigt belopp';

  @override
  String get financeOnboardingHeadline =>
      'Sätt din utgångspunkt på 60 sekunder';

  @override
  String get financeOnboardingIntro =>
      'Din startnivå väger in din månadsinkomst (60 %) och ditt banksaldo (40 %), justerat för vad pengar räcker till där du bor. Den avgör bara var du börjar — varje nivå efter det förtjänar du genom dina loggade månader.';

  @override
  String get financeOnboardingCurrencyChanged =>
      'Valutan har ändrats. Ange inkomst och saldo igen för att uppdatera din rekommenderade startnivå.';

  @override
  String get financeChooseCurrency => 'Välj din valuta';

  @override
  String get financeMonthlyIncome => 'Månadsinkomst';

  @override
  String get financeMonthlyIncomeHint => 't.ex. 35 000';

  @override
  String get financeBankBalance => 'Nuvarande banksaldo';

  @override
  String get financeBankBalanceHint => 't.ex. 120 000';

  @override
  String get financeOnboardingStart => 'Starta min ekonomiresa';

  @override
  String get financeOnboardingSkip => 'Hoppa över (börja på nivå 1)';

  @override
  String get financeOnboardingNextLevelsNote =>
      'Nästa nivåer förtjänar du genom dina loggade månader: loggning, sparkvot och att hålla dig inom taken.';

  @override
  String get habitsScreenTitle => 'Vanor';

  @override
  String get habitsNewHabitButton => 'Ny vana';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done av $total vanor för idag klara',
      one: '$done av $total vana för idag klar',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle =>
      'Börja med en vana som är för lätt för att misslyckas med';

  @override
  String get habitsEmptyBody =>
      'Skala ner den till under 2 minuter. Regelbundenhet slår intensitet.';

  @override
  String get habitsDetailTitle => 'Vana';

  @override
  String get habitsNotFound => 'Vanan hittades inte';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'Nivå $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Aktuell svit (veckor)',
      'other': 'Aktuell svit (dagar)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Längsta svit (veckor)',
      'other': 'Längsta svit (dagar)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'Nivåframsteg';

  @override
  String get habitsMaxLevelNote => 'Maxnivå — skydda sviten.';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '$count dag',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veckor',
      one: '$count vecka',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack => 'Ny nivå! En ny utmaning är upplåst.';

  @override
  String habitsLevelUpButton(int level) {
    return 'Gå upp till Nv $level';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'Missad två gånger — gå ner till Nv $level';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Gå ner till Nv $level';
  }

  @override
  String get habitsIfThenTitle => 'Om-då-plan';

  @override
  String get habitsCompleteForToday => 'Bocka av för idag';

  @override
  String get habitsCompletedToday => 'Klar idag';

  @override
  String get habitsArchiveHabit => 'Arkivera vana';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'Gå ner till nivå $level?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      'En mindre vana som du håller slår en stor som du hoppar över. Nivåframstegen börjar om, men XP du har tjänat behåller du.';

  @override
  String get habitsDropLevelConfirm => 'Gå ner en nivå';

  @override
  String get habitsLevelPathTitle => 'Nivåtrappan';

  @override
  String get habitsEditorTitleNew => 'Ny vana';

  @override
  String get habitsEditorTitleEdit => 'Redigera vana';

  @override
  String get habitsNameLabel => 'Vanans namn';

  @override
  String get habitsNameHint => 't.ex. 1 armhävning efter uppvaknandet';

  @override
  String get habitsNameRequired => 'Ge den ett namn';

  @override
  String get habitsCategoryLabel => 'Kategori';

  @override
  String get habitsScheduleLabel => 'Schema';

  @override
  String get habitsScheduleDaily => 'Dagligen';

  @override
  String get habitsSchedulePerWeek => 'Per vecka';

  @override
  String get habitsScheduleWeekdays => 'Veckodagar';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times× i veckan',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne =>
      'Varje vana börjar på nivå 1 — gå upp i nivå genom att hålla fast vid den.';

  @override
  String get habitsTargetMinutesLabel => 'Mål i minuter';

  @override
  String get habitsAnchorLabel => 'Ankare (vanestapling)';

  @override
  String get habitsAnchorHint => 'Efter att jag har hällt upp morgonkaffet…';

  @override
  String get habitsIfThenLabel => 'Om-då-reservplan';

  @override
  String get habitsIfThenHint =>
      'Om jag är ute och reser, då gör jag 10 knäböj.';

  @override
  String get habitsAddReminder => 'Lägg till en påminnelse';

  @override
  String habitsReminderAt(String time) {
    return 'Påminnelse kl. $time';
  }

  @override
  String get habitsSaveChanges => 'Spara ändringar';

  @override
  String get habitsCreateHabit => 'Skapa vana';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Nv $level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagars svit',
      one: '$count dags svit',
      zero: 'Ingen svit än',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veckors svit',
      one: '$count veckas svit',
      zero: 'Ingen svit än',
    );
    return '$_temp0';
  }

  @override
  String get habitsReadyToLevelUp => 'Redo för nästa nivå';

  @override
  String get habitsNudgeMissedTwice =>
      'Missad två gånger — gå ner en nivå i stället för att ge upp.';

  @override
  String get habitsNudgeMissedOnce =>
      'Missad en gång — missa aldrig två gånger.';

  @override
  String get habitsHistoryTitle => 'Historik';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done genomföranden de senaste $weeks veckorna',
      one: '$done genomförande de senaste $weeks veckorna',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => 'Klar';

  @override
  String get habitsLegendNotDone => 'Ej klar';

  @override
  String get habitsLegendRestDay => 'Vilodag';

  @override
  String get habitsScheduleEveryDay => 'Varje dag';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Klara $times× i veckan i $periods veckor i rad. En miss förlåts; två i rad nollställer framstegen.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Genomför $periods schemalagda dagar i rad. En miss förlåts; två i rad nollställer framstegen.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Gör den $periods dagar i rad. En miss förlåts; två i rad nollställer framstegen.',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'Träning';

  @override
  String get habitsCategoryLearning => 'Fokus & lärande';

  @override
  String get habitsCategoryMindfulness => 'Medveten närvaro';

  @override
  String get habitsCategoryOrganization => 'Ordning & reda';

  @override
  String get habitsLevel1Title => 'Mikrovanor';

  @override
  String get habitsLevel1Goal =>
      'Bygg identiteten utan att förlita dig på viljestyrka. Under 2 minuter.';

  @override
  String get habitsLevel1Activity =>
      'Skala ner vanan till absolut minimum — 1 armhävning, 1 sida, 3 andetag, plocka undan 1 sak.';

  @override
  String get habitsLevel2Title => 'Ankra & stapla';

  @override
  String get habitsLevel2Goal =>
      'Koppla en vana på 5-10 minuter till en befintlig, automatisk rutin.';

  @override
  String get habitsLevel2Activity =>
      'Använd vanestapling: ”Efter att jag [ankare] gör jag [ny vana].” 5-10 minuter.';

  @override
  String get habitsLevel3Title => 'Djupt fokusblock';

  @override
  String get habitsLevel3Goal =>
      'Utöka till ett meningsfullt, distraktionsfritt block på 20-30 minuter.';

  @override
  String get habitsLevel3Activity =>
      'Skydda ett tidsatt block på 20-30 minuter och stäng av notiserna innan klockan startar.';

  @override
  String get habitsLevel4Title => 'Bossfighten';

  @override
  String get habitsLevel4Goal =>
      'Skala upp till full kapacitet med uppföljning och en om-då-reservplan.';

  @override
  String get habitsLevel4Activity =>
      'Kör ett helt pass på 45-60 minuter. Lägg till en ”om-då”-plan så att vanan överlever kaos.';

  @override
  String get habitsReminderTitle => 'Håll sviten vid liv 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'Ta bort påminnelse';

  @override
  String get healthTitle => 'Hälsa';

  @override
  String get healthTodaysNutrition => 'Dagens näring';

  @override
  String get healthCalories => 'Kalorier';

  @override
  String get healthProtein => 'Protein';

  @override
  String get healthCarbs => 'Kolhydrater';

  @override
  String get healthFat => 'Fett';

  @override
  String get healthAddFood => 'Lägg till mat';

  @override
  String get healthNoFoodToday => 'Ingen mat loggad idag än.';

  @override
  String healthActivityCardTitle(int level) {
    return 'Aktivitet · Nivå $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count denna vecka',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target godkända dagar · $rule',
      one: '$progress / $target godkänd dag · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return 'Ny aktivitetsnivå! Nu är du på nivå $level.';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'Gå upp till nivå $level';
  }

  @override
  String get healthLogActivity => 'Logga aktivitet';

  @override
  String get healthNoActivity => 'Inga aktivitetspass loggade än.';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes min · $intensity · $dateString';
  }

  @override
  String get healthFoodName => 'Matens namn';

  @override
  String get healthFoodNameHint => 't.ex. Bowl med grillad kyckling';

  @override
  String get healthFoodNameRequired => 'Ge den ett namn';

  @override
  String get healthProteinGrams => 'Protein (g)';

  @override
  String get healthCarbsGrams => 'Kolhydrater (g)';

  @override
  String get healthFatGrams => 'Fett (g)';

  @override
  String get healthActivity => 'Aktivitet';

  @override
  String get healthActivityLabelOptional => 'Namn (valfritt)';

  @override
  String get healthActivityLabelHint => 't.ex. Morgonrundan i parken';

  @override
  String get healthDuration => 'Längd';

  @override
  String get healthSessionQualifies =>
      'Räknas mot dina framsteg på aktivitetsnivån.';

  @override
  String healthSessionTip(int minutes) {
    return 'Tips: $minutes+ minuter räknas mot nivåframstegen.';
  }

  @override
  String get healthIntensity => 'Intensitet';

  @override
  String get healthNotesOptional => 'Anteckningar (valfritt)';

  @override
  String get healthLogSession => 'Logga pass';

  @override
  String get healthDailyCalories => 'Dagliga kalorier';

  @override
  String get healthDailyProtein => 'Dagligt protein';

  @override
  String get healthSaveTargets => 'Spara mål';

  @override
  String get healthMealBreakfast => 'Frukost';

  @override
  String get healthMealLunch => 'Lunch';

  @override
  String get healthMealDinner => 'Middag';

  @override
  String get healthMealSnack => 'Mellanmål';

  @override
  String get healthActivityTypeWalking => 'Promenad';

  @override
  String get healthActivityTypeRunning => 'Löpning';

  @override
  String get healthActivityTypeCycling => 'Cykling';

  @override
  String get healthActivityTypeSwimming => 'Simning';

  @override
  String get healthActivityTypeStrength => 'Styrka';

  @override
  String get healthActivityTypeMobility => 'Rörlighet';

  @override
  String get healthActivityTypeSports => 'Sport';

  @override
  String get healthActivityTypeOther => 'Annat';

  @override
  String get healthIntensityLight => 'Lätt';

  @override
  String get healthIntensityModerate => 'Måttlig';

  @override
  String get healthIntensityVigorous => 'Hård';

  @override
  String get healthActivityLevel1Title => 'Grund & vanebygge';

  @override
  String get healthActivityLevel1Focus =>
      'Bryt stillasittandet: 10-15 min promenad varje dag, korta rörelsepauser och rörelse inbyggd i vardagen.';

  @override
  String get healthActivityLevel1Rule =>
      'Rör på dig 7 godkända dagar och gå sedan upp en nivå.';

  @override
  String get healthActivityLevel2Title => 'Bygg en aerob grund';

  @override
  String get healthActivityLevel2Focus =>
      'Rask promenad 20-30 min, 4-5 dagar/vecka; lägg till skonsam simning eller cykling.';

  @override
  String get healthActivityLevel2Rule =>
      'Håll den aeroba grunden i 14 godkända dagar.';

  @override
  String get healthActivityLevel3Title => 'Funktionell styrka';

  @override
  String get healthActivityLevel3Focus =>
      'Kroppsviktscirkel 2-3 dagar/vecka: knäböj, armhävningar mot upphöjning, höftlyft, plankan.';

  @override
  String get healthActivityLevel3Rule =>
      'Håll mixen av kondition + styrka i 20 godkända dagar.';

  @override
  String get healthActivityLevel4Title => 'Zonen för optimal hälsa';

  @override
  String get healthActivityLevel4Focus =>
      '150 min måttlig kondition/vecka + 2 styrkepass för hela kroppen.';

  @override
  String get healthActivityLevel4Rule =>
      'Optimeringen pågår hela tiden — skydda rutinen.';

  @override
  String get appDataResetNotice =>
      'Data på den här enheten kunde inte läsas och har därför återställts. Om du använder ett konto återställs dina framsteg från din säkerhetskopia.';

  @override
  String get appSaveFailedNotice =>
      'Dina senaste ändringar kunde inte sparas på den här enheten. Kontrollera att det finns ledigt lagringsutrymme.';

  @override
  String get appStartingUp => 'Startar...';

  @override
  String get appStartupFailed => 'Starten misslyckades';

  @override
  String get appUnknownError => 'Okänt fel';

  @override
  String get appHabitNotFound => 'Vanan hittades inte.';

  @override
  String get appQuestNotFound => 'Uppdraget hittades inte.';

  @override
  String get categoryFinances => 'Ekonomi';

  @override
  String get categoryHealth => 'Hälsa';

  @override
  String get categoryHabits => 'Vanor';

  @override
  String get categoryCustom => 'Uppdrag';

  @override
  String get categoryFinancesTagline => 'Från stabilitet till välstånd';

  @override
  String get categoryHealthTagline => 'Mat & fysisk aktivitet';

  @override
  String get categoryHabitsTagline => 'Bygg identitet, besegra motståndet';

  @override
  String get categoryCustomTagline => 'Dina egna uppdrag';

  @override
  String get rankAwakened => 'Uppvaknad';

  @override
  String get rankSeeker => 'Sökare';

  @override
  String get rankAdept => 'Invigd';

  @override
  String get rankVeteran => 'Veteran';

  @override
  String get rankElite => 'Elit';

  @override
  String get rankSovereign => 'Härskare';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letter-rang · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return '$letter-rang på nivå $level';
  }

  @override
  String get sharedNotFoundTitle => 'Hittades inte';

  @override
  String get sharedPageNotFound => 'Den här sidan finns inte.';

  @override
  String get sharedLevelRingLabel => 'NIVÅ';

  @override
  String sharedXpProgress(int current, int total) {
    return '$current/$total XP';
  }

  @override
  String sharedValueOfTarget(String value, String target) {
    return '$value / $target';
  }

  @override
  String get notifyAllowRemindersTitle => 'Tillåta påminnelser?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName skickar bara de påminnelser du ställer in, vid den tid du väljer. Inget annat.';
  }

  @override
  String get notifyPermissionDenied =>
      'Notiser är avstängda. Du kan slå på dem i systeminställningarna.';

  @override
  String get notifyChannelHabitsName => 'Vanepåminnelser';

  @override
  String get notifyChannelHabitsDescription =>
      'Små knuffar som håller din svit vid liv';

  @override
  String get authNeedsConnection =>
      'Konton kräver internetanslutning. Försök igen senare.';

  @override
  String get authGoogleFailed =>
      'Inloggningen med Google misslyckades. Försök igen.';

  @override
  String get authInvalidEmail => 'Den e-postadressen ser ogiltig ut.';

  @override
  String get authWrongCredentials => 'Fel e-postadress eller lösenord.';

  @override
  String get authEmailInUse =>
      'Det finns redan ett konto med den e-postadressen.';

  @override
  String get authWeakPassword => 'Använd ett lösenord med minst 6 tecken.';

  @override
  String get authRecentLogin => 'Logga in igen för att fortsätta.';

  @override
  String get authNetworkFailed =>
      'Ingen anslutning. Försök igen när du är online.';

  @override
  String get authTooManyRequests =>
      'För många försök. Vänta en stund och försök igen.';

  @override
  String get authFailed => 'Inloggningen misslyckades.';

  @override
  String get authLocalHero => 'Lokal hjälte';

  @override
  String get authGuestHero => 'Gästhjälte';

  @override
  String get authIntro =>
      'Logga in för att säkerhetskopiera dina framsteg och använda dem på alla dina enheter. Allt du har loggat som gäst finns kvar.';

  @override
  String get authContinueWithGoogle => 'Fortsätt med Google';

  @override
  String get authEmailLabel => 'E-post';

  @override
  String get authPasswordLabel => 'Lösenord';

  @override
  String get authPleaseWait => 'Vänta…';

  @override
  String get authCreateAccount => 'Skapa konto';

  @override
  String get authSignIn => 'Logga in';

  @override
  String get authHaveAccount => 'Jag har redan ett konto';

  @override
  String get authCreateNewAccount => 'Skapa ett nytt konto';

  @override
  String get authAccountsUnavailable =>
      'Konton är inte tillgängliga just nu. Du kan fortsätta använda appen — dina framsteg sparas på den här enheten.';

  @override
  String get authContinueAsGuest => 'Fortsätt som gäst';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileDefaultName => 'Hjälte';

  @override
  String get profileAccountSubtitleSignedIn =>
      'Säkerhetskopiering, utloggning, radera konto';

  @override
  String get profileAccountSubtitleGuest =>
      'Logga in för att säkerhetskopiera dina framsteg';

  @override
  String get accountTitle => 'Konto & synk';

  @override
  String get accountDeleteTitle => 'Radera konto';

  @override
  String get accountSignInOrCreate => 'Logga in eller skapa ett konto';

  @override
  String get accountSignOut => 'Logga ut';

  @override
  String get accountSignOutConfirmTitle => 'Logga ut?';

  @override
  String get accountSignOutConfirmBody =>
      'Dina framsteg finns kvar i ditt konto. Den här enheten rensas och startar en ny gästsession.';

  @override
  String get accountSignedOut => 'Utloggad.';

  @override
  String get accountSignedIn => 'Inloggad';

  @override
  String get accountBackedUpToAccount =>
      'Dina framsteg säkerhetskopieras till ditt konto.';

  @override
  String get accountGuest => 'Gäst';

  @override
  String get accountGuestCloudBody =>
      'Framstegen säkerhetskopieras till den här gästsessionen. Logga in för att behålla dem om du installerar om appen eller byter enhet.';

  @override
  String get accountGuestLocalTitle => 'Gäst (bara den här enheten)';

  @override
  String get accountGuestLocalBody => 'Framstegen sparas på den här enheten.';

  @override
  String get accountSyncOff =>
      'Synk är av — framstegen sparas på den här enheten.';

  @override
  String get accountSyncOffline =>
      'Offline — ändringarna laddas upp när du är ansluten igen.';

  @override
  String get accountSyncing => 'Synkar…';

  @override
  String get accountUpToDate => 'Allt är synkat.';

  @override
  String accountUpToDateAt(String time) {
    return 'Synkat · $time';
  }

  @override
  String get accountSyncError =>
      'Vissa ändringar har inte laddats upp än — försöker igen automatiskt.';

  @override
  String get accountSyncNow => 'Synka nu';

  @override
  String get accountDeleteConfirmTitle => 'Radera konto och data?';

  @override
  String get accountDeleteConfirmBody =>
      'Detta raderar permanent ditt konto och allt du har loggat — vanor, hälsa, ekonomi, uppdrag och XP — från molnet och den här enheten. Det går inte att ångra.';

  @override
  String get accountDeleteGoogleReauth =>
      'Du behöver logga in med Google igen för att bekräfta.';

  @override
  String get accountConfirmPassword => 'Bekräfta ditt lösenord';

  @override
  String get accountDeleteForever => 'Radera för alltid';

  @override
  String get accountDeleted => 'Ditt konto och dina data har raderats.';

  @override
  String get accountDeleteFailed => 'Raderingen misslyckades. Försök igen.';

  @override
  String get accountDeleteDescription =>
      'Tar bort ditt konto och all data du har loggat, från molnet och den här enheten.';

  @override
  String get accountDeleteButton => 'Radera konto och data';

  @override
  String get privacyTitle => 'Integritetspolicy';

  @override
  String get questsScreenTitle => 'Uppdrag';

  @override
  String get questsArchivedHeader => 'Arkiverade';

  @override
  String get questsNewQuestButton => 'Nytt uppdrag';

  @override
  String get questsDetailTitle => 'Uppdragsdetaljer';

  @override
  String get questsNotFound => 'Uppdraget hittades inte';

  @override
  String get questsDeleteDialogTitle => 'Radera uppdrag?';

  @override
  String questsDeleteDialogBody(String title) {
    return 'Detta tar bort ”$title”, alla dess delmål och den XP de har gett.';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'Uppdraget gick upp i nivå! Nivå $level — lägg till dess delmål.';
  }

  @override
  String get questsCompleteToast => 'Uppdraget slutfört! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'Delmål för nivå $level';
  }

  @override
  String get questsAddMilestoneLabel => 'Lägg till delmål';

  @override
  String get questsEarlierLevelsHeader => 'Tidigare nivåer';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Nv $level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Uppdraget slutfördes $dateString.';
  }

  @override
  String get questsFinalLevelRequirement =>
      'Sista nivån: klara alla delmål för att slutföra uppdraget.';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'Klara alla delmål på nivå $level för att nå nivå $nextLevel.';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'Nivå $level av $maxLevel';
  }

  @override
  String get questsCompletedButton => 'Slutfört';

  @override
  String get questsCompleteQuestButton => 'Slutför uppdrag';

  @override
  String get questsLevelUpButton => 'Gå upp i nivå';

  @override
  String get questsArchiveQuestButton => 'Arkivera uppdrag';

  @override
  String get questsDeleteQuestButton => 'Radera uppdrag';

  @override
  String get questsRenameMilestoneTitle => 'Byt namn på delmål';

  @override
  String get questsMilestoneTitleLabel => 'Delmålets namn';

  @override
  String get questsEditorEditTitle => 'Redigera uppdrag';

  @override
  String get questsEditorNewTitle => 'Nytt uppdrag';

  @override
  String get questsTitleLabel => 'Uppdragets namn';

  @override
  String get questsTitleHint => 't.ex. Lär mig gitarrsolon';

  @override
  String get questsTitleRequired => 'Ge uppdraget ett namn';

  @override
  String get questsDescriptionLabel => 'Beskrivning';

  @override
  String get questsDescriptionHint => 'Hur ser framgång ut?';

  @override
  String get questsEditorMilestonesHelp =>
      'Klara alla för att nå nivå 2. Nästa nivås delmål lägger du till när du kommer dit.';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'Delmål $number';
  }

  @override
  String get questsSaveChangesButton => 'Spara ändringar';

  @override
  String get questsCreateQuestButton => 'Skapa uppdrag';

  @override
  String get navToday => 'Idag';

  @override
  String get navHabits => 'Vanor';

  @override
  String get navHealth => 'Hälsa';

  @override
  String get navMoney => 'Ekonomi';

  @override
  String get navQuests => 'Uppdrag';

  @override
  String get undoAction => 'Ångra';

  @override
  String appRankGemLabel(String letter) {
    return '$letter-rang';
  }

  @override
  String get appBackToToday => 'Tillbaka till Idag';

  @override
  String get habitsDisciplineLabel => 'Disciplin';

  @override
  String habitsTodayDone(int done, int total) {
    return '$done av $total klara';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return 'Bocka av $name';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, klar idag';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gjord $count gånger denna vecka',
      one: 'gjord $count gång denna vecka',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '$name klar för idag';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '$name arkiverades';
  }

  @override
  String get habitsMoreOptions => 'Fler alternativ';

  @override
  String get habitsFewerTimesPerWeek => 'Färre gånger i veckan';

  @override
  String get habitsMoreTimesPerWeek => 'Fler gånger i veckan';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsSubtitle => 'Tema, ljud och följeslagare';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Auto';

  @override
  String get settingsThemeNight => 'Natt';

  @override
  String get settingsThemeDay => 'Dag';

  @override
  String get settingsThemeHint =>
      'Auto följer enhetens ljusa eller mörka läge.';

  @override
  String get settingsFeedback => 'Ljud & vibration';

  @override
  String get settingsSound => 'Ljudeffekter';

  @override
  String get settingsSoundHint => 'Mjuka ljud när du blir klar med något.';

  @override
  String get settingsSoundWebNote => 'Ljud finns inte på webben än';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsHapticsHint =>
      'Mjuka vibrationer vid tryck och belöningar.';

  @override
  String get settingsCompanion => 'Följeslagare';

  @override
  String settingsCompanionShow(String name) {
    return 'Visa $name';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$name lämnar en kort, vänlig rad på vissa skärmar.';
  }

  @override
  String get settingsPipName => 'Följeslagarens namn';

  @override
  String get settingsPipNameHelper => 'Sparas när du har skrivit klart.';

  @override
  String settingsPipNameSaved(String name) {
    return '$name får det bli.';
  }

  @override
  String get settingsAccountSection => 'Konto och integritet';

  @override
  String get profileStatus => 'Status';

  @override
  String get profileLevelLabel => 'Nivå';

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

    return '$xpString XP till nivå $level';
  }

  @override
  String get profileXpByArea => 'XP per område';

  @override
  String get profileBadges => 'Märken';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned av $total';
  }

  @override
  String get profileBadgesSeeAll => 'Visa alla';

  @override
  String get profileBadgesEmpty =>
      'Ditt första märke är bara ett litet steg bort.';

  @override
  String get profileShop => 'Butik';

  @override
  String get profileShopSubtitle =>
      'Spendera ljuskorn på godsaker till din följeslagare';

  @override
  String get achTitle => 'Bedrifter';

  @override
  String achEarnedCount(int earned, int total) {
    return '$earned av $total upplåsta';
  }

  @override
  String get achTitleHint =>
      'Vissa märken har en titel. Tryck på ett du har låst upp för att bära den.';

  @override
  String achCurrentTitle(String title) {
    return 'Din titel: $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Upplåst $dateString';
  }

  @override
  String get achLocked => 'Låst';

  @override
  String achUnlocksTitle(String title) {
    return 'Titel: $title';
  }

  @override
  String get achWearing => 'Din titel';

  @override
  String get achUseTitle => 'Använd som titel';

  @override
  String get achRemoveTitle => 'Ta bort titel';

  @override
  String achTitleSet(String title) {
    return 'Nu är du $title.';
  }

  @override
  String get achTitleCleared => 'Titeln är borttagen.';

  @override
  String get achTierBronze => 'Brons';

  @override
  String get achTierSilver => 'Silver';

  @override
  String get achTierGold => 'Guld';

  @override
  String get achTierPlatinum => 'Platina';

  @override
  String get achFirstHabitName => 'Första steget';

  @override
  String get achStreak7Name => 'Trägen';

  @override
  String get achStreak30Name => 'Obruten';

  @override
  String get achMeals50Name => 'Matglad';

  @override
  String get achMoves25Name => 'I rörelse';

  @override
  String get achSpends100Name => 'Bokhållare';

  @override
  String get achMilestones10Name => 'Delmålsmästare';

  @override
  String get achQuestCompleteName => 'Uppdrag slutfört';

  @override
  String achRankName(String letter) {
    return '$letter-rang';
  }

  @override
  String get achFirstBossName => 'Bossen fälld';

  @override
  String get achBossHunterName => 'Bossjägare';

  @override
  String get achFirstPlayName => 'Lekstund';

  @override
  String get achFirstPurchaseName => 'Första skatten';

  @override
  String get achFullyGrownName => 'Fullvuxen';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Klara $count vanor.',
      one: 'Klara en vana för första gången.',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'Nå en svit på $count i valfri vana.';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Logga $count måltider.',
      one: 'Logga en måltid.',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Logga $count aktiviteter som ger XP.',
      one: 'Logga en aktivitet som ger XP.',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Logga $count transaktioner.',
      one: 'Logga en transaktion.',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Klara $count delmål i uppdrag.',
      one: 'Klara ett delmål i ett uppdrag.',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slutför $count uppdrag.',
      one: 'Slutför ett uppdrag.',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'Nå nivå $level.';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Besegra $count veckobossar.',
      one: 'Besegra en veckoboss.',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spela klart $count belönade rundor i gläntan.',
      one: 'Spela klart en belönad runda i gläntan.',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Köp $count saker i butiken.',
      one: 'Köp något i butiken.',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return 'Hjälp din följeslagare att växa hela vägen: nå nivå $level.';
  }

  @override
  String get achTitleSteady => 'Den trägna';

  @override
  String get achTitleUnbroken => 'Den obrutna';

  @override
  String get achTitlePathfinder => 'Stigfinnare';

  @override
  String get achTitleBossbreaker => 'Bosskrossare';

  @override
  String get achTitleBossHunter => 'Bossjägare';

  @override
  String get achTitleGroveKeeper => 'Gläntans väktare';

  @override
  String get authOr => 'eller';

  @override
  String get authShowPassword => 'Visa lösenord';

  @override
  String get authHidePassword => 'Dölj lösenord';

  @override
  String get authGuestNote => 'Du kan logga in när som helst från din profil.';

  @override
  String get accountStatus => 'Konto';

  @override
  String get accountSync => 'Synk';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal kvar';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal över';
  }

  @override
  String get healthMealsToday => 'Dagens måltider';

  @override
  String get healthRecentSessions => 'Senaste passen';

  @override
  String healthDeleteTooltip(String name) {
    return 'Radera $name';
  }

  @override
  String healthEntryRemoved(String name) {
    return '$name togs bort';
  }

  @override
  String get healthRecentFoods => 'Senaste';

  @override
  String healthStepDown(String amount) {
    return 'Minska med $amount';
  }

  @override
  String healthStepUp(String amount) {
    return 'Öka med $amount';
  }

  @override
  String get questsHudLabel => 'Uppdragskedja';

  @override
  String get questsPipIntro =>
      'Uppdrag är stora mål uppdelade i små steg. Välj ett att börja med, eller skapa ditt eget.';

  @override
  String get questsStartWithHeader => 'Börja med';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steg',
      one: '$steps steg',
    );
    return '$levels nivåer · börjar med $_temp0';
  }

  @override
  String get questsTemplateRunTitle => 'Spring 10 km';

  @override
  String get questsTemplateRunStep1 => 'Spring 2 km utan att stanna';

  @override
  String get questsTemplateRunStep2 => 'Spring tre gånger på en vecka';

  @override
  String get questsTemplateRunStep3 => 'Välj ett datum för ditt 10 km-lopp';

  @override
  String get questsTemplateReadTitle => 'Läs 12 böcker i år';

  @override
  String get questsTemplateReadStep1 => 'Välj din första bok';

  @override
  String get questsTemplateReadStep2 => 'Läs 20 sidor om dagen i en vecka';

  @override
  String get questsTemplateReadStep3 => 'Läs ut din första bok';

  @override
  String get questsTemplateFundTitle => 'Bygg en buffert för 3 månader';

  @override
  String get questsTemplateFundStep1 =>
      'Räkna ihop en månads nödvändiga utgifter';

  @override
  String get questsTemplateFundStep2 => 'Öppna ett separat sparkonto';

  @override
  String get questsTemplateFundStep3 =>
      'Ställ in en automatisk månadsöverföring';

  @override
  String get questsCreateOwnButton => 'Skapa ett eget uppdrag';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Nv $level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total delmål',
      one: '$done/$total delmål',
      zero: 'Inga delmål än',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => 'Slutfört';

  @override
  String get questsCardReadyToLevelUp => 'Redo för nästa nivå';

  @override
  String get questsCardReadyToComplete => 'Redo att slutföras';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done av $total delmål klara',
      one: '$done av $total delmål klart',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'Nivå';

  @override
  String get questsQuestMenuTooltip => 'Uppdragsalternativ';

  @override
  String get questsMilestoneMenuTooltip => 'Delmålsalternativ';

  @override
  String get questsUnarchiveQuestButton => 'Återställ uppdrag';

  @override
  String get questsArchivedToast => 'Uppdraget arkiverades';

  @override
  String get questsDeletedToast => 'Uppdraget raderades';

  @override
  String get questsMilestoneDeletedToast => 'Delmålet raderades';

  @override
  String get questsArchivedNote =>
      'Det här uppdraget är arkiverat. Återställ det för att fortsätta.';

  @override
  String get questsNoMilestonesYet => 'Inga delmål för den här nivån än.';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'Högst $max delmål per nivå.';
  }

  @override
  String get questsRenameMilestoneAction => 'Byt namn';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'Ta bort delmål $number';
  }

  @override
  String get questsMilestoneRequired => 'Lägg till minst ett delmål';

  @override
  String get financeMoneyPathLabel => 'Ekonomiresa';

  @override
  String get financeTipsLabel => 'Råd';

  @override
  String get financeLevelGuideTitle => 'Kort, lån och vardagsutgifter';

  @override
  String financeCardsLoansStatus(String status) {
    return 'Kort & lån · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return 'Vardagsutgifter · $status';
  }

  @override
  String get financeNotSpentLabel => 'Ej spenderat';

  @override
  String get financeTransactionsTitle => 'Transaktioner';

  @override
  String financeTransactionDeleted(String label) {
    return '$label raderades';
  }

  @override
  String get financeDateLabel => 'Datum';

  @override
  String get financeDateEarlier => 'Tidigare';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Logga upp till $days dagar bakåt',
      one: 'Logga upp till $days dag bakåt',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'Taggar & anteckning';

  @override
  String get financeBaselineTitle => 'Sätt din utgångspunkt';

  @override
  String get financeBaselineBody =>
      'Lägg till din månadsinkomst och ditt banksaldo för att hitta din startnivå. Det tar en minut.';

  @override
  String get financeBaselineAction => 'Kom igång';

  @override
  String get financeOnboardingPrivacy =>
      'Dina siffror stannar på din enhet och i din privata säkerhetskopia.';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return 'Startmål: spendera högst $budget och spara $savings i månaden. Du kan ändra dem när som helst.';
  }

  @override
  String get bossNameSnoozeSlime => 'Slummerslemmet';

  @override
  String get bossNameDoomscrollWisp => 'Scrollspöket';

  @override
  String get bossNameClutterGolem => 'Bråtebjässen';

  @override
  String get bossNameImpulseImp => 'Impulstrollet';

  @override
  String get bossFlavourSnoozeSlime =>
      'Det älskar snoozeknappen lite för mycket.';

  @override
  String get bossFlavourDoomscrollWisp =>
      'Det lyser starkare för varje ”bara en scroll till”.';

  @override
  String get bossFlavourClutterGolem =>
      'En vänlig hög med saker som aldrig blev undanplockade.';

  @override
  String get bossFlavourImpulseImp =>
      'Det roffar åt sig mynt till saker du inte behövde.';

  @override
  String get bossSpriteSnoozeSlime =>
      'Slummerslemmet, en sömnig slemklump i nattmössa';

  @override
  String get bossSpriteDoomscrollWisp =>
      'Scrollspöket, ett litet irrbloss som lyses upp av en mobil';

  @override
  String get bossSpriteClutterGolem =>
      'Bråtebjässen, en vänlig hög av lådor och böcker';

  @override
  String get bossSpriteImpulseImp =>
      'Impulstrollet, ett litet troll som kramar ett mynt';

  @override
  String get bossScreenLabel => 'Veckans boss';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar kvar',
      one: 'Sista dagen',
    );
    return '$_temp0';
  }

  @override
  String get bossHpLabel => 'HP';

  @override
  String bossHpValue(int hp, int max) {
    return '$hp / $max';
  }

  @override
  String bossHpSemantics(int hp, int max) {
    return 'Bossens hälsa $hp av $max';
  }

  @override
  String bossRule(int cap) {
    return 'Vanor, måltider, träningspass och pengar som du loggar den här veckan träffar alla bossen, och slutförda uppdrag och nya nivåer träffar hårdast. Bossen tar högst $cap i skada per dag.';
  }

  @override
  String get bossLastHits => 'Senaste träffar';

  @override
  String get bossNoHits =>
      'Inga träffar än. Klara en vana eller logga en måltid för att landa den första.';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, $damage i skada';
  }

  @override
  String get bossHitHabit => 'Vana klar';

  @override
  String get bossHitMeal => 'Måltid loggad';

  @override
  String get bossHitActivity => 'Aktivitet';

  @override
  String get bossHitMoney => 'Pengar loggade';

  @override
  String get bossHitMilestone => 'Delmål';

  @override
  String get bossHitLevelUp => 'Ny nivå';

  @override
  String get bossHitQuest => 'Uppdrag slutfört';

  @override
  String get bossHitOther => 'Framsteg';

  @override
  String get bossRewardTitle => 'Besegra den senast söndag';

  @override
  String bossRewardBody(int motes) {
    return '$motes ljuskorn. Din första boss, och din fjärde, ger även en titel.';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Besegrad $dateString';
  }

  @override
  String bossDefeatedBody(int motes) {
    return '+$motes ljuskorn till Pips glänta. En ny boss kommer på måndag.';
  }

  @override
  String get bossDefeatedBadge => 'Besegrad';

  @override
  String get bossLastWeekLabel => 'Förra veckan';

  @override
  String bossLastWeekBeaten(String name) {
    return 'Du besegrade $name.';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return '$name kom undan med $hp HP kvar. Den här veckan är en ny start.';
  }

  @override
  String get shopScreenLabel => 'Butik';

  @override
  String get shopTitle => 'Godsaker till Pip';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ljuskorn',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'Accessoarer';

  @override
  String get shopTabDecorations => 'Dekorationer';

  @override
  String get shopHint =>
      'Ljuskorn får du från belönade rundor i Pips glänta, bedrifter och veckans boss. De påverkar aldrig din XP.';

  @override
  String get shopUnfundedTitle => 'Ett köp väntar på ljuskorn';

  @override
  String shopUnfundedBody(String items) {
    return '$items köptes på en annan enhet när det inte fanns tillräckligt med ljuskorn. Köpet låses upp av sig självt när du har tillräckligt.';
  }

  @override
  String get shopStateWearing => 'Bärs';

  @override
  String get shopStateOwned => 'Köpt';

  @override
  String get shopStateInGrove => 'I gläntan';

  @override
  String get shopStateHidden => 'Dold';

  @override
  String shopStateLocked(String letter) {
    return 'Låses upp vid $letter-rang';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saknar $count ljuskorn',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'Väntar på ljuskorn';

  @override
  String get shopItemBandana => 'Halsduk';

  @override
  String get shopItemBell => 'Bjällra';

  @override
  String get shopItemCape => 'Mantel';

  @override
  String get shopItemLeafWings => 'Bladvingar';

  @override
  String get shopItemLantern => 'Lykta';

  @override
  String get shopItemBook => 'Bok';

  @override
  String get shopItemLanternPost => 'Lyktstolpe';

  @override
  String get shopItemFlowerBed => 'Blomrabatt';

  @override
  String get shopItemBench => 'Bänk';

  @override
  String get shopItemStonePath => 'Stenstig';

  @override
  String get shopItemStarMobile => 'Stjärnmobil';

  @override
  String get shopItemKoi => 'Koi';

  @override
  String get shopDescBandana => 'En mjuk halsduk för små äventyr.';

  @override
  String get shopDescBell => 'En liten bjällra som plingar när Pip hoppar.';

  @override
  String get shopDescCape => 'En kort mantel för modiga dagar.';

  @override
  String get shopDescLeafWings => 'Två blad som fladdrar som vingar.';

  @override
  String get shopDescLantern => 'En pytteliten lykta för sena promenader.';

  @override
  String get shopDescBook => 'En fickbok för stilla stunder.';

  @override
  String get shopDescLanternPost => 'Ett varmt ljus vid stigen.';

  @override
  String get shopDescFlowerBed => 'En plätt med lugna blommor.';

  @override
  String get shopDescBench => 'En plats att sitta och vila en stund.';

  @override
  String get shopDescStonePath => 'Trampstenar genom gräset.';

  @override
  String get shopDescStarMobile => 'Små stjärnor som snurrar i brisen.';

  @override
  String get shopDescKoi => 'En långsam, glad koi för dammen.';

  @override
  String get shopSlotNeck => 'Bärs runt halsen';

  @override
  String get shopSlotBack => 'Bärs på ryggen';

  @override
  String get shopSlotHeld => 'Hålls av Pip';

  @override
  String get shopDecorationNote => 'Placeras i Pips glänta';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip bär $item';
  }

  @override
  String shopBuyButton(int price) {
    return 'Köp för $price ljuskorn';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return 'Köpa $item?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return 'Det kostar $price ljuskorn. Du får $left kvar.';
  }

  @override
  String get shopBuyConfirm => 'Köp';

  @override
  String shopResultOk(String item) {
    return '$item tillhör nu dig!';
  }

  @override
  String get shopResultNotEnough => 'Inte tillräckligt med ljuskorn än.';

  @override
  String shopResultRankLocked(String letter) {
    return 'Det här låses upp vid $letter-rang.';
  }

  @override
  String get shopResultAlreadyOwned => 'Du äger redan det här.';

  @override
  String get shopResultUnknown => 'Det här finns inte i butiken längre.';

  @override
  String shopNotEnoughHint(int balance) {
    return 'Du har $balance ljuskorn. Belönade rundor i gläntan och veckans boss ger fler.';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return 'Nå $letter-rang (nivå $level) för att köpa det här.';
  }

  @override
  String shopWaitingHint(int price) {
    return 'Köpt på en annan enhet. Låses upp när du har $price ljuskorn.';
  }

  @override
  String get shopLockedButton => 'Låst';

  @override
  String get shopWear => 'Ta på';

  @override
  String get shopTakeOff => 'Ta av';

  @override
  String shopWearReplaces(String item) {
    return 'Pip tar av sig $item för att bära det här.';
  }

  @override
  String get shopShowInGrove => 'Visa i gläntan';

  @override
  String get shopHideFromGrove => 'Göm undan';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, form: $form';
  }

  @override
  String get pipMoodNeutral => 'lugn';

  @override
  String get pipMoodHappy => 'glad';

  @override
  String get pipMoodCheer => 'jublande';

  @override
  String get pipMoodThinking => 'fundersam';

  @override
  String get pipMoodSleepy => 'sömnig';

  @override
  String get pipFormSprout => 'Grodd';

  @override
  String get pipFormTwoLeaves => 'Två blad';

  @override
  String get pipFormBud => 'Knopp';

  @override
  String get pipFormBloom => 'Blomma';

  @override
  String get pipFormLeafCrown => 'Bladkrona';

  @override
  String get pipFormCrown => 'Krona';

  @override
  String pipNoticeHint(String name) {
    return 'Öppnar ${name}s glänta';
  }

  @override
  String get pipLineAllDone => 'Allt klart för idag. Bra jobbat.';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vanor till idag, så fortsätter deras sviter.',
      one: 'En vana till idag, så fortsätter dess svit.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight =>
      'Det är sent. Det som är kvar kan vänta till imorgon.';

  @override
  String get pipLineMissedYesterday =>
      'Missade du igår? En miss gör inget. Missa bara inte två gånger.';

  @override
  String get pipLineMealNotLogged =>
      'Ingen måltid loggad än idag. Vill du lägga till en?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP kvar till nivå $level. Du är nära.';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nivåer kvar till min nästa form.',
      one: 'En nivå kvar till min nästa form.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay => 'Inga vanor idag. Vila räknas också.';

  @override
  String get pipLineNewUser => 'Börja med en liten sak. Jag håller koll.';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagliga uppdrag kvar. Små steg räknas.',
      one: '$count dagligt uppdrag kvar. Små steg räknas.',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$weekday · $date';
  }

  @override
  String todayGreetingMorning(String name) {
    return 'God morgon, $name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return 'God eftermiddag, $name';
  }

  @override
  String todayGreetingEvening(String name) {
    return 'God kväll, $name';
  }

  @override
  String get todayGreetingMorningPlain => 'God morgon';

  @override
  String get todayGreetingAfternoonPlain => 'God eftermiddag';

  @override
  String get todayGreetingEveningPlain => 'God kväll';

  @override
  String get todayProfileTooltip => 'Profil';

  @override
  String get todayStatusLabel => 'Status';

  @override
  String get todayLevelLabel => 'Nivå';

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

    return '$xpString XP till nivå $level';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'XP mot nivå $level';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return 'Vanor: $done av $total klara idag';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Hälsa: $kcalString kcal loggat idag';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'Ekonomi: $amount netto den här månaden';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uppdrag: $count aktiva',
      one: 'Uppdrag: $count aktivt',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area: inget än';
  }

  @override
  String get todayDailyQuests => 'Dagliga uppdrag';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$done av $total klara';
  }

  @override
  String get todayQuestsEmpty => 'Inget på dagens lista. Njut av lugnet.';

  @override
  String get todayQuestMeal => 'Logga en måltid';

  @override
  String todayQuestMove(int minutes) {
    return 'Rör på dig i $minutes minuter';
  }

  @override
  String get todayQuestSpend => 'Logga dagens utgifter';

  @override
  String get todayQuestSetupHabit => 'Starta din första vana';

  @override
  String get todayQuestSetupHabitSubtitle =>
      'Något litet du kan göra varje dag';

  @override
  String get todayQuestSetupQuest => 'Starta ett uppdrag';

  @override
  String get todayQuestSetupQuestSubtitle =>
      'Ett stort mål, uppdelat i små steg';

  @override
  String get todayQuestSetupMoney => 'Kom igång med ekonomin';

  @override
  String get todayQuestSetupMoneySubtitle => 'Tar ungefär en minut';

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
    return 'Bocka av: $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, klar';
  }

  @override
  String todayUndoAction(String title) {
    return 'Markera som ej klar: $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '$title klar';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$title klar · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return 'Steg $step av $total';
  }

  @override
  String get onboardingSkip => 'Hoppa över';

  @override
  String get onboardingBack => 'Tillbaka';

  @override
  String get onboardingContinue => 'Fortsätt';

  @override
  String onboardingMeetPip(String name) {
    return 'Hej, jag heter $name. Jag håller koll på dina framsteg och ger dig varsamma knuffar.';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rank-rang · $form';
  }

  @override
  String get onboardingNameQuestion => 'Vad ska jag kalla dig?';

  @override
  String get onboardingNameHint => 'Ditt namn';

  @override
  String get onboardingNameNote => 'Du kan ändra det senare under Profil.';

  @override
  String onboardingFocusGreeting(String name) {
    return 'Trevligt att träffas, $name.';
  }

  @override
  String get onboardingFocusQuestion => 'Vad vill du jobba med?';

  @override
  String get onboardingFocusNote =>
      'Välj fritt. Dina dagliga uppdrag följer ditt val — inget val betyder alla.';

  @override
  String get onboardingHabitQuestion => 'Välj en första vana';

  @override
  String get onboardingHabitNote =>
      'Poängen är att börja smått. Du kan ändra den när du vill.';

  @override
  String get onboardingHabitStart => 'Börja med den här vanan';

  @override
  String get onboardingFinish => 'Nu kör vi';

  @override
  String get onboardingHabitRead => 'Läs 10 sidor';

  @override
  String get onboardingHabitWater => 'Drick ett glas vatten';

  @override
  String get onboardingHabitWalk => 'Promenera i 10 minuter';

  @override
  String get onboardingHabitStretch => 'Stretcha i 5 minuter';

  @override
  String get onboardingHabitMeditate => 'Meditera i 5 minuter';

  @override
  String get onboardingHabitPlan => 'Planera morgondagen';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · $minutes min om dagen';
  }

  @override
  String get onboardingHabitCreateError =>
      'Vanan kunde inte läggas till. Du kan lägga till den senare under Vanor.';

  @override
  String get groveHud => 'Pips glänta';

  @override
  String get groveTitle => 'Ta en paus';

  @override
  String get groveSceneLabel =>
      'Pips glänta: en damm, ett lysande träd och veckans anslagstavla';

  @override
  String get groveHop => 'Pip-hopp';

  @override
  String get groveHopHint => 'Spela ett hoppspel vid dammen';

  @override
  String get groveBreathe => 'Andas';

  @override
  String get groveBreatheHint => 'Andas lugnt med Pip';

  @override
  String get groveBoss => 'Veckans boss';

  @override
  String get groveBossHint => 'Se veckans boss';

  @override
  String get groveShop => 'Butik';

  @override
  String get groveGames => 'Spel';

  @override
  String get groveShopHint =>
      'Spendera ljuskorn på dekorationer och accessoarer';

  @override
  String get grovePlaysTitle => 'Belönade rundor idag';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left av $max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return 'Belönade rundor kvar idag: $left av $max. Använda idag: $used.';
  }

  @override
  String get grovePlaysBody =>
      'Varje dagligt uppdrag du klarar ger en belönad runda. Spelen ger ljuskorn till Pips glänta, aldrig XP.';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ljuskorn',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ljuskorn',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'Sparar din runda…';

  @override
  String groveRewardEarned(int motes) {
    return '+$motes ljuskorn till Pips glänta';
  }

  @override
  String get groveRewardPractice =>
      'Övningsrunda. Klara ett dagligt uppdrag för att få en belönad runda.';

  @override
  String groveRewardAllUsed(int max) {
    return 'Övningsrunda. Alla $max belönade rundor är använda idag.';
  }

  @override
  String get groveBackToGrove => 'Till gläntan';

  @override
  String get grovePause => 'Pausa';

  @override
  String get grovePaused => 'Pausat';

  @override
  String get groveResume => 'Fortsätt';

  @override
  String get groveStartOver => 'Börja om';

  @override
  String get hopHint => 'Tryck för att hoppa · håll för ett högre hopp';

  @override
  String get hopGameLabel =>
      'Pip-hopp. Tryck för att hoppa, håll för ett högre hopp.';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekunder kvar',
      one: '$seconds sekund kvar',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return '$left av $total hjärtan kvar';
  }

  @override
  String get hopTimeUp => 'Tiden är ute!';

  @override
  String get hopOutOfHearts => 'Slut på hjärtan';

  @override
  String get hopScore => 'Poäng';

  @override
  String get hopMotes => 'Ljuskorn';

  @override
  String get hopPads => 'Blad';

  @override
  String get hopBest => 'Bästa';

  @override
  String get hopNewBest => 'Nytt rekord!';

  @override
  String get hopPlayAgain => 'Spela igen';

  @override
  String get breatheHud => 'Andas med Pip';

  @override
  String get breathePattern => 'Fyrkant · 4-4-4-4';

  @override
  String get breathePatternLabel =>
      'Fyrkantsandning: andas in, håll, andas ut och håll, 4 sekunder vardera';

  @override
  String get breatheGetReady => 'Gör dig redo';

  @override
  String get breatheIn => 'Andas in';

  @override
  String get breatheHold => 'Håll';

  @override
  String get breatheOut => 'Andas ut';

  @override
  String breatheCycle(int current, int total) {
    return 'Andetag $current av $total';
  }

  @override
  String get breatheHint =>
      'Håll fingret var som helst medan du andas in.\nSläpp för att andas ut.';

  @override
  String breatheCountsToward(String habit) {
    return 'Räknas mot $habit när du är klar';
  }

  @override
  String get breatheFinishedTitle => 'Fint gjort';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lugna andetag med Pip.',
      one: '$count lugnt andetag med Pip.',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return 'Markera $habit som klar';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '$habit är klar för idag';
  }

  @override
  String get breatheAgain => 'Andas igen';

  @override
  String get celebrateLevelUp => 'Ny nivå';

  @override
  String get celebrateLevel => 'Nivå';

  @override
  String celebrateLevelShort(int level) {
    return 'Nv $level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name gick från nivå $from till nivå $to';
  }

  @override
  String get celebrateMarkSpot => 'Prick';

  @override
  String get celebrateMarkSash => 'Skärp';

  @override
  String get celebrateMarkSpark => 'Gnista';

  @override
  String get celebrateMarkArms => 'Armar';

  @override
  String get celebrateMarkTassel => 'Tofs';

  @override
  String get celebrateMarkEyeGlint => 'Glimt i ögat';

  @override
  String get celebrateMarkBlush => 'Rodnad';

  @override
  String get celebrateMarkRankPin => 'Rangnål';

  @override
  String get celebrateMarkAura => 'Skimmer';

  @override
  String get celebrateMarkGoldRim => 'Guldkant';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name fick en ny prick';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name hittade ett skärp';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name hittade en gnista';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name fick små armar';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name hittade en tofs';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$name fick en glimt i ögat';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name fick en mjuk rodnad';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name förtjänade en rangnål';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name fick ett milt skimmer';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name förtjänade en guldkant';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name fick $count nya kännetecken',
      one: '$name fick ett nytt kännetecken',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name är fullvuxen och stolt över dig';
  }

  @override
  String get celebrateMarkPerLevel => 'Ett nytt kännetecken per nivå.';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nivåer kvar tills $name når $letter-rang och får två blad.',
      one: '$count nivå kvar tills $name når $letter-rang och får två blad.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nivåer kvar tills $name når $letter-rang och får en knopp.',
      one: '$count nivå kvar tills $name når $letter-rang och får en knopp.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nivåer kvar tills $name når $letter-rang och slår ut i blom.',
      one: '$count nivå kvar tills $name når $letter-rang och slår ut i blom.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nivåer kvar tills $name når $letter-rang och får en bladkrona.',
      one:
          '$count nivå kvar tills $name når $letter-rang och får en bladkrona.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nivåer kvar tills $name når $letter-rang och får sin krona.',
      one: '$count nivå kvar tills $name når $letter-rang och får sin krona.',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name har nått sin slutliga form. Varje nivå ger ändå ett nytt kännetecken.';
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
    return 'till nivå $level';
  }

  @override
  String get celebrateNice => 'Snyggt';

  @override
  String get celebrateSystemNotice => 'Systemmeddelande';

  @override
  String get celebrateRankUp => 'Ny rang';

  @override
  String celebrateRankReached(int level) {
    return 'Du har nått nivå $level. Varje vana, måltid, utgift och delmål du loggat har tagit dig hit.';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name fick två blad';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name fick en knopp';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name slog ut i blom';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name fick en bladkrona';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name fick en krona';
  }

  @override
  String get celebrateGrowthRule =>
      'En ny form varje rang, ett nytt kännetecken varje nivå.';

  @override
  String get celebrateTotalXp => 'XP totalt';

  @override
  String get celebrateNextRank => 'Nästa rang';

  @override
  String get celebrateTopRank => 'Högsta rang nådd';

  @override
  String get celebrateContinue => 'Fortsätt';

  @override
  String get celebrateSkip => 'Hoppa över';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'Ny nivå! Du har nått nivå $level.';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'Ny rang! Du är nu $rank.';
  }

  @override
  String get todayQuestMealHint => 'En måltid eller ett mellanmål';

  @override
  String get todayQuestMoveHint => 'En promenad räknas';

  @override
  String get todayQuestSpendHint => 'Allt du har spenderat eller tjänat';

  @override
  String get todayAttrSetUp => 'Kom igång';

  @override
  String get todayAttrStartOne => 'Starta en';

  @override
  String get fireflyTitle => 'Eldflugejakt';

  @override
  String get fireflyHotspotHint => 'Fånga eldflugor i en burk på ängen';

  @override
  String get fireflyGameLabel =>
      'Eldflugejakt. Dra för att flytta Pip och fånga eldflugorna i burken.';

  @override
  String get fireflyHint => 'Dra för att flytta Pip · fånga eldflugorna';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eldflugor i burken',
      one: '$count eldfluga i burken',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'Glöd';

  @override
  String fireflyGlowAt(int count) {
    return '×2 vid $count';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'Glödsvit: $count av $total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Glödande burk: nästa $count fångster räknas dubbelt',
      one: 'Glödande burk: nästa fångst räknas dubbelt',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'Eldflugor';

  @override
  String get fireflyGolden => 'Gyllene';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Tiden är slut! Du fick $score poäng.',
      one: 'Tiden är slut! Du fick $score poäng.',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'Lövglid';

  @override
  String get glideHotspotHint => 'Rid på ett fallande löv mellan grenarna';

  @override
  String get glideGameLabel =>
      'Lövglid. Tryck för att sväva uppåt och glid genom luckorna mellan grenarna.';

  @override
  String get glideHint => 'Tryck för att sväva · glid genom luckorna';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Poäng: $count',
      one: 'Poäng: $count',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'Luckor';

  @override
  String get glideDew => 'Dagg';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Slut på hjärtan. Du fick $score poäng.',
      one: 'Slut på hjärtan. Du fick $score poäng.',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'Lykteko';

  @override
  String get lanternHotspotHint =>
      'Se lyktorna tändas och upprepa dem i samma ordning';

  @override
  String get lanternGameLabel =>
      'Lykteko. Se lyktorna tändas och tryck sedan på dem i samma ordning.';

  @override
  String get lanternHint => 'Titta på lyktorna · tryck sedan i samma ordning';

  @override
  String get lanternRound => 'Omgång';

  @override
  String lanternRoundLabel(int round) {
    return 'Omgång $round';
  }

  @override
  String get lanternWatch => 'Titta';

  @override
  String get lanternYourTurn => 'Din tur';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return 'Titta: steg $step av $total';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'Din tur: steg $step av $total';
  }

  @override
  String get lanternLeaf => 'Löv';

  @override
  String get lanternMoon => 'Måne';

  @override
  String get lanternStar => 'Stjärna';

  @override
  String get lanternDrop => 'Droppe';

  @override
  String lanternButton(String name) {
    return 'Lyktan $name';
  }

  @override
  String lanternButtonLit(String name) {
    return 'Lyktan $name, tänd';
  }

  @override
  String get lanternMistakeAnnounce => 'Inte den. Titta igen.';

  @override
  String get lanternLanterns => 'Lyktor';

  @override
  String get lanternPerfect => 'Perfekt eko!';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Slut på hjärtan. Du upprepade $score omgångar.',
      one: 'Slut på hjärtan. Du upprepade $score omgång.',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Perfekt eko! Du upprepade alla $score omgångar.',
      one: 'Perfekt eko! Du upprepade $score omgång.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning =>
      'God morgon! Dammen håller just på att vakna.';

  @override
  String get grovePipGreetAfternoon =>
      'God eftermiddag. Gräset är varmt i dag.';

  @override
  String get grovePipGreetEvening => 'God kväll. Det är så tyst i gläntan nu.';

  @override
  String grovePipGreetName(String name) {
    return 'Hej, $name. Vad kul att du tittade in.';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count belönade rundor kvar. $game?',
      one: '$count belönad runda kvar. $game?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ljuskorn sparade hittills. Det blir fler.',
      one: '$count ljuskorn sparat hittills. Det blir fler.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone =>
      'Inga ljuskorn än. Belönade rundor ger några.';

  @override
  String get grovePipIdleFireflies => 'Eldflugorna är ute i kväll.';

  @override
  String get grovePipIdlePollen => 'Titta, pollenet dansar.';

  @override
  String get grovePipIdleHere => 'Jag trivs här.';

  @override
  String get grovePipIdlePond => 'Dammen är så stilla. Fint, va?';

  @override
  String get grovePipIdleTree => 'Det gamla trädet nynnar när det blåser.';

  @override
  String get grovePipTickles => 'Det kittlas!';

  @override
  String get grovePipWake => 'Oj! Jag vilade bara ögonen.';

  @override
  String grovePipLabel(String name) {
    return '$name. Tryck för att prata, håll kvar för kortet om $name';
  }

  @override
  String grovePipPetAction(String name) {
    return 'Klappa $name';
  }

  @override
  String grovePipCardForm(String form) {
    return 'Form: $form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '$count av $total kännetecken';
  }

  @override
  String get grovePipCardWearingNone => 'Inget än. Butiken har några godsaker.';

  @override
  String grovePipRenameTitle(String name) {
    return 'Byt namn på $name';
  }

  @override
  String get foodCategoryBreakfast => 'Frukost';

  @override
  String get foodCategoryBreadsRice => 'Ris & bröd';

  @override
  String get foodCategoryDals => 'Dal';

  @override
  String get foodCategoryCurries => 'Curryrätter';

  @override
  String get foodCategorySouthIndian => 'Sydindiskt';

  @override
  String get foodCategorySnacks => 'Snacks';

  @override
  String get foodCategorySweets => 'Sötsaker';

  @override
  String get foodCategoryDrinks => 'Drycker';

  @override
  String get foodCategoryFruitsVeg => 'Frukt & grönt';

  @override
  String get foodCategoryProtein => 'Mejeri, ägg & nötter';

  @override
  String get foodCategoryGlobal => 'Vardagligt & globalt';

  @override
  String get foodCategoryMine => 'Min mat';

  @override
  String get foodFilterAll => 'Alla';

  @override
  String get foodFilterMine => 'Min mat';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'små',
      one: 'liten',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mellanstora',
      one: 'mellanstor',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stora',
      one: 'stor',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'styck',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'katorier',
      one: 'katori',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skålar',
      one: 'skål',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tallrikar',
      one: 'tallrik',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'koppar',
      one: 'kopp',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'glas',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'msk',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tsk',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skivor',
      one: 'skiva',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skopor',
      one: 'skopa',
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
    return '$value g protein';
  }

  @override
  String foodFibreAmount(String value) {
    return '$value g fiber';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · $protein g protein · $fibre g fiber';
  }

  @override
  String foodPer100g(String values) {
    return 'Per 100 g: $values';
  }

  @override
  String foodPer100ml(String values) {
    return 'Per 100 ml: $values';
  }

  @override
  String get foodFibre => 'Fiber';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · Idag';
  }

  @override
  String get foodChangeMeal => 'Byt måltid';

  @override
  String get foodQuickAdd => 'Snabbtillägg';

  @override
  String get foodSearchHint => 'Sök mat: poha, dal, chawal…';

  @override
  String get foodSearchClear => 'Rensa sökning';

  @override
  String get foodMyMeals => 'Mina måltider';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count livsmedel · $kcal kcal',
      one: '1 livsmedel · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'Lägg till alla';

  @override
  String foodAddAllOf(String name) {
    return 'Lägg allt från $name på tallriken';
  }

  @override
  String foodOptionsFor(String name) {
    return 'Alternativ för $name';
  }

  @override
  String get foodDeleteSavedMeal => 'Radera sparad måltid';

  @override
  String foodDeleted(String name) {
    return '$name raderades';
  }

  @override
  String get foodSavePlateTitle => 'Spara en tallrik';

  @override
  String get foodSavePlateBody => 'Logga den igen med ett tryck';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bibliotek · $countString livsmedel',
      one: 'Bibliotek · 1 livsmedel',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count träffar',
      one: '1 träff',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return 'Lägg till $name';
  }

  @override
  String foodAdded(String name) {
    return 'Lade till $name';
  }

  @override
  String get foodYours => 'Egen';

  @override
  String get foodCantFind => 'Hittar du den inte?';

  @override
  String get foodCreateFood => 'Skapa egen mat';

  @override
  String foodNoMatches(String query) {
    return 'Inga träffar för ”$query”';
  }

  @override
  String get foodNoMatchesBody =>
      'Skapa den en gång så finns den här nästa gång, eller använd snabbtillägg.';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tallrik · $count livsmedel',
      one: 'Tallrik · 1 livsmedel',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => 'Granska';

  @override
  String get foodDiscardTitle => 'Töm tallriken?';

  @override
  String get foodDiscardBody => 'Maten på den loggas inte.';

  @override
  String get foodDiscard => 'Töm';

  @override
  String get foodLoading => 'Läser in mat';

  @override
  String get foodSize => 'Storlek';

  @override
  String get foodMeasure => 'Mått';

  @override
  String get foodGramsChip => 'Gram';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => 'Total vikt';

  @override
  String get foodAddToPlate => 'Lägg på tallriken';

  @override
  String get foodLogJustThis => 'Logga bara den här';

  @override
  String get foodUpdate => 'Uppdatera';

  @override
  String get foodRemove => 'Ta bort';

  @override
  String get foodEditFood => 'Redigera mat';

  @override
  String get foodYourPlate => 'Din tallrik';

  @override
  String get foodBackToSearch => 'Tillbaka till sökningen';

  @override
  String foodChangeAmountOf(String name) {
    return 'Ändra mängd för $name';
  }

  @override
  String foodRemoveItem(String name) {
    return 'Ta bort $name';
  }

  @override
  String get foodAddMore => 'Lägg till mer mat';

  @override
  String get foodPlateEmpty => 'Din tallrik är tom.';

  @override
  String get foodOnThisPlate => 'kcal på tallriken';

  @override
  String get foodAfterThisMeal => 'Efter den här måltiden';

  @override
  String get foodEstimates => 'Värdena är ungefärliga';

  @override
  String get foodSaveAsMeal => 'Spara som min måltid';

  @override
  String get foodSaveAsMealBody => 'Logga tallriken igen med ett tryck';

  @override
  String get foodMealName => 'Måltidens namn';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Min frukost',
      'lunch': 'Min lunch',
      'dinner': 'Min middag',
      'other': 'Mitt mellanmål',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return 'Logga måltid · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal loggades · $kcal kcal';
  }

  @override
  String foodMealSaved(String name) {
    return 'Sparad som $name';
  }

  @override
  String get foodQuickAddBody =>
      'Skriv in värdena från förpackningen eller menyn.';

  @override
  String get foodKcalLabel => 'Kalorier (kcal)';

  @override
  String get foodKcalRequired => 'Ange kalorier';

  @override
  String get foodFibreGrams => 'Fiber (g)';

  @override
  String foodValueTooHigh(String max) {
    return 'Högst $max';
  }

  @override
  String get foodEditorPer100 => 'Värden per 100 g';

  @override
  String get foodEditorPer100Hint =>
      'Kopiera dem från förpackningen eller ett recept. Du kan ändra dem senare.';

  @override
  String get foodPieceWeight => 'Vikt per styck (valfritt)';

  @override
  String get foodPieceWeightHelp => 'Då kan du logga den styckvis.';

  @override
  String get foodSaveFood => 'Spara mat';

  @override
  String get foodNotFound => 'Den här maten finns inte längre.';

  @override
  String foodEditItem(String name) {
    return 'Redigera $name';
  }

  @override
  String foodMoveTo(String meal) {
    return 'Flytta till $meal';
  }

  @override
  String get foodDeleteMeal => 'Radera måltid';

  @override
  String get healthDailyFibre => 'Daglig fiber';

  @override
  String get foodEnterNumber => 'Ange ett tal';

  @override
  String get notifyChannelMealsName => 'Måltidspåminnelser';

  @override
  String get notifyChannelMealsDescription =>
      'En liten knuff vid måltidsdags när en planerad måltid inte är loggad än';

  @override
  String get mealReminderTitleBreakfast => 'Dags för frukost';

  @override
  String get mealReminderTitleLunch => 'Dags för lunch';

  @override
  String get mealReminderTitleDinner => 'Dags för middag';

  @override
  String get mealReminderTitleSnack => 'Dags för mellanmål';

  @override
  String mealReminderBody(String foods) {
    return 'Planerat: $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal loggades · $kcal kcal';
  }

  @override
  String get dietVeg => 'Vegetariskt';

  @override
  String get dietEgg => 'Innehåller ägg';

  @override
  String get dietNonVeg => 'Icke-vegetariskt';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dolda utifrån din kost',
      one: '1 dold utifrån din kost',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'Visa alla';

  @override
  String get dietShowingAll => 'Visar all mat';

  @override
  String get dietHideAgain => 'Dölj igen';

  @override
  String get dietNoMatchesTitle => 'Inget här passar din kost';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString livsmedel matchar ”$query” men inte din kost.',
      one: '1 livsmedel matchar ”$query” men inte din kost.',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Planera frukost',
      'lunch': 'Planera lunch',
      'dinner': 'Planera middag',
      'other': 'Planera ett mellanmål',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'Planerat för dagen';

  @override
  String get foodPlanRepeat => 'Planera för';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return 'Varje $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return 'Bara $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return 'Spara i planen · $kcal kcal';
  }

  @override
  String get foodPlanTooBig =>
      'Tallriken är för stor för planen. Ta bort några livsmedel.';

  @override
  String get foodPlanPastDay => 'Dagar som har passerat går inte att ändra.';

  @override
  String get foodPlanDiscardTitle => 'Släng ändringarna?';

  @override
  String get foodPlanDiscardBody => 'Planen förblir som den var.';

  @override
  String get planTitle => 'Måltidsplan';

  @override
  String planWeekLabel(int week, String range) {
    return 'Vecka $week · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => 'Föregående vecka';

  @override
  String get planNextWeek => 'Nästa vecka';

  @override
  String get planMoreOptions => 'Fler alternativ';

  @override
  String get planCopyDay => 'Kopiera dag';

  @override
  String get planTemplates => 'Mallar';

  @override
  String get planClearDay => 'Rensa dag';

  @override
  String get planUseWeekly => 'Följ veckoplanen';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget kcal · $fibre / $fibreTarget g fiber';
  }

  @override
  String get planChangedToday => 'Ändrad för idag';

  @override
  String get planChangedThisDay => 'Ändrad för den här dagen';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Planera frukost',
      'lunch': 'Planera lunch',
      'dinner': 'Planera middag',
      'other': 'Planera ett mellanmål',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => 'Inget planerat';

  @override
  String get planCopyToDays => 'Kopiera till andra dagar';

  @override
  String get planClearThisDay => 'Rensa för den här dagen';

  @override
  String planClearEveryWeek(String weekday) {
    return 'Rensa varje $weekday';
  }

  @override
  String planMealCleared(String meal) {
    return '$meal togs bort';
  }

  @override
  String planDayCleared(String day) {
    return 'Planen för $day rensades';
  }

  @override
  String planBackToWeekly(String day) {
    return 'Veckoplanen gäller igen för $day';
  }

  @override
  String get planRepeatsNote =>
      'Planen upprepas varje vecka. Tryck på en måltid för att ändra den.';

  @override
  String planItemCounted(String qty, String food) {
    return '$qty $food';
  }

  @override
  String get planEmptyTitle => 'Planera dina måltider en gång';

  @override
  String get planEmptyBody =>
      'Planen upprepas varje vecka, och varje dag kan ändras för sig.';

  @override
  String get planEmptyStart => 'Planera dagens måltider';

  @override
  String get planEmptyTemplate => 'Utgå från en mall';

  @override
  String get planEmptyMyMeals =>
      'Dina sparade måltider (Mina måltider) finns att välja bland.';

  @override
  String planClearDayTitle(String day) {
    return 'Rensa $day?';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'Rensa bara det här datumet, eller varje $weekday i veckoplanen?';
  }

  @override
  String get planClearOnlyThisDate => 'Bara det här datumet';

  @override
  String planCopyDayTitle(String day) {
    return 'Kopiera $day';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Kopiera frukost från $day',
      'lunch': 'Kopiera lunch från $day',
      'dinner': 'Kopiera middag från $day',
      'other': 'Kopiera mellanmålet från $day',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'Kopiera till';

  @override
  String get planCopyRepeat => 'Upprepa';

  @override
  String get planCopyEveryWeek => 'Varje vecka';

  @override
  String get planCopyOnlyDates => 'Bara de här datumen';

  @override
  String get planCopyReplaces =>
      'Det ersätter det som redan är planerat de dagarna.';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kopiera till $count dagar',
      one: 'Kopiera till 1 dag',
      zero: 'Kopiera',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kopierat till $count dagar',
      one: 'Kopierat till 1 dag',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'Inget är planerat den här dagen än.';

  @override
  String planDayPast(String day) {
    return '$day, har passerat';
  }

  @override
  String get planTemplatesEmpty =>
      'Spara en vecka du gillar och använd den igen när du vill.';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count måltider',
      one: '1 måltid',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => 'Använd';

  @override
  String get planTemplateRename => 'Byt namn';

  @override
  String get planTemplateSaveWeek => 'Spara den här veckan som mall';

  @override
  String planTemplateDefaultName(String date) {
    return 'Veckan från $date';
  }

  @override
  String get planTemplateName => 'Mallens namn';

  @override
  String get planTemplateNameRequired => 'Ge den ett namn';

  @override
  String planTemplateLimit(int count) {
    return 'Du kan ha upp till $count mallar. Radera en för att spara en ny.';
  }

  @override
  String get planTemplateEmptyWeek =>
      'Planera några måltider den här veckan för att kunna spara den.';

  @override
  String planTemplateApplyTitle(String name) {
    return 'Använda ”$name”?';
  }

  @override
  String get planTemplateApplyBody =>
      'Den ersätter din veckoplan. Dagar som har passerat förblir som de var.';

  @override
  String get planTemplateResetChanged => 'Återställ även dagar du har ändrat';

  @override
  String planTemplateApplied(String name) {
    return '”$name” används nu';
  }

  @override
  String planTemplateDeleted(String name) {
    return '”$name” raderades';
  }

  @override
  String get planPlannedTag => 'Planerad';

  @override
  String get planAteThis => 'Jag åt det';

  @override
  String get planChange => 'Ändra';

  @override
  String planLogMeal(String meal) {
    return 'Logga enligt plan: $meal';
  }

  @override
  String get planInvite =>
      'Planera måltiderna en gång, sedan upprepas de varje vecka';

  @override
  String get planInviteAction => 'Öppna måltidsplanen';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return 'Ät enligt plan · $done av $total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '$meal härnäst: $foods';
  }

  @override
  String get todayQuestPlanDone => 'Alla planerade måltider är loggade';

  @override
  String todayQuestPlanLog(String meal) {
    return 'Logga enligt plan: $meal';
  }

  @override
  String get groceryTitle => 'Inköpslista';

  @override
  String get groceryThisWeek => 'Denna vecka';

  @override
  String get groceryNextWeek => 'Nästa vecka';

  @override
  String get groceryToBuy => 'Att köpa';

  @override
  String get groceryToCook => 'Att laga';

  @override
  String get groceryMine => 'Mina varor';

  @override
  String groceryTicked(int done, int total) {
    return '$done av $total avbockade';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count måltider',
      one: '1 måltid',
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
  String get groceryAddHint => 'Lägg till en vara';

  @override
  String get groceryAmountHint => 'Mängd';

  @override
  String get groceryAdd => 'Lägg till i listan';

  @override
  String groceryRemove(String name) {
    return 'Ta bort $name';
  }

  @override
  String get groceryEmpty => 'Inget planerat för veckan än.';

  @override
  String groceryNoteToday(String sunday) {
    return 'Från din måltidsplan, idag till $sunday. Mängderna är avrundade uppåt.';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return 'Från din måltidsplan, $monday till $sunday. Mängderna är avrundade uppåt.';
  }

  @override
  String get groceryCopy => 'Kopiera';

  @override
  String get groceryCopied => 'Inköpslistan kopierades';

  @override
  String get groceryLoading => 'Förbereder din lista';

  @override
  String get healthDietTitle => 'Kost';

  @override
  String get healthDietEverything => 'Allt';

  @override
  String get healthDietEgg => 'Vegetarisk + ägg';

  @override
  String get healthDietVeg => 'Vegetarisk';

  @override
  String get healthDietNote =>
      'Döljer livsmedel i biblioteket som inte passar. Du kan ändå visa alla när du söker.';

  @override
  String get healthDietAppliesNow => 'Gäller direkt';

  @override
  String get healthReminderTitle => 'Måltidspåminnelser';

  @override
  String get healthReminderSwitch => 'Påminn mig vid måltiderna';

  @override
  String get healthReminderNote =>
      'Bara när måltiden är planerad och inte loggad än.';

  @override
  String get healthReminderOff => 'Av';

  @override
  String healthReminderTimeFor(String meal) {
    return 'Påminnelsetid för $meal';
  }

  @override
  String healthReminderFor(String meal) {
    return 'Påminnelse för $meal';
  }

  @override
  String get healthSettingsTitle => 'Hälsoinställningar';
}
