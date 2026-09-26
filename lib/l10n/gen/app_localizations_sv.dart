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
  String get commonDone => 'Klar';

  @override
  String get commonClose => 'Stäng';

  @override
  String get commonRetry => 'Försök igen';

  @override
  String get commonConfirm => 'Bekräfta';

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
  String commonLevelShort(int level) {
    return 'Nv $level';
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
  String get dashboardFocusLanesTitle => 'Fokusspår';

  @override
  String get dashboardFocusLanesSubtitle =>
      'Välj det område som behöver uppmärksamhet idag och håll resten igång parallellt.';

  @override
  String dashboardWelcomeBack(String name) {
    return 'Välkommen tillbaka, $name';
  }

  @override
  String get dashboardDefaultName => 'Hjälte';

  @override
  String get dashboardHeaderTagline =>
      'En lättare arbetsyta för att bygga fart i varje spår.';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name är $xpLeft XP från nivå $nextLevel. En ren insats i valfritt spår tar dig dit direkt.';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return 'Alla spår lyser grönt, $name. Nivå $level går för fullt — $xpLeft XP kvar till nästa nivå. Använd överskottet till att gå djupare.';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return 'Alla vanor klara, $name. Logga $kcalLeft kcal till för att stänga hälsospåret — $xpLeft XP väntar fortfarande på nivå $level.';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return 'Vanorna är i hamn, $name. Vänd ekonomispåret till plus så kammar du hem XP — $xpLeft kvar till nivå $nextLevel.';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return 'Vanorna är klara, $name. Starta ett eget uppdrag för att driva det fjärde spåret och snabba på klättringen mot $xpLeft XP.';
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
      other: '$remaining vanor kvar',
      one: '$remaining vana kvar',
    );
    return '$_temp0, $name. Nivå $level är $xpLeft XP från nästa — bocka av resten och låt farten bära de andra spåren.';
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
      other: '$remaining vanor',
      one: '$remaining vana',
    );
    return '$name har $_temp0 kvar idag. På nivå $level flyttar varje repetition XP-räknaren — $xpLeft kvar.';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return 'Rädda månaden, $name — ekonomiglappet är den tydligaste vinsten just nu. $xpLeft XP till nivå $nextLevel, och spårets siffror växer snabbt när trenden vänder uppåt.';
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
      other: '$count delmål klara',
      one: '$count delmål klart',
    );
    return '$_temp0, $name. Håll uppdragskedjan rullande vid sidan av dina vanor — $xpLeft XP kvar på nivå $level.';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name är på nivå $level. $xpLeft XP till nästa — idag handlar det om ren exekvering i varje spår. Ta ett i taget.';
  }

  @override
  String get dashboardSnapshotTitle => 'Översikt';

  @override
  String get dashboardSnapshotSubtitle =>
      'En snabb blick på det som rör sig just nu.';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '$completed/$total klara idag';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal loggade';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '$amount netto denna månad';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests aktiva uppdrag',
      one: '$quests aktivt uppdrag',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '$milestones delmål klara',
      one: '$milestones delmål klart',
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
      other: '$count uppdrag aktiva',
      one: '$count uppdrag aktivt',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => 'Alla vanor klara';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return 'Slutför: $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '$completed/$total klara idag';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vanor kvar idag',
      one: '$count vana kvar idag',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => 'Planera morgondagens vanor';

  @override
  String get dashboardTaskCompleteRemainingHabits =>
      'Slutför alla återstående vanor';

  @override
  String get dashboardTaskCalorieTargetReached => 'Kalorimålet är nått';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'Logga ungefär $kcal kcal till';
  }

  @override
  String get dashboardTaskNoFoodYet => 'Ingen mat loggad idag än';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matposter idag',
      one: '$count matpost idag',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity => 'Logga dagens första aktivitet';

  @override
  String dashboardTaskActivityStreak(int count) {
    return 'Aktivitetssvit: $count loggade idag';
  }

  @override
  String get dashboardTaskMovementSubtitle =>
      'Loggad rörelse får din hälso-XP att växa';

  @override
  String get dashboardTaskLogFirstTransaction =>
      'Logga dagens första transaktion';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Idag: $count transaktioner loggade',
      one: 'Idag: $count transaktion loggad',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle =>
      'Daglig loggning håller din budget träffsäker';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get dashboardTaskStayInSurplus => 'Håll dig på plus den här månaden';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return 'Ta igen $amount för att gå jämnt ut';
  }

  @override
  String get dashboardTaskCreateQuest => 'Skapa ett uppdrag för idag';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return 'Ta nästa steg: $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktiva uppdrag',
      one: '$count aktivt uppdrag',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone => 'Slutför ett öppet delmål';

  @override
  String get dashboardTaskAllMilestonesComplete => 'Alla delmål klara';

  @override
  String get dashboardTaskAddMilestones => 'Lägg till delmål i ditt uppdrag';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count delmål klara totalt',
      one: '$count delmål klart totalt',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total uppgifter klara',
      one: '$completed/$total uppgift klar',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'Öppna spår';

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
  String get financeTitle => 'Ekonomi';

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
  String financeAlertLockedCategory(String category, int level) {
    return 'Utgifter i $category hör till nivå $level — de kan bromsa målen för den här nivån.';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'Ekonomitrappan · Nivå $level';
  }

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
  String financeCreditStatus(String status) {
    return 'Kredit — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return 'Debet — $status';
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
  String financeSummaryTitle(String month) {
    return '$month · inte spenderat';
  }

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
  String get financeDeleteTransactionTitle => 'Radera transaktion?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount. XP:n den gav tas också bort.';
  }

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
  String financeCategoryLockedTooltip(int level) {
    return 'Del av nivå $level';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category är en kategori för nivå $level';
  }

  @override
  String get financeCapReachedTitle => 'Månadstaket är nått';

  @override
  String financeLockedCategoryBody(int level) {
    return 'På nivå $level fokuserar trappan på det nödvändiga. Det går bra att logga det här — det räknas bara mot den här nivåns mål.';
  }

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
  String get financeOnboardingLabel => 'Ekonomistart';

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
  String get habitsTodaysMomentum => 'Dagens momentum';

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
  String get habitsCompletedToday => 'Klar idag ✓';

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
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · vilodag';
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
  String get healthDailyTargets => 'Dagliga mål';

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
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · $protein g protein';
  }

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
  String get healthFoodFromLibrary => 'Från biblioteket';

  @override
  String get healthFoodManual => 'Manuellt';

  @override
  String get healthMeal => 'Måltid';

  @override
  String get healthAddToLog => 'Lägg till i loggen';

  @override
  String get healthSearchFoods => 'Sök livsmedel';

  @override
  String get healthRegionAll => 'Alla';

  @override
  String get healthFoodNoMatches =>
      'Inga träffar. Byt till Manuellt för att lägga till något eget.';

  @override
  String get healthFoodPickRequired =>
      'Välj ett livsmedel eller använd Manuellt';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · $protein g protein · $serving';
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
  String get healthRegionGlobal => 'Globalt';

  @override
  String get healthRegionSouthAsian => 'Sydasiatiskt';

  @override
  String get healthRegionEastAsian => 'Östasiatiskt';

  @override
  String get healthRegionMediterranean => 'Medelhavet';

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
  String get categoryCustom => 'Egna';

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
  String get sharedBackToDashboard => 'Tillbaka till start';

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
  String sharedLevelUpBanner(int level) {
    return 'NY NIVÅ! Du har nått nivå $level.';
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
  String get profileGuest => 'Gäst';

  @override
  String get profileXpByCategory => 'XP per kategori';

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
  String get questsScreenTitle => 'Egna uppdrag';

  @override
  String get questsEmptyHint =>
      'Inga egna uppdrag än. Skapa ett för att börja tjäna XP.';

  @override
  String get questsArchivedHeader => 'Arkiverade';

  @override
  String get questsNewQuestButton => 'Nytt uppdrag';

  @override
  String get questsSummaryTitle => 'Skapa din egen uppdragskedja';

  @override
  String get questsSummaryBody =>
      'Sätt upp ett personligt mål, dela upp varje nivå i delmål och gå upp i nivå genom att klara dem. Fem nivåer fullbordar ett uppdrag.';

  @override
  String get questsActiveQuestsStat => 'Aktiva uppdrag';

  @override
  String get questsCompletedMilestonesStat => 'Klara delmål';

  @override
  String questsCardStatusCompleted(int level) {
    return 'Slutfört · Nivå $level';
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
      other: '$completed/$total delmål',
      one: '$completed/$total delmål',
    );
    return 'Nivå $level/$maxLevel · $_temp0';
  }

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
  String get questsNoMilestonesHint =>
      'Inga delmål för den här nivån än. Lägg till ett ovan.';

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
  String get questsRestoreQuestButton => 'Återställ uppdrag';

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
  String get questsOptionalHint => 'Valfritt';

  @override
  String get questsSaveChangesButton => 'Spara ändringar';

  @override
  String get questsCreateQuestButton => 'Skapa uppdrag';
}
