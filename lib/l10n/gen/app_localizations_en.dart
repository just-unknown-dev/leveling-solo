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
  String get commonClose => 'Close';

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
  String get financeCapReachedTitle => 'Monthly cap reached';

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
    return 'Level up to Lv $level';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'Missed twice — drop to Lv $level';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Drop to Lv $level';
  }

  @override
  String get habitsIfThenTitle => 'If-Then fallback';

  @override
  String get habitsCompleteForToday => 'Complete today';

  @override
  String get habitsCompletedToday => 'Done today';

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
    return 'Lv $level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '$count-day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-week streak',
      one: '$count-week streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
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
  String get categoryFinances => 'Money';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryHabits => 'Habits';

  @override
  String get categoryCustom => 'Quests';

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
  String get questsScreenTitle => 'Quests';

  @override
  String get questsArchivedHeader => 'Archived';

  @override
  String get questsNewQuestButton => 'New quest';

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
  String get questsEarlierLevelsHeader => 'Earlier levels';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv $level · $title';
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
  String get questsSaveChangesButton => 'Save changes';

  @override
  String get questsCreateQuestButton => 'Create quest';

  @override
  String get navToday => 'Today';

  @override
  String get navHabits => 'Habits';

  @override
  String get navHealth => 'Health';

  @override
  String get navMoney => 'Money';

  @override
  String get navQuests => 'Quests';

  @override
  String get undoAction => 'Undo';

  @override
  String appRankGemLabel(String letter) {
    return '$letter-rank';
  }

  @override
  String get appBackToToday => 'Back to Today';

  @override
  String get habitsDisciplineLabel => 'Discipline';

  @override
  String habitsTodayDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return 'Complete $name';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, done today';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'done $count times this week',
      two: 'done twice this week',
      one: 'done once this week',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '$name done for today';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '$name archived';
  }

  @override
  String get habitsMoreOptions => 'More options';

  @override
  String get habitsFewerTimesPerWeek => 'Fewer times a week';

  @override
  String get habitsMoreTimesPerWeek => 'More times a week';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Theme, sound and companion';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeNight => 'Night';

  @override
  String get settingsThemeDay => 'Day';

  @override
  String get settingsThemeHint =>
      'System follows your device\'s light or dark setting.';

  @override
  String get settingsFeedback => 'Sound and haptics';

  @override
  String get settingsSound => 'Sound effects';

  @override
  String get settingsSoundHint => 'Soft sounds when you finish something.';

  @override
  String get settingsSoundWebNote => 'Sound isn\'t available on the web yet';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsHint => 'Gentle vibrations on taps and rewards.';

  @override
  String get settingsCompanion => 'Companion';

  @override
  String settingsCompanionShow(String name) {
    return 'Show $name';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$name leaves one short, friendly line on some screens.';
  }

  @override
  String get settingsPipName => 'Companion\'s name';

  @override
  String get settingsPipNameHelper => 'Saves when you finish typing.';

  @override
  String settingsPipNameSaved(String name) {
    return '$name it is.';
  }

  @override
  String get settingsAccountSection => 'Account and privacy';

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

    return '$xpString XP to level $level';
  }

  @override
  String get profileXpByArea => 'XP by area';

  @override
  String get profileBadges => 'Badges';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned of $total';
  }

  @override
  String get profileBadgesSeeAll => 'See all';

  @override
  String get profileBadgesEmpty => 'Your first badge is one small step away.';

  @override
  String get profileShop => 'Shop';

  @override
  String get profileShopSubtitle => 'Spend motes on treats for your companion';

  @override
  String get achTitle => 'Achievements';

  @override
  String achEarnedCount(int earned, int total) {
    return '$earned of $total earned';
  }

  @override
  String get achTitleHint =>
      'Some badges come with a title. Tap one you\'ve earned to wear it.';

  @override
  String achCurrentTitle(String title) {
    return 'Your title: $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Earned $dateString';
  }

  @override
  String get achLocked => 'Locked';

  @override
  String achUnlocksTitle(String title) {
    return 'Title: $title';
  }

  @override
  String get achWearing => 'Your title';

  @override
  String get achUseTitle => 'Use as title';

  @override
  String get achRemoveTitle => 'Stop using title';

  @override
  String achTitleSet(String title) {
    return 'You\'re now $title.';
  }

  @override
  String get achTitleCleared => 'Title removed.';

  @override
  String get achTierBronze => 'Bronze';

  @override
  String get achTierSilver => 'Silver';

  @override
  String get achTierGold => 'Gold';

  @override
  String get achTierPlatinum => 'Platinum';

  @override
  String get achFirstHabitName => 'First step';

  @override
  String get achStreak7Name => 'Steady';

  @override
  String get achStreak30Name => 'Unbroken';

  @override
  String get achMeals50Name => 'Well fed';

  @override
  String get achMoves25Name => 'On the move';

  @override
  String get achSpends100Name => 'Bookkeeper';

  @override
  String get achMilestones10Name => 'Milestone maker';

  @override
  String get achQuestCompleteName => 'Quest complete';

  @override
  String achRankName(String letter) {
    return '$letter-rank';
  }

  @override
  String get achFirstBossName => 'Boss down';

  @override
  String get achBossHunterName => 'Boss hunter';

  @override
  String get achFirstPlayName => 'Play time';

  @override
  String get achFirstPurchaseName => 'First treasure';

  @override
  String get achFullyGrownName => 'Fully grown';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Complete $count habits.',
      one: 'Complete a habit for the first time.',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'Reach a streak of $count on any habit.';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Log $count meals.',
      one: 'Log a meal.',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Log $count activities that earn XP.',
      one: 'Log an activity that earns XP.',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Log $count transactions.',
      one: 'Log a transaction.',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reach $count quest milestones.',
      one: 'Reach a quest milestone.',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish $count quests.',
      one: 'Finish a quest.',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'Reach level $level.';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Defeat $count weekly bosses.',
      one: 'Defeat a weekly boss.',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finish $count rewarded games in the Grove.',
      one: 'Finish a rewarded game in the Grove.',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buy $count things in the shop.',
      one: 'Buy something in the shop.',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return 'Help your companion grow all the way: reach level $level.';
  }

  @override
  String get achTitleSteady => 'The Steady';

  @override
  String get achTitleUnbroken => 'The Unbroken';

  @override
  String get achTitlePathfinder => 'Pathfinder';

  @override
  String get achTitleBossbreaker => 'Bossbreaker';

  @override
  String get achTitleBossHunter => 'Boss Hunter';

  @override
  String get achTitleGroveKeeper => 'Grove Keeper';

  @override
  String get authOr => 'or';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authGuestNote => 'You can sign in any time from your profile.';

  @override
  String get accountStatus => 'Account';

  @override
  String get accountSync => 'Sync';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal left';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal over';
  }

  @override
  String get healthMealsToday => 'Today\'s meals';

  @override
  String get healthRecentSessions => 'Recent sessions';

  @override
  String healthDeleteTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String healthEntryRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get healthRecentFoods => 'Recent';

  @override
  String healthStepDown(String amount) {
    return 'Decrease by $amount';
  }

  @override
  String healthStepUp(String amount) {
    return 'Increase by $amount';
  }

  @override
  String get questsHudLabel => 'Questline';

  @override
  String get questsPipIntro =>
      'Quests are big goals split into small steps. Pick one to start, or make your own.';

  @override
  String get questsStartWithHeader => 'Start with';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps',
      one: '$steps step',
    );
    return '$levels levels · starts with $_temp0';
  }

  @override
  String get questsTemplateRunTitle => 'Run a 10K';

  @override
  String get questsTemplateRunStep1 => 'Run 2 km without stopping';

  @override
  String get questsTemplateRunStep2 => 'Go for three runs in one week';

  @override
  String get questsTemplateRunStep3 => 'Pick a date for your 10K';

  @override
  String get questsTemplateReadTitle => 'Read 12 books this year';

  @override
  String get questsTemplateReadStep1 => 'Choose your first book';

  @override
  String get questsTemplateReadStep2 => 'Read 20 pages a day for a week';

  @override
  String get questsTemplateReadStep3 => 'Finish your first book';

  @override
  String get questsTemplateFundTitle => 'Build a 3-month emergency fund';

  @override
  String get questsTemplateFundStep1 => 'Add up one month of essential costs';

  @override
  String get questsTemplateFundStep2 => 'Open a separate savings account';

  @override
  String get questsTemplateFundStep3 => 'Set up an automatic monthly transfer';

  @override
  String get questsCreateOwnButton => 'Create your own quest';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Lv $level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total milestones',
      one: '$done/$total milestone',
      zero: 'No milestones yet',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => 'Completed';

  @override
  String get questsCardReadyToLevelUp => 'Ready to level up';

  @override
  String get questsCardReadyToComplete => 'Ready to complete';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total milestones done',
      one: '$done of 1 milestone done',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'Level';

  @override
  String get questsQuestMenuTooltip => 'Quest options';

  @override
  String get questsMilestoneMenuTooltip => 'Milestone options';

  @override
  String get questsUnarchiveQuestButton => 'Unarchive quest';

  @override
  String get questsArchivedToast => 'Quest archived';

  @override
  String get questsDeletedToast => 'Quest deleted';

  @override
  String get questsMilestoneDeletedToast => 'Milestone deleted';

  @override
  String get questsArchivedNote =>
      'This quest is archived. Unarchive it to keep going.';

  @override
  String get questsNoMilestonesYet => 'No milestones for this level yet.';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'Up to $max milestones per level.';
  }

  @override
  String get questsRenameMilestoneAction => 'Rename';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'Remove milestone $number';
  }

  @override
  String get questsMilestoneRequired => 'Add at least one milestone';

  @override
  String get financeMoneyPathLabel => 'Money path';

  @override
  String get financeTipsLabel => 'Tips';

  @override
  String get financeLevelGuideTitle => 'Cards, loans and everyday spending';

  @override
  String financeCardsLoansStatus(String status) {
    return 'Cards & loans · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return 'Everyday spending · $status';
  }

  @override
  String get financeNotSpentLabel => 'Not spent';

  @override
  String get financeTransactionsTitle => 'Transactions';

  @override
  String financeTransactionDeleted(String label) {
    return '$label deleted';
  }

  @override
  String get financeDateLabel => 'Date';

  @override
  String get financeDateEarlier => 'Earlier';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Log up to $days days back',
      one: 'Log up to $days day back',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'Tags & note';

  @override
  String get financeBaselineTitle => 'Set your baseline';

  @override
  String get financeBaselineBody =>
      'Add your monthly income and bank balance to find your starting level. It takes a minute.';

  @override
  String get financeBaselineAction => 'Set baseline';

  @override
  String get financeOnboardingPrivacy =>
      'Your numbers stay on your device and in your private backup.';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return 'Starting targets: spend up to $budget and save $savings a month. You can change them any time.';
  }

  @override
  String get bossNameSnoozeSlime => 'Snooze Slime';

  @override
  String get bossNameDoomscrollWisp => 'Doomscroll Wisp';

  @override
  String get bossNameClutterGolem => 'Clutter Golem';

  @override
  String get bossNameImpulseImp => 'Impulse Imp';

  @override
  String get bossFlavourSnoozeSlime =>
      'It loves the snooze button a little too much.';

  @override
  String get bossFlavourDoomscrollWisp =>
      'It glows brighter with every “one more scroll”.';

  @override
  String get bossFlavourClutterGolem =>
      'A friendly heap of things that never got put away.';

  @override
  String get bossFlavourImpulseImp =>
      'It grabs coins for things you didn’t need.';

  @override
  String get bossSpriteSnoozeSlime =>
      'Snooze Slime, a sleepy slime in a nightcap';

  @override
  String get bossSpriteDoomscrollWisp =>
      'Doomscroll Wisp, a little wisp lit up by a phone';

  @override
  String get bossSpriteClutterGolem =>
      'Clutter Golem, a friendly pile of boxes and books';

  @override
  String get bossSpriteImpulseImp => 'Impulse Imp, a small imp hugging a coin';

  @override
  String get bossScreenLabel => 'Weekly boss';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: 'Last day',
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
    return 'Boss health $hp of $max';
  }

  @override
  String bossRule(int cap) {
    return 'Habits, meals, workouts and money you log this week all hit the boss, and finished quests and level-ups hit hardest. The boss takes at most $cap damage a day.';
  }

  @override
  String get bossLastHits => 'Last hits';

  @override
  String get bossNoHits =>
      'No hits yet. Finish a habit or log a meal to land the first one.';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, $damage damage';
  }

  @override
  String get bossHitHabit => 'Habit done';

  @override
  String get bossHitMeal => 'Meal logged';

  @override
  String get bossHitActivity => 'Activity';

  @override
  String get bossHitMoney => 'Money logged';

  @override
  String get bossHitMilestone => 'Milestone';

  @override
  String get bossHitLevelUp => 'Level up';

  @override
  String get bossHitQuest => 'Quest complete';

  @override
  String get bossHitOther => 'Progress';

  @override
  String get bossRewardTitle => 'Defeat it by Sunday';

  @override
  String bossRewardBody(int motes) {
    return '$motes motes. Your first boss, and your fourth, also earn a title.';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Defeated on $dateString';
  }

  @override
  String bossDefeatedBody(int motes) {
    return '+$motes motes for Pip’s grove. A new boss arrives on Monday.';
  }

  @override
  String get bossDefeatedBadge => 'Defeated';

  @override
  String get bossLastWeekLabel => 'Last week';

  @override
  String bossLastWeekBeaten(String name) {
    return 'You beat the $name.';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return 'The $name got away with $hp HP left. This week is a fresh start.';
  }

  @override
  String get shopScreenLabel => 'Shop';

  @override
  String get shopTitle => 'Treats for Pip';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count motes',
      one: '$count mote',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'Accessories';

  @override
  String get shopTabDecorations => 'Decorations';

  @override
  String get shopHint =>
      'Motes come from rewarded plays in Pip’s grove, achievements and the weekly boss. They never change your XP.';

  @override
  String get shopUnfundedTitle => 'A purchase is waiting for motes';

  @override
  String shopUnfundedBody(String items) {
    return 'Waiting for motes: $items. Purchases made on another device before there were enough motes unlock on their own once you have enough.';
  }

  @override
  String get shopStateWearing => 'Wearing';

  @override
  String get shopStateOwned => 'Owned';

  @override
  String get shopStateInGrove => 'In the grove';

  @override
  String get shopStateHidden => 'Hidden';

  @override
  String shopStateLocked(String letter) {
    return 'Unlocks at $letter-rank';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more motes',
      one: '$count more mote',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'Waiting for motes';

  @override
  String get shopItemBandana => 'Bandana';

  @override
  String get shopItemBell => 'Bell';

  @override
  String get shopItemCape => 'Cape';

  @override
  String get shopItemLeafWings => 'Leaf wings';

  @override
  String get shopItemLantern => 'Lantern';

  @override
  String get shopItemBook => 'Book';

  @override
  String get shopItemLanternPost => 'Lantern post';

  @override
  String get shopItemFlowerBed => 'Flower bed';

  @override
  String get shopItemBench => 'Bench';

  @override
  String get shopItemStonePath => 'Stone path';

  @override
  String get shopItemStarMobile => 'Star mobile';

  @override
  String get shopItemKoi => 'Koi';

  @override
  String get shopDescBandana => 'A soft scarf for small adventures.';

  @override
  String get shopDescBell => 'A little bell that jingles when Pip hops.';

  @override
  String get shopDescCape => 'A short cape for brave days.';

  @override
  String get shopDescLeafWings => 'Two leaves that flutter like wings.';

  @override
  String get shopDescLantern => 'A tiny lantern for late walks.';

  @override
  String get shopDescBook => 'A pocket book for quiet moments.';

  @override
  String get shopDescLanternPost => 'A warm light beside the path.';

  @override
  String get shopDescFlowerBed => 'A patch of calm blooms.';

  @override
  String get shopDescBench => 'A place to sit and rest a while.';

  @override
  String get shopDescStonePath => 'Stepping stones through the grass.';

  @override
  String get shopDescStarMobile => 'Little stars that turn in the breeze.';

  @override
  String get shopDescKoi => 'A slow, happy koi for the pond.';

  @override
  String get shopSlotNeck => 'Worn at the neck';

  @override
  String get shopSlotBack => 'Worn on the back';

  @override
  String get shopSlotHeld => 'Held by Pip';

  @override
  String get shopDecorationNote => 'Placed in Pip’s grove';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip wearing the $item';
  }

  @override
  String shopBuyButton(int price) {
    return 'Buy for $price motes';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return 'Buy the $item?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return 'It costs $price motes. You’ll have $left left.';
  }

  @override
  String get shopBuyConfirm => 'Buy';

  @override
  String shopResultOk(String item) {
    return 'The $item is yours!';
  }

  @override
  String get shopResultNotEnough => 'Not enough motes yet.';

  @override
  String shopResultRankLocked(String letter) {
    return 'This unlocks at $letter-rank.';
  }

  @override
  String get shopResultAlreadyOwned => 'You already own this.';

  @override
  String get shopResultUnknown => 'This item isn’t in the shop any more.';

  @override
  String shopNotEnoughHint(int balance) {
    return 'You have $balance motes. Rewarded plays in the grove and the weekly boss earn more.';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return 'Reach $letter-rank (level $level) to buy this.';
  }

  @override
  String shopWaitingHint(int price) {
    return 'Bought on another device. It unlocks once you have $price motes.';
  }

  @override
  String get shopLockedButton => 'Locked';

  @override
  String get shopWear => 'Wear';

  @override
  String get shopTakeOff => 'Take off';

  @override
  String shopWearReplaces(String item) {
    return 'Pip takes off the $item to wear this.';
  }

  @override
  String get shopShowInGrove => 'Show in grove';

  @override
  String get shopHideFromGrove => 'Hide from grove';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, $form form';
  }

  @override
  String get pipMoodNeutral => 'calm';

  @override
  String get pipMoodHappy => 'happy';

  @override
  String get pipMoodCheer => 'cheering';

  @override
  String get pipMoodThinking => 'thinking';

  @override
  String get pipMoodSleepy => 'sleepy';

  @override
  String get pipFormSprout => 'Sprout';

  @override
  String get pipFormTwoLeaves => 'Two leaves';

  @override
  String get pipFormBud => 'Bud';

  @override
  String get pipFormBloom => 'Bloom';

  @override
  String get pipFormLeafCrown => 'Leaf crown';

  @override
  String get pipFormCrown => 'Crown';

  @override
  String pipNoticeHint(String name) {
    return 'Opens $name\'s grove';
  }

  @override
  String get pipLineAllDone => 'All done for today. Nice work.';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more habits today keep their streaks going.',
      one: 'One more habit today keeps its streak going.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight =>
      'It\'s late. Whatever\'s left can wait for tomorrow.';

  @override
  String get pipLineMissedYesterday =>
      'Missed yesterday? One miss is fine. Just don\'t miss twice.';

  @override
  String get pipLineMealNotLogged =>
      'No meal logged yet today. Want to add one?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP to level $level. You\'re close.';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels until my next form.',
      one: 'One more level until my next form.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay => 'No habits due today. Rest counts too.';

  @override
  String get pipLineNewUser => 'Start with one small thing. I\'ll keep track.';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count daily quests left. Small steps count.',
      one: 'One daily quest left. Small steps count.',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$weekday · $date';
  }

  @override
  String todayGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String todayGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get todayGreetingMorningPlain => 'Good morning';

  @override
  String get todayGreetingAfternoonPlain => 'Good afternoon';

  @override
  String get todayGreetingEveningPlain => 'Good evening';

  @override
  String get todayProfileTooltip => 'Profile';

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

    return '$xpString XP to level $level';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'XP toward level $level';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return 'Habits: $done of $total done today';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'Health: $kcalString kcal logged today';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'Money: $amount net this month';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quests: $count active',
      one: 'Quests: $count active',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area: nothing yet';
  }

  @override
  String get todayDailyQuests => 'Daily quests';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get todayQuestsEmpty => 'Nothing on today\'s list. Enjoy the quiet.';

  @override
  String get todayQuestMeal => 'Log a meal';

  @override
  String todayQuestMove(int minutes) {
    return 'Move for $minutes minutes';
  }

  @override
  String get todayQuestSpend => 'Log today\'s spending';

  @override
  String get todayQuestSetupHabit => 'Start your first habit';

  @override
  String get todayQuestSetupHabitSubtitle =>
      'Something small you can do every day';

  @override
  String get todayQuestSetupQuest => 'Start a quest';

  @override
  String get todayQuestSetupQuestSubtitle =>
      'A big goal, split into small steps';

  @override
  String get todayQuestSetupMoney => 'Set up money tracking';

  @override
  String get todayQuestSetupMoneySubtitle => 'Takes about a minute';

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
    return 'Complete: $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, done';
  }

  @override
  String todayUndoAction(String title) {
    return 'Mark as not done: $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '$title done';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$title done · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String onboardingMeetPip(String name) {
    return 'Hi, I\'m $name. I\'ll keep track of your progress and nudge you, gently.';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rank-rank · $form';
  }

  @override
  String get onboardingNameQuestion => 'What should I call you?';

  @override
  String get onboardingNameHint => 'Your name';

  @override
  String get onboardingNameNote => 'You can change this later in Profile.';

  @override
  String onboardingFocusGreeting(String name) {
    return 'Nice to meet you, $name.';
  }

  @override
  String get onboardingFocusQuestion => 'What would you like to work on?';

  @override
  String get onboardingFocusNote =>
      'Pick any. Your daily quests follow them; none picked means all.';

  @override
  String get onboardingHabitQuestion => 'Pick a first habit';

  @override
  String get onboardingHabitNote =>
      'Small is the point. You can change it anytime.';

  @override
  String get onboardingHabitStart => 'Start with this habit';

  @override
  String get onboardingFinish => 'Let\'s go';

  @override
  String get onboardingHabitRead => 'Read 10 pages';

  @override
  String get onboardingHabitWater => 'Drink a glass of water';

  @override
  String get onboardingHabitWalk => 'Walk for 10 minutes';

  @override
  String get onboardingHabitStretch => 'Stretch for 5 minutes';

  @override
  String get onboardingHabitMeditate => 'Meditate for 5 minutes';

  @override
  String get onboardingHabitPlan => 'Plan tomorrow';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · $minutes min a day';
  }

  @override
  String get onboardingHabitCreateError =>
      'Couldn\'t add the habit. You can add it later from Habits.';

  @override
  String get groveHud => 'Pip’s grove';

  @override
  String get groveTitle => 'Take a break';

  @override
  String get groveSceneLabel =>
      'Pip’s grove: a pond, a glowing tree and the weekly notice board';

  @override
  String get groveHop => 'Pip Hop';

  @override
  String get groveHopHint => 'Play a hopping game at the pond';

  @override
  String get groveBreathe => 'Breathe';

  @override
  String get groveBreatheHint => 'Breathe slowly with Pip';

  @override
  String get groveBoss => 'Weekly Boss';

  @override
  String get groveBossHint => 'See this week’s boss';

  @override
  String get groveShop => 'Shop';

  @override
  String get groveGames => 'Games';

  @override
  String get groveShopHint => 'Spend motes on decorations and accessories';

  @override
  String get grovePlaysTitle => 'Rewarded plays today';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left of $max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return 'Rewarded plays left today: $left of $max. Used today: $used.';
  }

  @override
  String get grovePlaysBody =>
      'Each daily quest you finish earns a play. Games give motes for Pip’s grove, never XP.';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count motes',
      one: '$count mote',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'motes',
      one: 'mote',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'Saving your play…';

  @override
  String groveRewardEarned(int motes) {
    return '+$motes motes for Pip’s grove';
  }

  @override
  String get groveRewardPractice =>
      'Practice run. Finish a daily quest to earn a rewarded play.';

  @override
  String groveRewardAllUsed(int max) {
    return 'Practice run. All $max rewarded plays are used today.';
  }

  @override
  String get groveBackToGrove => 'Back to grove';

  @override
  String get grovePause => 'Pause';

  @override
  String get grovePaused => 'Paused';

  @override
  String get groveResume => 'Resume';

  @override
  String get groveStartOver => 'Start over';

  @override
  String get hopHint => 'Tap to hop · hold for a higher jump';

  @override
  String get hopGameLabel => 'Pip Hop. Tap to hop, hold for a higher jump.';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds left',
      one: '$seconds second left',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return '$left of $total hearts left';
  }

  @override
  String get hopTimeUp => 'Time’s up!';

  @override
  String get hopOutOfHearts => 'Out of hearts';

  @override
  String get hopScore => 'Score';

  @override
  String get hopMotes => 'Motes';

  @override
  String get hopPads => 'Pads';

  @override
  String get hopBest => 'Best';

  @override
  String get hopNewBest => 'New best!';

  @override
  String get hopPlayAgain => 'Play again';

  @override
  String get breatheHud => 'Breathe with Pip';

  @override
  String get breathePattern => 'Box · 4-4-4-4';

  @override
  String get breathePatternLabel =>
      'Box breathing: breathe in, hold, breathe out and hold, 4 seconds each';

  @override
  String get breatheGetReady => 'Get ready';

  @override
  String get breatheIn => 'Breathe in';

  @override
  String get breatheHold => 'Hold';

  @override
  String get breatheOut => 'Breathe out';

  @override
  String breatheCycle(int current, int total) {
    return 'Breath $current of $total';
  }

  @override
  String get breatheHint =>
      'Hold anywhere while you breathe in.\nLet go to breathe out.';

  @override
  String breatheCountsToward(String habit) {
    return 'Finishing counts toward $habit';
  }

  @override
  String get breatheFinishedTitle => 'Nicely done';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slow breaths with Pip.',
      one: 'One slow breath with Pip.',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return 'Mark $habit done';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '$habit is done for today';
  }

  @override
  String get breatheAgain => 'Breathe again';

  @override
  String get celebrateLevelUp => 'Level up';

  @override
  String get celebrateLevel => 'Level';

  @override
  String celebrateLevelShort(int level) {
    return 'Lv $level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name went from level $from to level $to';
  }

  @override
  String get celebrateMarkSpot => 'Spot';

  @override
  String get celebrateMarkSash => 'Sash';

  @override
  String get celebrateMarkSpark => 'Spark';

  @override
  String get celebrateMarkArms => 'Arms';

  @override
  String get celebrateMarkTassel => 'Tassel';

  @override
  String get celebrateMarkEyeGlint => 'Eye glint';

  @override
  String get celebrateMarkBlush => 'Blush';

  @override
  String get celebrateMarkRankPin => 'Rank pin';

  @override
  String get celebrateMarkAura => 'Aura';

  @override
  String get celebrateMarkGoldRim => 'Gold rim';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name found a new spot';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name found a sash';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name found a spark';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name grew little arms';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name found a tassel';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$name\'s eyes found a glint';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name found a soft blush';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name earned a rank pin';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name found a gentle aura';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name earned a gold rim';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name found $count new marks',
      one: '$name found a new mark',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name is fully grown and proud of you';
  }

  @override
  String get celebrateMarkPerLevel => 'One new growth mark per level.';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more levels until $name grows two leaves at $letter-rank.',
      one: '$count more level until $name grows two leaves at $letter-rank.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more levels until $name grows a bud at $letter-rank.',
      one: '$count more level until $name grows a bud at $letter-rank.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more levels until $name blooms at $letter-rank.',
      one: '$count more level until $name blooms at $letter-rank.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count more levels until $name grows a leaf crown at $letter-rank.',
      one: '$count more level until $name grows a leaf crown at $letter-rank.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more levels until $name earns its crown at $letter-rank.',
      one: '$count more level until $name earns its crown at $letter-rank.',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name is in its final form. Every level still adds a mark.';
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
    return 'to level $level';
  }

  @override
  String get celebrateNice => 'Nice';

  @override
  String get celebrateSystemNotice => 'System notice';

  @override
  String get celebrateRankUp => 'Rank up';

  @override
  String celebrateRankReached(int level) {
    return 'You reached level $level. Every habit, meal, expense and milestone you logged got you here.';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name grew two leaves';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name grew a bud';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name grew a bloom';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name grew a leaf crown';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name grew a crown';
  }

  @override
  String get celebrateGrowthRule =>
      'A new form every rank, a new mark every level.';

  @override
  String get celebrateTotalXp => 'Total XP';

  @override
  String get celebrateNextRank => 'Next rank';

  @override
  String get celebrateTopRank => 'Top rank reached';

  @override
  String get celebrateContinue => 'Continue';

  @override
  String get celebrateSkip => 'Skip';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'Level up! You reached level $level.';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'Rank up! You are now $rank.';
  }

  @override
  String get todayQuestMealHint => 'Any meal or snack';

  @override
  String get todayQuestMoveHint => 'A walk counts';

  @override
  String get todayQuestSpendHint => 'Anything you spent or earned';

  @override
  String get todayAttrSetUp => 'Set up';

  @override
  String get todayAttrStartOne => 'Start one';

  @override
  String get fireflyTitle => 'Firefly Catch';

  @override
  String get fireflyHotspotHint => 'Catch fireflies in a jar in the meadow';

  @override
  String get fireflyGameLabel =>
      'Firefly Catch. Drag to move Pip and catch the fireflies in the jar.';

  @override
  String get fireflyHint => 'Drag to move Pip · catch the fireflies';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fireflies in the jar',
      one: '$count firefly in the jar',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'Glow';

  @override
  String fireflyGlowAt(int count) {
    return '×2 at $count';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'Glow streak: $count of $total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Glowing jar: the next $count catches count double',
      one: 'Glowing jar: the next catch counts double',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'Fireflies';

  @override
  String get fireflyGolden => 'Golden';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Time’s up! You scored $score points.',
      one: 'Time’s up! You scored $score point.',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'Leaf Glide';

  @override
  String get glideHotspotHint => 'Ride a falling leaf through the branches';

  @override
  String get glideGameLabel =>
      'Leaf Glide. Tap to float and glide through the gaps between the branches.';

  @override
  String get glideHint => 'Tap to float · glide through the gaps';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Score: $count points',
      one: 'Score: $count point',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'Gaps';

  @override
  String get glideDew => 'Dew';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Out of hearts. You scored $score points.',
      one: 'Out of hearts. You scored $score point.',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'Lantern Echo';

  @override
  String get lanternHotspotHint =>
      'Watch the lanterns light up, then echo them in order';

  @override
  String get lanternGameLabel =>
      'Lantern Echo. Watch the lanterns light up, then tap them in the same order.';

  @override
  String get lanternHint => 'Watch the lanterns · then tap them in order';

  @override
  String get lanternRound => 'Round';

  @override
  String lanternRoundLabel(int round) {
    return 'Round $round';
  }

  @override
  String get lanternWatch => 'Watch';

  @override
  String get lanternYourTurn => 'Your turn';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return 'Watch: step $step of $total';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'Your turn: step $step of $total';
  }

  @override
  String get lanternLeaf => 'Leaf';

  @override
  String get lanternMoon => 'Moon';

  @override
  String get lanternStar => 'Star';

  @override
  String get lanternDrop => 'Drop';

  @override
  String lanternButton(String name) {
    return '$name lantern';
  }

  @override
  String lanternButtonLit(String name) {
    return '$name lantern, lit';
  }

  @override
  String get lanternMistakeAnnounce => 'Not that one. Watch again.';

  @override
  String get lanternLanterns => 'Lanterns';

  @override
  String get lanternPerfect => 'Perfect echo!';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Out of hearts. You echoed $score rounds.',
      one: 'Out of hearts. You echoed $score round.',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'Perfect echo! You echoed all $score rounds.',
      one: 'Perfect echo! You echoed $score round.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning =>
      'Good morning! The pond is still waking up.';

  @override
  String get grovePipGreetAfternoon =>
      'Good afternoon. The grass is warm today.';

  @override
  String get grovePipGreetEvening => 'Good evening. The grove is so quiet now.';

  @override
  String grovePipGreetName(String name) {
    return 'Hi, $name. I’m glad you came by.';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rewarded plays left. $game?',
      one: '$count rewarded play left. $game?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count motes saved so far. They add up.',
      one: '$count mote saved so far. They add up.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone => 'No motes yet. Rewarded plays bring a few.';

  @override
  String get grovePipIdleFireflies => 'The fireflies are out tonight.';

  @override
  String get grovePipIdlePollen => 'Look, the pollen is dancing.';

  @override
  String get grovePipIdleHere => 'I like it here.';

  @override
  String get grovePipIdlePond => 'The pond is so still. Nice, isn’t it?';

  @override
  String get grovePipIdleTree => 'The old tree hums when the wind blows.';

  @override
  String get grovePipTickles => 'That tickles!';

  @override
  String get grovePipWake => 'Oh! Just resting my eyes.';

  @override
  String grovePipLabel(String name) {
    return '$name. Tap to talk, long-press for $name’s card';
  }

  @override
  String grovePipPetAction(String name) {
    return 'Pet $name';
  }

  @override
  String grovePipCardForm(String form) {
    return '$form form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '$count of $total growth marks';
  }

  @override
  String get grovePipCardWearingNone =>
      'Nothing yet. The shop has a few treats.';

  @override
  String grovePipRenameTitle(String name) {
    return 'Rename $name';
  }

  @override
  String get foodCategoryBreakfast => 'Breakfast';

  @override
  String get foodCategoryBreadsRice => 'Rice & breads';

  @override
  String get foodCategoryDals => 'Dals';

  @override
  String get foodCategoryCurries => 'Curries';

  @override
  String get foodCategorySouthIndian => 'South Indian';

  @override
  String get foodCategorySnacks => 'Snacks';

  @override
  String get foodCategorySweets => 'Sweets';

  @override
  String get foodCategoryDrinks => 'Drinks';

  @override
  String get foodCategoryFruitsVeg => 'Fruit & veg';

  @override
  String get foodCategoryProtein => 'Dairy, eggs & nuts';

  @override
  String get foodCategoryGlobal => 'Everyday & global';

  @override
  String get foodCategoryMine => 'My food';

  @override
  String get foodFilterAll => 'All';

  @override
  String get foodFilterMine => 'My foods';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'small',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'medium',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'large',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pieces',
      one: 'piece',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'katoris',
      one: 'katori',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bowls',
      one: 'bowl',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plates',
      one: 'plate',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cups',
      one: 'cup',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'glasses',
      one: 'glass',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tbsp',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tsp',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'slices',
      one: 'slice',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scoops',
      one: 'scoop',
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
    return '$value g fibre';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · $protein g protein · $fibre g fibre';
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
  String get foodFibre => 'Fibre';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · Today';
  }

  @override
  String get foodChangeMeal => 'Change meal';

  @override
  String get foodQuickAdd => 'Quick add';

  @override
  String get foodSearchHint => 'Search foods: poha, dal, chawal…';

  @override
  String get foodSearchClear => 'Clear search';

  @override
  String get foodMyMeals => 'My meals';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items · $kcal kcal',
      one: '1 item · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'Add all';

  @override
  String foodAddAllOf(String name) {
    return 'Add all of $name to the plate';
  }

  @override
  String foodOptionsFor(String name) {
    return 'Options for $name';
  }

  @override
  String get foodDeleteSavedMeal => 'Delete saved meal';

  @override
  String foodDeleted(String name) {
    return 'Deleted $name';
  }

  @override
  String get foodSavePlateTitle => 'Save a plate';

  @override
  String get foodSavePlateBody => 'Log it again in one tap';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Library · $countString foods',
      one: 'Library · 1 food',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return 'Add $name';
  }

  @override
  String foodAdded(String name) {
    return 'Added $name';
  }

  @override
  String get foodYours => 'Yours';

  @override
  String get foodCantFind => 'Can\'t find it?';

  @override
  String get foodCreateFood => 'Create a food';

  @override
  String foodNoMatches(String query) {
    return 'No matches for “$query”';
  }

  @override
  String get foodNoMatchesBody =>
      'Create it once and it\'s here next time, or quick add the numbers.';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plate · $count items',
      one: 'Plate · 1 item',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => 'Review';

  @override
  String get foodDiscardTitle => 'Discard this plate?';

  @override
  String get foodDiscardBody => 'The foods on it won\'t be logged.';

  @override
  String get foodDiscard => 'Discard';

  @override
  String get foodLoading => 'Loading foods';

  @override
  String get foodSize => 'Size';

  @override
  String get foodMeasure => 'Measure';

  @override
  String get foodGramsChip => 'Grams';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => 'Total weight';

  @override
  String get foodAddToPlate => 'Add to plate';

  @override
  String get foodLogJustThis => 'Log just this';

  @override
  String get foodUpdate => 'Update';

  @override
  String get foodRemove => 'Remove';

  @override
  String get foodEditFood => 'Edit food';

  @override
  String get foodYourPlate => 'Your plate';

  @override
  String get foodBackToSearch => 'Back to search';

  @override
  String foodChangeAmountOf(String name) {
    return 'Change amount of $name';
  }

  @override
  String foodRemoveItem(String name) {
    return 'Remove $name';
  }

  @override
  String get foodAddMore => 'Add more food';

  @override
  String get foodPlateEmpty => 'Your plate is empty.';

  @override
  String get foodOnThisPlate => 'kcal on this plate';

  @override
  String get foodAfterThisMeal => 'After this meal';

  @override
  String get foodEstimates => 'Values are estimates';

  @override
  String get foodSaveAsMeal => 'Save as my meal';

  @override
  String get foodSaveAsMealBody => 'Log this plate again in one tap';

  @override
  String get foodMealName => 'Meal name';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'My breakfast',
      'lunch': 'My lunch',
      'dinner': 'My dinner',
      'other': 'My snack',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return 'Log meal · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal logged · $kcal kcal';
  }

  @override
  String foodMealSaved(String name) {
    return 'Saved as $name';
  }

  @override
  String get foodQuickAddBody => 'Type in the values from a label or a menu.';

  @override
  String get foodKcalLabel => 'Calories (kcal)';

  @override
  String get foodKcalRequired => 'Enter the calories';

  @override
  String get foodFibreGrams => 'Fibre (g)';

  @override
  String foodValueTooHigh(String max) {
    return 'At most $max';
  }

  @override
  String get foodEditorPer100 => 'Values per 100 g';

  @override
  String get foodEditorPer100Hint =>
      'Copy them from the pack or a recipe. You can change them later.';

  @override
  String get foodPieceWeight => 'One piece weighs (optional)';

  @override
  String get foodPieceWeightHelp => 'Lets you log it by the piece.';

  @override
  String get foodSaveFood => 'Save food';

  @override
  String get foodNotFound => 'This food no longer exists.';

  @override
  String foodEditItem(String name) {
    return 'Edit $name';
  }

  @override
  String foodMoveTo(String meal) {
    return 'Move to $meal';
  }

  @override
  String get foodDeleteMeal => 'Delete meal';

  @override
  String get healthDailyFibre => 'Daily fibre';

  @override
  String get foodEnterNumber => 'Enter a number';

  @override
  String get notifyChannelMealsName => 'Meal reminders';

  @override
  String get notifyChannelMealsDescription =>
      'A nudge at meal time when a planned meal is not logged yet';

  @override
  String get mealReminderTitleBreakfast => 'Breakfast time';

  @override
  String get mealReminderTitleLunch => 'Lunch time';

  @override
  String get mealReminderTitleDinner => 'Dinner time';

  @override
  String get mealReminderTitleSnack => 'Snack time';

  @override
  String mealReminderBody(String foods) {
    return 'Planned: $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal logged · $kcal kcal';
  }

  @override
  String get dietVeg => 'Vegetarian';

  @override
  String get dietEgg => 'Contains egg';

  @override
  String get dietNonVeg => 'Non-vegetarian';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hidden by your diet',
      one: '1 hidden by your diet',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'Show all';

  @override
  String get dietShowingAll => 'Showing all foods';

  @override
  String get dietHideAgain => 'Hide again';

  @override
  String get dietNoMatchesTitle => 'Nothing here fits your diet';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString foods match “$query” but not your diet.',
      one: '1 food matches “$query” but not your diet.',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Plan breakfast',
      'lunch': 'Plan lunch',
      'dinner': 'Plan dinner',
      'other': 'Plan a snack',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'Planned for the day';

  @override
  String get foodPlanRepeat => 'Plan it for';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return 'Every $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return 'Only $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return 'Save to plan · $kcal kcal';
  }

  @override
  String get foodPlanTooBig =>
      'This plate is too big to plan. Take a few foods off.';

  @override
  String get foodPlanPastDay => 'Past days can\'t be changed.';

  @override
  String get foodPlanDiscardTitle => 'Discard these changes?';

  @override
  String get foodPlanDiscardBody => 'The plan stays as it was.';

  @override
  String get planTitle => 'Meal plan';

  @override
  String planWeekLabel(int week, String range) {
    return 'Week $week · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => 'Previous week';

  @override
  String get planNextWeek => 'Next week';

  @override
  String get planMoreOptions => 'More options';

  @override
  String get planCopyDay => 'Copy day';

  @override
  String get planTemplates => 'Templates';

  @override
  String get planClearDay => 'Clear day';

  @override
  String get planUseWeekly => 'Use weekly plan';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget kcal · $fibre / $fibreTarget g fibre';
  }

  @override
  String get planChangedToday => 'Changed for today';

  @override
  String get planChangedThisDay => 'Changed for this day';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Plan breakfast',
      'lunch': 'Plan lunch',
      'dinner': 'Plan dinner',
      'other': 'Plan a snack',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => 'Nothing planned';

  @override
  String get planCopyToDays => 'Copy to other days';

  @override
  String get planClearThisDay => 'Clear for this day';

  @override
  String planClearEveryWeek(String weekday) {
    return 'Clear every $weekday';
  }

  @override
  String planMealCleared(String meal) {
    return '$meal cleared';
  }

  @override
  String planDayCleared(String day) {
    return '$day cleared';
  }

  @override
  String planBackToWeekly(String day) {
    return '$day follows your weekly plan again';
  }

  @override
  String get planRepeatsNote =>
      'Your plan repeats every week. Tap a meal to change it.';

  @override
  String planItemCounted(String qty, String food) {
    return '$qty $food';
  }

  @override
  String get planEmptyTitle => 'Plan your meals once';

  @override
  String get planEmptyBody =>
      'The plan repeats every week, and any day can be changed on its own.';

  @override
  String get planEmptyStart => 'Plan today\'s meals';

  @override
  String get planEmptyTemplate => 'Start from a template';

  @override
  String get planEmptyMyMeals =>
      'Your saved meals (My meals) are there to pick from.';

  @override
  String planClearDayTitle(String day) {
    return 'Clear $day?';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'Clear this date only, or every $weekday in your weekly plan?';
  }

  @override
  String get planClearOnlyThisDate => 'This date only';

  @override
  String planCopyDayTitle(String day) {
    return 'Copy $day';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'Copy breakfast from $day',
      'lunch': 'Copy lunch from $day',
      'dinner': 'Copy dinner from $day',
      'other': 'Copy the snack from $day',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'Copy to';

  @override
  String get planCopyRepeat => 'Repeat';

  @override
  String get planCopyEveryWeek => 'Every week';

  @override
  String get planCopyOnlyDates => 'Only these dates';

  @override
  String get planCopyReplaces => 'This replaces what\'s planned on those days.';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy to $count days',
      one: 'Copy to 1 day',
      zero: 'Copy',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied to $count days',
      one: 'Copied to 1 day',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'Nothing is planned on this day yet.';

  @override
  String planDayPast(String day) {
    return '$day, past';
  }

  @override
  String get planTemplatesEmpty =>
      'Save a week you like, then apply it again any time.';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => 'Apply';

  @override
  String get planTemplateRename => 'Rename';

  @override
  String get planTemplateSaveWeek => 'Save this week as a template';

  @override
  String planTemplateDefaultName(String date) {
    return 'Week of $date';
  }

  @override
  String get planTemplateName => 'Template name';

  @override
  String get planTemplateNameRequired => 'Give it a name';

  @override
  String planTemplateLimit(int count) {
    return 'You can keep up to $count templates. Delete one to save another.';
  }

  @override
  String get planTemplateEmptyWeek => 'Plan a few meals this week to save it.';

  @override
  String planTemplateApplyTitle(String name) {
    return 'Apply “$name”?';
  }

  @override
  String get planTemplateApplyBody =>
      'It replaces your weekly plan. Past days stay as they were.';

  @override
  String get planTemplateResetChanged => 'Also reset days you changed';

  @override
  String planTemplateApplied(String name) {
    return 'Applied “$name”';
  }

  @override
  String planTemplateDeleted(String name) {
    return 'Deleted “$name”';
  }

  @override
  String get planPlannedTag => 'Planned';

  @override
  String get planAteThis => 'Ate this';

  @override
  String get planChange => 'Change';

  @override
  String planLogMeal(String meal) {
    return 'Log $meal as planned';
  }

  @override
  String get planInvite => 'Plan meals once, they repeat every week';

  @override
  String get planInviteAction => 'Open meal plan';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return 'Eat as planned · $done of $total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '$meal next: $foods';
  }

  @override
  String get todayQuestPlanDone => 'All planned meals logged';

  @override
  String todayQuestPlanLog(String meal) {
    return 'Log $meal as planned';
  }

  @override
  String get groceryTitle => 'Grocery list';

  @override
  String get groceryThisWeek => 'This week';

  @override
  String get groceryNextWeek => 'Next week';

  @override
  String get groceryToBuy => 'To buy';

  @override
  String get groceryToCook => 'To cook';

  @override
  String get groceryMine => 'My items';

  @override
  String groceryTicked(int done, int total) {
    return '$done of $total ticked';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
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
    return '$value L';
  }

  @override
  String get groceryAddHint => 'Add an item';

  @override
  String get groceryAmountHint => 'Amount';

  @override
  String get groceryAdd => 'Add to list';

  @override
  String groceryRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get groceryEmpty => 'Nothing planned for this week yet.';

  @override
  String groceryNoteToday(String sunday) {
    return 'From your meal plan, today to $sunday. Amounts are rounded up.';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return 'From your meal plan, $monday to $sunday. Amounts are rounded up.';
  }

  @override
  String get groceryCopy => 'Copy';

  @override
  String get groceryCopied => 'Grocery list copied';

  @override
  String get groceryLoading => 'Getting your list ready';

  @override
  String get healthDietTitle => 'Diet';

  @override
  String get healthDietEverything => 'Everything';

  @override
  String get healthDietEgg => 'Eggetarian';

  @override
  String get healthDietVeg => 'Vegetarian';

  @override
  String get healthDietNote =>
      'Hides library foods that don\'t fit. You can still show all while searching.';

  @override
  String get healthDietAppliesNow => 'Applies right away';

  @override
  String get healthReminderTitle => 'Meal reminders';

  @override
  String get healthReminderSwitch => 'Remind me at meal times';

  @override
  String get healthReminderNote =>
      'Only when that meal is planned and not logged yet.';

  @override
  String get healthReminderOff => 'Off';

  @override
  String healthReminderTimeFor(String meal) {
    return '$meal reminder time';
  }

  @override
  String healthReminderFor(String meal) {
    return '$meal reminder';
  }

  @override
  String get healthSettingsTitle => 'Health settings';
}
