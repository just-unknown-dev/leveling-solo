// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonDone => 'Done';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonNotNow => 'Not now';

  @override
  String get commonAllow => 'Allow';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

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
    return '$count min';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '$count week',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => 'Something went wrong. Please try again.';

  @override
  String get dashboardFocusLanesTitle => 'Focus lanes';

  @override
  String get dashboardFocusLanesSubtitle =>
      'Choose the area that needs attention today and keep the rest moving in parallel.';

  @override
  String dashboardWelcomeBack(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get dashboardDefaultName => 'Hero';

  @override
  String get dashboardHeaderTagline =>
      'A lighter workspace for building momentum across every lane.';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name is $xpLeft XP from level $nextLevel. One clean push across any lane gets you there right now.';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return 'All lanes are green, $name. Level $level fully operational — $xpLeft XP until the next milestone. Use the surplus to go deeper.';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return 'Habit stack complete, $name. $kcalLeft kcal left to log closes the health lane — $xpLeft XP still waiting at level $level.';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return 'Habits locked in, $name. Flip the finance lane positive and you pocket the XP — $xpLeft to level $nextLevel.';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return 'Habits clear, $name. Open a custom quest to push the fourth lane and accelerate the $xpLeft XP climb.';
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
      other: '$remaining habits left',
      one: '$remaining habit left',
    );
    return '$_temp0, $name. Level $level is $xpLeft XP from the next — close the stack and let momentum carry the other lanes.';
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
      other: '$remaining habits',
      one: '$remaining habit',
    );
    return '$name has $_temp0 still open today. At level $level, every consistent rep moves the XP counter — $xpLeft to go.';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return 'Recover the month, $name — the finance gap is the clearest win right now. $xpLeft XP to level $nextLevel and the lane metrics compound fast once the trend turns positive.';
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
      other: '$count milestones done',
      one: '$count milestone done',
    );
    return '$_temp0, $name. Keep the quest chain moving alongside your habits — $xpLeft XP left at level $level.';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name is level $level. $xpLeft XP to the next — today is about clean execution across every lane. Stack them one at a time.';
  }

  @override
  String get dashboardSnapshotTitle => 'Snapshot';

  @override
  String get dashboardSnapshotSubtitle =>
      'A quick read on the systems currently moving.';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '$completed/$total completed today';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal tracked';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '$amount net this month';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests active quests',
      one: '$quests active quest',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '$milestones milestones finished',
      one: '$milestones milestone finished',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '$amount net';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quests active',
      one: '$count quest active',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => 'All habits completed';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return 'Finish: $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '$completed/$total done today';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits remaining today',
      one: '$count habit remaining today',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => 'Plan tomorrow habit stack';

  @override
  String get dashboardTaskCompleteRemainingHabits =>
      'Complete all remaining habits';

  @override
  String get dashboardTaskCalorieTargetReached => 'Calorie target reached';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'Log about $kcal kcal more';
  }

  @override
  String get dashboardTaskNoFoodYet => 'No food entries yet today';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count food entries today',
      one: '$count food entry today',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity => 'Log your first activity today';

  @override
  String dashboardTaskActivityStreak(int count) {
    return 'Activity streak: $count logged today';
  }

  @override
  String get dashboardTaskMovementSubtitle =>
      'Movement log keeps health XP compounding';

  @override
  String get dashboardTaskLogFirstTransaction =>
      'Log today\'s first transaction';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Today: $count transactions tracked',
      one: 'Today: $count transaction tracked',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle =>
      'Daily capture keeps your budget accurate';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get dashboardTaskStayInSurplus => 'Stay in surplus this month';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return 'Recover $amount to break even';
  }

  @override
  String get dashboardTaskCreateQuest => 'Create a quest for today';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return 'Advance: $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active quests',
      one: '$count active quest',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone =>
      'Complete one open milestone';

  @override
  String get dashboardTaskAllMilestonesComplete => 'All milestones complete';

  @override
  String get dashboardTaskAddMilestones => 'Add milestones to your quest';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count milestones completed total',
      one: '$count milestone completed total',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total tasks complete',
      one: '$completed/$total task complete',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'Open lane';

  @override
  String get financeKindIncome => 'Income';

  @override
  String get financeKindExpense => 'Expense';

  @override
  String get financeKindTransfer => 'Savings';

  @override
  String get financeCategorySalary => 'Salary';

  @override
  String get financeCategoryBusiness => 'Business';

  @override
  String get financeCategoryInvestment => 'Investment';

  @override
  String get financeCategoryGift => 'Gift';

  @override
  String get financeCategoryFood => 'Food';

  @override
  String get financeCategoryHousing => 'Housing';

  @override
  String get financeCategoryTransport => 'Transport';

  @override
  String get financeCategoryBills => 'Bills';

  @override
  String get financeCategoryShopping => 'Shopping';

  @override
  String get financeCategoryHealth => 'Health';

  @override
  String get financeCategoryFun => 'Fun';

  @override
  String get financeCategoryEducation => 'Education';

  @override
  String get financeCategoryOther => 'Other';

  @override
  String get financeCategorySavings => 'Savings & investing';

  @override
  String get financeTitle => 'Finances';

  @override
  String get financeSettingsTitle => 'Budget & currency';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category is over its cap ($spent / $cap).';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category is close to its cap ($spent / $cap).';
  }

  @override
  String get financeAlertSpendingAboveIncome =>
      'You have spent more than you earned this month.';

  @override
  String financeAlertLockedCategory(String category, int level) {
    return '$category spending belongs to Level $level — it may slow this level\'s goals.';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'Money path · Level $level';
  }

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Log money on $days+ days a month',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return 'Keep $percent%+ of income unspent';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return 'Save at least $amount a month';
  }

  @override
  String get financeCriteriaCaps => 'Stay within every category cap';

  @override
  String get financeCriteriaTransfer =>
      'Move money into savings or investments';

  @override
  String get financeCriteriaPassiveIncome =>
      'Investment income covers a month of essentials';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'To reach Level $level: $months months in a row with',
      one: 'To reach Level $level: $months month in a row with',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return 'Your first full month counts — checked when $month begins.';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count/$total qualifying months in a row (last checked: $date).',
      one: '$count/$total qualifying month in a row (last checked: $date).',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'Money level up! Now Level $level.';
  }

  @override
  String financeClaimLevel(int level) {
    return 'Claim Level $level';
  }

  @override
  String financeCreditStatus(String status) {
    return 'Credit — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return 'Debit — $status';
  }

  @override
  String get financeBreakdownTitle => 'Where it goes';

  @override
  String get financeAllTags => 'All tags';

  @override
  String get financeNoSpendingThisMonth => 'No spending logged this month yet.';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent%)';
  }

  @override
  String get financeTopSpendingTags => 'Top spending tags';

  @override
  String get financeIncomeVsSpending => 'Income vs spending';

  @override
  String financeSummaryTitle(String month) {
    return '$month · not spent';
  }

  @override
  String get financePreviousMonth => 'Previous month';

  @override
  String get financeNextMonth => 'Next month';

  @override
  String get financeStatIncome => 'Income';

  @override
  String get financeStatSpent => 'Spent';

  @override
  String get financeStatSaved => 'Saved / invested';

  @override
  String get financeSpendingBudget => 'Spending budget';

  @override
  String get financeSavingsGoal => 'Savings goal';

  @override
  String get financeBackToThisMonth => 'Back to this month';

  @override
  String get financeDeleteTransactionTitle => 'Delete transaction?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount. The XP it earned is removed too.';
  }

  @override
  String get financeNoTransactions => 'No transactions logged yet.';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'No transactions found for tag \"$tag\".';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'Could not detect a currency for this device region. Choose one below.';

  @override
  String financeCurrencySetFromRegion(String code) {
    return 'Currency set to $code based on your device region.';
  }

  @override
  String get financeMonthlySpendingBudget => 'Monthly spending budget';

  @override
  String get financeMonthlySavingsGoal => 'Monthly savings goal';

  @override
  String get financeSavingsAboveBudgetWarning =>
      'Your savings goal is higher than your spending budget — double-check both.';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return 'Currency · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      'Changing it relabels targets only — past transactions keep the currency they were logged in.';

  @override
  String get financeUseDeviceRegion => 'Use device region';

  @override
  String get financeAddTransactionTitle => 'Add transaction';

  @override
  String get financeTransferExplainer =>
      'Money moved into savings, deposits or investments. It is not spending — it counts toward what you keep.';

  @override
  String get financeAmountLabel => 'Amount';

  @override
  String get financeAmountWholeError => 'Enter a whole amount';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'Enter an amount with up to $digits decimals',
      one: 'Enter an amount with up to $digits decimal',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => 'Enter an amount above zero';

  @override
  String get financeCategoryLabel => 'Category';

  @override
  String get financeSubcategoryLabel => 'Subcategory';

  @override
  String get financePopularTags => 'Popular tags';

  @override
  String get financeCustomTagLabel => 'Custom tag';

  @override
  String get financeCustomTagHint => 'e.g. team lunch';

  @override
  String get financeNoteLabel => 'Note (optional)';

  @override
  String get financeNoteHint => 'e.g. Lunch with team';

  @override
  String get financeAddIncome => 'Add income';

  @override
  String get financeAddExpense => 'Add expense';

  @override
  String get financeAddSavings => 'Add savings';

  @override
  String financeCategoryLockedTooltip(int level) {
    return 'Part of Level $level';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category is a Level $level category';
  }

  @override
  String get financeCapReachedTitle => 'Monthly cap reached';

  @override
  String financeLockedCategoryBody(int level) {
    return 'At Level $level the path focuses on essentials. Logging this is fine — it just counts against this level\'s goals.';
  }

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '$category has a monthly cap of $cap at Level $level, and this entry goes over it. Staying within caps is part of earning the next level.';
  }

  @override
  String get financeCapReview => 'Review';

  @override
  String get financeCapLogAnyway => 'Log anyway';

  @override
  String get financeEnterValidAmount => 'Enter a valid amount';

  @override
  String get financeOnboardingLabel => 'Finance Onboarding';

  @override
  String get financeOnboardingHeadline => 'Set your baseline in 60 seconds';

  @override
  String get financeOnboardingIntro =>
      'Your starting level weighs your monthly income (60%) and bank balance (40%), adjusted for what money buys where you live. It only sets your starting lane — every level after that is earned from your logged months.';

  @override
  String get financeOnboardingCurrencyChanged =>
      'Currency changed. Enter income and balance again to refresh your recommended starting level.';

  @override
  String get financeChooseCurrency => 'Choose your currency';

  @override
  String get financeMonthlyIncome => 'Monthly income';

  @override
  String get financeMonthlyIncomeHint => 'e.g. 50,000';

  @override
  String get financeBankBalance => 'Current bank balance';

  @override
  String get financeBankBalanceHint => 'e.g. 1,20,000';

  @override
  String get financeOnboardingStart => 'Start my financial journey';

  @override
  String get financeOnboardingSkip => 'Skip for now (start at level 1)';

  @override
  String get financeOnboardingNextLevelsNote =>
      'Next levels are earned from your logged months: tracking, savings rate and staying within caps.';

  @override
  String get habitsScreenTitle => 'Habits';

  @override
  String get habitsNewHabitButton => 'New habit';

  @override
  String get habitsTodaysMomentum => 'Today\'s momentum';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total habits due today completed',
      one: '$done of $total habit due today completed',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle => 'Start with one too-easy-to-fail habit';

  @override
  String get habitsEmptyBody =>
      'Scale it to under 2 minutes. Consistency beats intensity.';

  @override
  String get habitsDetailTitle => 'Habit';

  @override
  String get habitsNotFound => 'Habit not found';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'Level $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Current streak (weeks)',
      'other': 'Current streak (days)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Longest streak (weeks)',
      'other': 'Longest streak (days)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'Level progress';

  @override
  String get habitsMaxLevelNote => 'Max level — protect the streak.';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '$count week',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack => 'Leveled up! New challenge unlocked.';

  @override
  String habitsLevelUpButton(int level) {
    return 'Level up to Lv$level';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'Missed twice — drop to Lv$level';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Drop to Lv$level';
  }

  @override
  String get habitsIfThenTitle => 'If-Then fallback';

  @override
  String get habitsCompleteForToday => 'Complete for today';

  @override
  String get habitsCompletedToday => 'Completed today ✓';

  @override
  String get habitsArchiveHabit => 'Archive habit';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'Drop to Level $level?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      'A smaller habit you keep beats a big one you skip. Level progress restarts; XP you earned stays.';

  @override
  String get habitsDropLevelConfirm => 'Drop a level';

  @override
  String get habitsLevelPathTitle => 'The level path';

  @override
  String get habitsEditorTitleNew => 'New habit';

  @override
  String get habitsEditorTitleEdit => 'Edit habit';

  @override
  String get habitsNameLabel => 'Habit name';

  @override
  String get habitsNameHint => 'e.g. 1 push-up after waking';

  @override
  String get habitsNameRequired => 'Give it a name';

  @override
  String get habitsCategoryLabel => 'Category';

  @override
  String get habitsScheduleLabel => 'Schedule';

  @override
  String get habitsScheduleDaily => 'Daily';

  @override
  String get habitsSchedulePerWeek => 'Per week';

  @override
  String get habitsScheduleWeekdays => 'Weekdays';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times× a week',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne =>
      'Every habit starts at level 1 — level up by keeping it.';

  @override
  String get habitsTargetMinutesLabel => 'Target minutes';

  @override
  String get habitsAnchorLabel => 'Anchor (habit stacking)';

  @override
  String get habitsAnchorHint => 'After I pour my morning coffee…';

  @override
  String get habitsIfThenLabel => 'If-Then fallback plan';

  @override
  String get habitsIfThenHint =>
      'If I am traveling, then I will do 10 air squats.';

  @override
  String get habitsAddReminder => 'Add a reminder';

  @override
  String habitsReminderAt(String time) {
    return 'Reminder at $time';
  }

  @override
  String get habitsSaveChanges => 'Save changes';

  @override
  String get habitsCreateHabit => 'Create habit';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Lv$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days streak',
      one: '$count day streak',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks streak',
      one: '$count week streak',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · rest day';
  }

  @override
  String get habitsReadyToLevelUp => 'Ready to level up';

  @override
  String get habitsNudgeMissedTwice =>
      'Missed twice — drop a level instead of quitting.';

  @override
  String get habitsNudgeMissedOnce => 'Missed once — never miss twice.';

  @override
  String get habitsHistoryTitle => 'History';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done completions in the last $weeks weeks',
      one: '$done completion in the last $weeks weeks',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => 'Done';

  @override
  String get habitsLegendNotDone => 'Not done';

  @override
  String get habitsLegendRestDay => 'Rest day';

  @override
  String get habitsScheduleEveryDay => 'Every day';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Hit $times× a week for $periods weeks in a row. One miss is forgiven; two in a row reset progress.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Complete $periods scheduled days in a row. One miss is forgiven; two in a row reset progress.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'Complete it $periods days in a row. One miss is forgiven; two in a row reset progress.',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'Fitness';

  @override
  String get habitsCategoryLearning => 'Focus & Learning';

  @override
  String get habitsCategoryMindfulness => 'Mindfulness';

  @override
  String get habitsCategoryOrganization => 'Organization';

  @override
  String get habitsLevel1Title => 'Micro-Habits';

  @override
  String get habitsLevel1Goal =>
      'Build the identity without relying on willpower. Under 2 minutes.';

  @override
  String get habitsLevel1Activity =>
      'Scale the habit to its absolute minimum — 1 push-up, 1 page, 3 breaths, clear 1 item.';

  @override
  String get habitsLevel2Title => 'Anchor & Stack';

  @override
  String get habitsLevel2Goal =>
      'Link a 5-10 minute habit to an existing automatic routine.';

  @override
  String get habitsLevel2Activity =>
      'Use habit stacking: \"After I [anchor], I will [new habit].\" 5-10 minutes.';

  @override
  String get habitsLevel3Title => 'Deep Focus Block';

  @override
  String get habitsLevel3Goal =>
      'Expand into a meaningful 20-30 minute, distraction-free block.';

  @override
  String get habitsLevel3Activity =>
      'Protect a 20-30 minute timed block with notifications off before the clock starts.';

  @override
  String get habitsLevel4Title => 'The Boss Fight';

  @override
  String get habitsLevel4Goal =>
      'Scale to full capacity with tracking and an if-then fallback.';

  @override
  String get habitsLevel4Activity =>
      'Run a full 45-60 minute session. Add an \"If-Then\" plan so the habit survives chaos.';

  @override
  String get habitsReminderTitle => 'Keep your streak alive 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'Remove reminder';

  @override
  String get healthTitle => 'Health';

  @override
  String get healthDailyTargets => 'Daily targets';

  @override
  String get healthTodaysNutrition => 'Today\'s nutrition';

  @override
  String get healthCalories => 'Calories';

  @override
  String get healthProtein => 'Protein';

  @override
  String get healthCarbs => 'Carbs';

  @override
  String get healthFat => 'Fat';

  @override
  String get healthAddFood => 'Add food';

  @override
  String get healthNoFoodToday => 'No food logged yet today.';

  @override
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · ${protein}g protein';
  }

  @override
  String healthActivityCardTitle(int level) {
    return 'Activity · Level $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count this week',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target qualifying days · $rule',
      one: '$progress / $target qualifying day · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return 'Activity level up! Now Level $level.';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'Level up to Level $level';
  }

  @override
  String get healthLogActivity => 'Log activity';

  @override
  String get healthNoActivity => 'No activity sessions logged yet.';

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
  String get healthFoodFromLibrary => 'From library';

  @override
  String get healthFoodManual => 'Manual';

  @override
  String get healthMeal => 'Meal';

  @override
  String get healthAddToLog => 'Add to log';

  @override
  String get healthSearchFoods => 'Search foods';

  @override
  String get healthRegionAll => 'All';

  @override
  String get healthFoodNoMatches =>
      'No matches. Switch to Manual to add a custom item.';

  @override
  String get healthFoodPickRequired => 'Pick a food or use Manual entry';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · ${protein}g protein · $serving';
  }

  @override
  String get healthFoodName => 'Food name';

  @override
  String get healthFoodNameHint => 'e.g. Grilled chicken bowl';

  @override
  String get healthFoodNameRequired => 'Give it a name';

  @override
  String get healthProteinGrams => 'Protein (g)';

  @override
  String get healthCarbsGrams => 'Carbs (g)';

  @override
  String get healthFatGrams => 'Fat (g)';

  @override
  String get healthActivity => 'Activity';

  @override
  String get healthActivityLabelOptional => 'Label (optional)';

  @override
  String get healthActivityLabelHint => 'e.g. Morning park loop';

  @override
  String get healthDuration => 'Duration';

  @override
  String get healthSessionQualifies =>
      'Counts toward your activity level progress.';

  @override
  String healthSessionTip(int minutes) {
    return 'Tip: $minutes+ minutes counts toward level progress.';
  }

  @override
  String get healthIntensity => 'Intensity';

  @override
  String get healthNotesOptional => 'Notes (optional)';

  @override
  String get healthLogSession => 'Log session';

  @override
  String get healthDailyCalories => 'Daily calories';

  @override
  String get healthDailyProtein => 'Daily protein';

  @override
  String get healthSaveTargets => 'Save targets';

  @override
  String get healthMealBreakfast => 'Breakfast';

  @override
  String get healthMealLunch => 'Lunch';

  @override
  String get healthMealDinner => 'Dinner';

  @override
  String get healthMealSnack => 'Snack';

  @override
  String get healthActivityTypeWalking => 'Walking';

  @override
  String get healthActivityTypeRunning => 'Running';

  @override
  String get healthActivityTypeCycling => 'Cycling';

  @override
  String get healthActivityTypeSwimming => 'Swimming';

  @override
  String get healthActivityTypeStrength => 'Strength';

  @override
  String get healthActivityTypeMobility => 'Mobility';

  @override
  String get healthActivityTypeSports => 'Sports';

  @override
  String get healthActivityTypeOther => 'Other';

  @override
  String get healthIntensityLight => 'Light';

  @override
  String get healthIntensityModerate => 'Moderate';

  @override
  String get healthIntensityVigorous => 'Vigorous';

  @override
  String get healthRegionGlobal => 'Global';

  @override
  String get healthRegionSouthAsian => 'South Asian';

  @override
  String get healthRegionEastAsian => 'East Asian';

  @override
  String get healthRegionMediterranean => 'Mediterranean';

  @override
  String get healthActivityLevel1Title => 'Foundation & Habit Building';

  @override
  String get healthActivityLevel1Focus =>
      'Break sedentary patterns: 10-15 min daily walks, activity snacks, movement by design.';

  @override
  String get healthActivityLevel1Rule =>
      'Move on 7 qualifying days, then level up.';

  @override
  String get healthActivityLevel2Title => 'Building Aerobic Base';

  @override
  String get healthActivityLevel2Focus =>
      'Brisk walking 20-30 min, 4-5 days/week; add low-impact swimming or cycling.';

  @override
  String get healthActivityLevel2Rule =>
      'Sustain the aerobic base for 14 qualifying days.';

  @override
  String get healthActivityLevel3Title => 'Functional Strength';

  @override
  String get healthActivityLevel3Focus =>
      'Bodyweight circuits 2-3 days/week: squats, incline push-ups, glute bridges, planks.';

  @override
  String get healthActivityLevel3Rule =>
      'Hold the cardio + strength mix for 20 qualifying days.';

  @override
  String get healthActivityLevel4Title => 'Health Optimization Zone';

  @override
  String get healthActivityLevel4Focus =>
      '150 min moderate cardio/week + 2 full-body strength sessions.';

  @override
  String get healthActivityLevel4Rule =>
      'Optimization is ongoing — protect the routine.';

  @override
  String get appDataResetNotice =>
      'Data on this device could not be read, so it was reset. If you use an account, your progress is being restored from your backup.';

  @override
  String get appSaveFailedNotice =>
      'Your latest changes could not be saved on this device. Check free storage space.';

  @override
  String get appStartingUp => 'Starting up...';

  @override
  String get appStartupFailed => 'Startup failed';

  @override
  String get appUnknownError => 'Unknown error';

  @override
  String get appHabitNotFound => 'Habit not found.';

  @override
  String get appQuestNotFound => 'Quest not found.';

  @override
  String get categoryFinances => 'Finances';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryHabits => 'Habits';

  @override
  String get categoryCustom => 'Custom';

  @override
  String get categoryFinancesTagline => 'Stability to wealth';

  @override
  String get categoryHealthTagline => 'Food & physical activity';

  @override
  String get categoryHabitsTagline => 'Build identity, beat resistance';

  @override
  String get categoryCustomTagline => 'Your own quests';

  @override
  String get rankAwakened => 'Awakened';

  @override
  String get rankSeeker => 'Seeker';

  @override
  String get rankAdept => 'Adept';

  @override
  String get rankVeteran => 'Veteran';

  @override
  String get rankElite => 'Elite';

  @override
  String get rankSovereign => 'Sovereign';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letter-rank · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return '$letter-rank at level $level';
  }

  @override
  String get sharedNotFoundTitle => 'Not found';

  @override
  String get sharedPageNotFound => 'This page does not exist.';

  @override
  String get sharedBackToDashboard => 'Back to dashboard';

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
    return 'LEVEL UP! You reached Level $level.';
  }

  @override
  String get notifyAllowRemindersTitle => 'Allow reminders?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName only sends the reminders you set, at the time you choose. Nothing else.';
  }

  @override
  String get notifyPermissionDenied =>
      'Notifications are off. You can turn them on in system settings.';

  @override
  String get notifyChannelHabitsName => 'Habit reminders';

  @override
  String get notifyChannelHabitsDescription =>
      'Nudges to keep your streak alive';

  @override
  String get authNeedsConnection =>
      'Accounts need an internet connection. Try again later.';

  @override
  String get authGoogleFailed => 'Google sign-in failed. Please try again.';

  @override
  String get authInvalidEmail => 'That email address looks invalid.';

  @override
  String get authWrongCredentials => 'Email or password is incorrect.';

  @override
  String get authEmailInUse => 'An account already uses that email.';

  @override
  String get authWeakPassword => 'Use a password with at least 6 characters.';

  @override
  String get authRecentLogin => 'Please sign in again to continue.';

  @override
  String get authNetworkFailed => 'No connection. Try again when online.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Wait a moment and retry.';

  @override
  String get authFailed => 'Authentication failed.';

  @override
  String get authLocalHero => 'Local hero';

  @override
  String get authGuestHero => 'Guest hero';

  @override
  String get authIntro =>
      'Sign in to back up your progress and use it on all your devices. Everything you logged as a guest is kept.';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPleaseWait => 'Please wait…';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authHaveAccount => 'I already have an account';

  @override
  String get authCreateNewAccount => 'Create a new account';

  @override
  String get authAccountsUnavailable =>
      'Accounts are unavailable right now. You can keep using the app — progress is saved on this device.';

  @override
  String get authContinueAsGuest => 'Continue as guest';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileDefaultName => 'Hero';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileXpByCategory => 'XP by category';

  @override
  String get profileAccountSubtitleSignedIn =>
      'Backup, sign out, delete account';

  @override
  String get profileAccountSubtitleGuest => 'Sign in to back up your progress';

  @override
  String get accountTitle => 'Account & sync';

  @override
  String get accountDeleteTitle => 'Delete account';

  @override
  String get accountSignInOrCreate => 'Sign in or create an account';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutConfirmTitle => 'Sign out?';

  @override
  String get accountSignOutConfirmBody =>
      'Your progress stays in your account. This device is cleared and starts a new guest session.';

  @override
  String get accountSignedOut => 'Signed out.';

  @override
  String get accountSignedIn => 'Signed in';

  @override
  String get accountBackedUpToAccount =>
      'Your progress is backed up to your account.';

  @override
  String get accountGuest => 'Guest';

  @override
  String get accountGuestCloudBody =>
      'Progress is backed up to this guest session. Sign in to keep it if you reinstall or switch devices.';

  @override
  String get accountGuestLocalTitle => 'Guest (this device only)';

  @override
  String get accountGuestLocalBody => 'Progress is saved on this device.';

  @override
  String get accountSyncOff =>
      'Sync is off — progress is saved on this device.';

  @override
  String get accountSyncOffline =>
      'Offline — changes will upload when you reconnect.';

  @override
  String get accountSyncing => 'Syncing…';

  @override
  String get accountUpToDate => 'Up to date.';

  @override
  String accountUpToDateAt(String time) {
    return 'Up to date · $time';
  }

  @override
  String get accountSyncError =>
      'Some changes have not uploaded yet — retrying automatically.';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountDeleteConfirmTitle => 'Delete account and data?';

  @override
  String get accountDeleteConfirmBody =>
      'This permanently deletes your account and everything you logged — habits, health, finances, quests and XP — from the cloud and this device. It cannot be undone.';

  @override
  String get accountDeleteGoogleReauth =>
      'You will be asked to sign in with Google again to confirm.';

  @override
  String get accountConfirmPassword => 'Confirm your password';

  @override
  String get accountDeleteForever => 'Delete forever';

  @override
  String get accountDeleted => 'Your account and data were deleted.';

  @override
  String get accountDeleteFailed => 'Deletion failed. Please try again.';

  @override
  String get accountDeleteDescription =>
      'Removes your account and all data you logged, from the cloud and this device.';

  @override
  String get accountDeleteButton => 'Delete account and data';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get questsScreenTitle => 'Custom';

  @override
  String get questsEmptyHint =>
      'No custom quests yet. Create one to start earning XP.';

  @override
  String get questsArchivedHeader => 'Archived';

  @override
  String get questsNewQuestButton => 'New quest';

  @override
  String get questsSummaryTitle => 'Design your own questline';

  @override
  String get questsSummaryBody =>
      'Create a personal objective, break each level into milestones, and level it up by finishing them. Five levels complete a quest.';

  @override
  String get questsActiveQuestsStat => 'Active quests';

  @override
  String get questsCompletedMilestonesStat => 'Completed milestones';

  @override
  String questsCardStatusCompleted(int level) {
    return 'Completed · Level $level';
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
      other: '$completed/$total milestones',
      one: '$completed/$total milestone',
    );
    return 'Level $level/$maxLevel · $_temp0';
  }

  @override
  String get questsDetailTitle => 'Quest details';

  @override
  String get questsNotFound => 'Quest not found';

  @override
  String get questsDeleteDialogTitle => 'Delete quest?';

  @override
  String questsDeleteDialogBody(String title) {
    return 'This removes \"$title\", all of its milestones and the XP they earned.';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'Quest level up! Level $level — add its milestones.';
  }

  @override
  String get questsCompleteToast => 'Quest complete! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'Level $level milestones';
  }

  @override
  String get questsAddMilestoneLabel => 'Add milestone';

  @override
  String get questsNoMilestonesHint =>
      'No milestones for this level yet. Add one above.';

  @override
  String get questsEarlierLevelsHeader => 'Earlier levels';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Quest complete on $dateString.';
  }

  @override
  String get questsFinalLevelRequirement =>
      'Final level: finish every milestone to complete the quest.';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'Finish every Level $level milestone to reach Level $nextLevel.';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'Level $level of $maxLevel';
  }

  @override
  String get questsCompletedButton => 'Completed';

  @override
  String get questsCompleteQuestButton => 'Complete quest';

  @override
  String get questsLevelUpButton => 'Level up';

  @override
  String get questsRestoreQuestButton => 'Restore quest';

  @override
  String get questsArchiveQuestButton => 'Archive quest';

  @override
  String get questsDeleteQuestButton => 'Delete quest';

  @override
  String get questsRenameMilestoneTitle => 'Rename milestone';

  @override
  String get questsMilestoneTitleLabel => 'Milestone title';

  @override
  String get questsEditorEditTitle => 'Edit quest';

  @override
  String get questsEditorNewTitle => 'New quest';

  @override
  String get questsTitleLabel => 'Quest title';

  @override
  String get questsTitleHint => 'e.g. Learn guitar solos';

  @override
  String get questsTitleRequired => 'Give the quest a title';

  @override
  String get questsDescriptionLabel => 'Description';

  @override
  String get questsDescriptionHint => 'What does success look like?';

  @override
  String get questsEditorMilestonesHelp =>
      'Finish all of them to reach level 2. You add the next level\'s milestones when you get there.';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'Milestone $number';
  }

  @override
  String get questsOptionalHint => 'Optional';

  @override
  String get questsSaveChangesButton => 'Save changes';

  @override
  String get questsCreateQuestButton => 'Create quest';
}
