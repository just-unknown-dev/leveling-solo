import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('hi'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('sv'),
    Locale('zh'),
  ];

  /// App name. Keep as is in every language.
  ///
  /// In en, this message translates to:
  /// **'Leveling Solo'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// No description provided for @commonAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get commonAllow;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String commonLevel(int level);

  /// Compact level label, e.g. Lv3
  ///
  /// In en, this message translates to:
  /// **'Lv{level}'**
  String commonLevelShort(int level);

  /// No description provided for @commonXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String commonXp(int xp);

  /// No description provided for @commonKcal.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String commonKcal(int value);

  /// No description provided for @commonGrams.
  ///
  /// In en, this message translates to:
  /// **'{value} g'**
  String commonGrams(int value);

  /// No description provided for @commonMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String commonMinutes(int count);

  /// No description provided for @commonDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day} other{{count} days}}'**
  String commonDays(int count);

  /// No description provided for @commonWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} week} other{{count} weeks}}'**
  String commonWeeks(int count);

  /// No description provided for @commonSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonSomethingWrong;

  /// Home dashboard section heading above the four task columns (Habits, Health, Finances, Custom). A lane is one life area the user levels up.
  ///
  /// In en, this message translates to:
  /// **'Focus lanes'**
  String get dashboardFocusLanesTitle;

  /// Explanation below the 'Focus lanes' heading on the home dashboard.
  ///
  /// In en, this message translates to:
  /// **'Choose the area that needs attention today and keep the rest moving in parallel.'**
  String get dashboardFocusLanesSubtitle;

  /// Greeting at the top of the home dashboard. {name} is the user's display name, or the default name 'Hero'.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String dashboardWelcomeBack(String name);

  /// Name used to address the user on the home dashboard when they have no display name (the app is a self-improvement game; the user is the hero).
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get dashboardDefaultName;

  /// Tagline under the greeting on the home dashboard. A lane is one life area (habits, health, finances, custom quests).
  ///
  /// In en, this message translates to:
  /// **'A lighter workspace for building momentum across every lane.'**
  String get dashboardHeaderTagline;

  /// Motivational line on the home dashboard hero card when the user is close to the next level. XP = experience points. A lane is one life area (habits, health, finances, custom quests).
  ///
  /// In en, this message translates to:
  /// **'{name} is {xpLeft} XP from level {nextLevel}. One clean push across any lane gets you there right now.'**
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel);

  /// Motivational line on the home dashboard hero card when all four life areas (lanes) are on track. 'Green' means on track. XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'All lanes are green, {name}. Level {level} fully operational — {xpLeft} XP until the next milestone. Use the surplus to go deeper.'**
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft);

  /// Motivational line on the home dashboard hero card when all habits are done but the calorie target is not yet reached. 'Habit stack' is the user's set of daily habits. XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'Habit stack complete, {name}. {kcalLeft} kcal left to log closes the health lane — {xpLeft} XP still waiting at level {level}.'**
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  );

  /// Motivational line on the home dashboard hero card when all habits are done but this month's finances are negative. XP = experience points; {xpLeft} is an XP amount.
  ///
  /// In en, this message translates to:
  /// **'Habits locked in, {name}. Flip the finance lane positive and you pocket the XP — {xpLeft} to level {nextLevel}.'**
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  );

  /// Motivational line on the home dashboard hero card when all habits are done but the user has no custom quest (personal goal). 'Open' means create/start. XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'Habits clear, {name}. Open a custom quest to push the fourth lane and accelerate the {xpLeft} XP climb.'**
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft);

  /// Motivational line on the home dashboard hero card when some habits are still open and the user is well into the current level. 'The stack' is the user's set of daily habits. XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'{remaining, plural, =1{{remaining} habit left} other{{remaining} habits left}}, {name}. Level {level} is {xpLeft} XP from the next — close the stack and let momentum carry the other lanes.'**
  String dashboardNarrativeHabitsNearlyDone(
    int remaining,
    String name,
    int level,
    int xpLeft,
  );

  /// Motivational line on the home dashboard hero card when some habits are still open today. A 'rep' is one completion of a habit. XP = experience points; {xpLeft} is an XP amount.
  ///
  /// In en, this message translates to:
  /// **'{name} has {remaining, plural, =1{{remaining} habit} other{{remaining} habits}} still open today. At level {level}, every consistent rep moves the XP counter — {xpLeft} to go.'**
  String dashboardNarrativeHabitsOpen(
    String name,
    int remaining,
    int level,
    int xpLeft,
  );

  /// Motivational line on the home dashboard hero card when this month's finances are negative. XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'Recover the month, {name} — the finance gap is the clearest win right now. {xpLeft} XP to level {nextLevel} and the lane metrics compound fast once the trend turns positive.'**
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel);

  /// Motivational line on the home dashboard hero card when the user has finished quest milestones (steps toward a personal goal). XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} milestone done} other{{count} milestones done}}, {name}. Keep the quest chain moving alongside your habits — {xpLeft} XP left at level {level}.'**
  String dashboardNarrativeMilestones(
    int count,
    String name,
    int xpLeft,
    int level,
  );

  /// Default motivational line on the home dashboard hero card. 'The next' means the next level. XP = experience points. A lane is one life area.
  ///
  /// In en, this message translates to:
  /// **'{name} is level {level}. {xpLeft} XP to the next — today is about clean execution across every lane. Stack them one at a time.'**
  String dashboardNarrativeDefault(String name, int level, int xpLeft);

  /// Title of the home dashboard card that summarizes today's progress in each life area.
  ///
  /// In en, this message translates to:
  /// **'Snapshot'**
  String get dashboardSnapshotTitle;

  /// Subtitle of the Snapshot card on the home dashboard. 'Systems' are the life areas (habits, health, finances, custom quests).
  ///
  /// In en, this message translates to:
  /// **'A quick read on the systems currently moving.'**
  String get dashboardSnapshotSubtitle;

  /// Habits progress on the home dashboard: habits completed today out of habits due today, e.g. '2/5 completed today'.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} completed today'**
  String dashboardHabitsCompletedToday(int completed, int total);

  /// Health progress on the home dashboard: calories logged today out of the daily calorie target, e.g. '1200/2000 kcal tracked'.
  ///
  /// In en, this message translates to:
  /// **'{consumed}/{target} kcal tracked'**
  String dashboardKcalTracked(int consumed, int target);

  /// Finances progress in the Snapshot card: this month's income minus spending. {amount} is a formatted, signed money amount, e.g. '+$120' or '-€45'.
  ///
  /// In en, this message translates to:
  /// **'{amount} net this month'**
  String dashboardNetThisMonth(String amount);

  /// Custom-quest progress in the Snapshot card: number of quests (personal goals) in progress, then number of milestones (steps toward a quest) finished. Use the correct plural forms for your language.
  ///
  /// In en, this message translates to:
  /// **'{quests, plural, =1{{quests} active quest} other{{quests} active quests}} · {milestones, plural, =1{{milestones} milestone finished} other{{milestones} milestones finished}}'**
  String dashboardSnapshotQuests(int quests, int milestones);

  /// Short finances metric on the home dashboard: this month's income minus spending. {amount} is a formatted, signed money amount, e.g. '+$120' or '-€45'.
  ///
  /// In en, this message translates to:
  /// **'{amount} net'**
  String dashboardNet(String amount);

  /// Short metric on the Custom category card of the home dashboard: number of quests (personal goals) in progress. Use the correct plural forms for your language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} quest active} other{{count} quests active}}'**
  String dashboardQuestsActive(int count);

  /// Home dashboard task in the Habits column, shown as done when every habit due today is completed.
  ///
  /// In en, this message translates to:
  /// **'All habits completed'**
  String get dashboardTaskAllHabitsCompleted;

  /// Home dashboard task in the Habits column: the next habit still to complete today. {habit} is the habit's name.
  ///
  /// In en, this message translates to:
  /// **'Finish: {habit}'**
  String dashboardTaskFinishHabit(String habit);

  /// Subtitle of a Habits task on the home dashboard: habits completed today out of habits due today.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} done today'**
  String dashboardTaskDoneToday(int completed, int total);

  /// Subtitle of a Habits task on the home dashboard: how many habits are still open today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} habit remaining today} other{{count} habits remaining today}}'**
  String dashboardTaskHabitsRemaining(int count);

  /// Home dashboard task in the Habits column once today's habits are all done. 'Habit stack' is the user's set of daily habits.
  ///
  /// In en, this message translates to:
  /// **'Plan tomorrow habit stack'**
  String get dashboardTaskPlanTomorrow;

  /// Home dashboard task in the Habits column while some habits are still open today.
  ///
  /// In en, this message translates to:
  /// **'Complete all remaining habits'**
  String get dashboardTaskCompleteRemainingHabits;

  /// Home dashboard task in the Health column, shown as done when today's logged calories reach the daily target.
  ///
  /// In en, this message translates to:
  /// **'Calorie target reached'**
  String get dashboardTaskCalorieTargetReached;

  /// Home dashboard task in the Health column: roughly how many more calories to log to reach today's target.
  ///
  /// In en, this message translates to:
  /// **'Log about {kcal} kcal more'**
  String dashboardTaskLogMoreKcal(int kcal);

  /// Subtitle of a Health task on the home dashboard when no food has been logged today.
  ///
  /// In en, this message translates to:
  /// **'No food entries yet today'**
  String get dashboardTaskNoFoodYet;

  /// Subtitle of a Health task on the home dashboard: number of food items logged today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} food entry today} other{{count} food entries today}}'**
  String dashboardTaskFoodEntriesToday(int count);

  /// Home dashboard task in the Health column when no physical activity (exercise) has been logged today.
  ///
  /// In en, this message translates to:
  /// **'Log your first activity today'**
  String get dashboardTaskLogFirstActivity;

  /// Home dashboard task in the Health column: number of physical activities (exercise sessions) logged today.
  ///
  /// In en, this message translates to:
  /// **'Activity streak: {count} logged today'**
  String dashboardTaskActivityStreak(int count);

  /// Subtitle of the activity task in the Health column of the home dashboard. XP = experience points.
  ///
  /// In en, this message translates to:
  /// **'Movement log keeps health XP compounding'**
  String get dashboardTaskMovementSubtitle;

  /// Home dashboard task in the Finances column when no income or expense has been recorded today.
  ///
  /// In en, this message translates to:
  /// **'Log today\'s first transaction'**
  String get dashboardTaskLogFirstTransaction;

  /// Home dashboard task in the Finances column: number of income/expense entries recorded today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Today: {count} transaction tracked} other{Today: {count} transactions tracked}}'**
  String dashboardTaskTransactionsToday(int count);

  /// Subtitle of a Finances task on the home dashboard, encouraging the user to record transactions every day.
  ///
  /// In en, this message translates to:
  /// **'Daily capture keeps your budget accurate'**
  String get dashboardTaskDailyCaptureSubtitle;

  /// Subtitle of a Finances task on the home dashboard showing today's first transaction. {kind} is its type (e.g. 'Expense', 'Income'); {label} is the user's note for it.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {label}'**
  String dashboardTaskTransactionSummary(String kind, String label);

  /// Home dashboard task in the Finances column while income exceeds spending this month.
  ///
  /// In en, this message translates to:
  /// **'Stay in surplus this month'**
  String get dashboardTaskStayInSurplus;

  /// Home dashboard task in the Finances column when spending exceeds income this month. {amount} is the formatted money shortfall, e.g. '$45'.
  ///
  /// In en, this message translates to:
  /// **'Recover {amount} to break even'**
  String dashboardTaskRecoverToBreakEven(String amount);

  /// Home dashboard task in the Custom column when the user has no active quest (personal goal).
  ///
  /// In en, this message translates to:
  /// **'Create a quest for today'**
  String get dashboardTaskCreateQuest;

  /// Home dashboard task in the Custom column: make progress on this quest (personal goal). {quest} is the quest's title.
  ///
  /// In en, this message translates to:
  /// **'Advance: {quest}'**
  String dashboardTaskAdvanceQuest(String quest);

  /// Subtitle of a Custom task on the home dashboard: number of quests (personal goals) in progress. Use the correct plural forms for your language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} active quest} other{{count} active quests}}'**
  String dashboardTaskActiveQuests(int count);

  /// Home dashboard task in the Custom column. A milestone is one step toward a quest (personal goal).
  ///
  /// In en, this message translates to:
  /// **'Complete one open milestone'**
  String get dashboardTaskCompleteOpenMilestone;

  /// Home dashboard task in the Custom column, shown as done when every milestone (step toward a quest) is finished.
  ///
  /// In en, this message translates to:
  /// **'All milestones complete'**
  String get dashboardTaskAllMilestonesComplete;

  /// Home dashboard task in the Custom column when the user's quest (personal goal) has no milestones (steps) yet.
  ///
  /// In en, this message translates to:
  /// **'Add milestones to your quest'**
  String get dashboardTaskAddMilestones;

  /// Subtitle of a Custom task on the home dashboard: total number of milestones (steps toward quests) finished. Use the correct plural forms for your language.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} milestone completed total} other{{count} milestones completed total}}'**
  String dashboardTaskMilestonesCompletedTotal(int count);

  /// Subtitle of a task column on the home dashboard: tasks done out of the column's tasks, e.g. '1/2 tasks complete'. Use the correct plural forms for your language.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{completed}/{total} task complete} other{{completed}/{total} tasks complete}}'**
  String dashboardTasksComplete(int completed, int total);

  /// Button at the bottom of a task column on the home dashboard that opens that life area's screen (e.g. Habits). A lane is one life area.
  ///
  /// In en, this message translates to:
  /// **'Open lane'**
  String get dashboardOpenLane;

  /// Transaction type: money received (salary, business, gifts). Used on buttons and the type selector.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financeKindIncome;

  /// Transaction type: money spent. Used on buttons and the type selector.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get financeKindExpense;

  /// Transaction type: money moved into savings, deposits or investments (a transfer, not spending). Used on buttons and the type selector.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get financeKindTransfer;

  /// Income category name.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get financeCategorySalary;

  /// Income category name: business income.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get financeCategoryBusiness;

  /// Income category name: income from investments (dividends, interest).
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get financeCategoryInvestment;

  /// Income category name: money received as a gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get financeCategoryGift;

  /// Expense category name.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get financeCategoryFood;

  /// Expense category name: rent, mortgage, home costs.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get financeCategoryHousing;

  /// Expense category name.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get financeCategoryTransport;

  /// Expense category name: utilities, phone and other bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get financeCategoryBills;

  /// Expense category name.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get financeCategoryShopping;

  /// Expense category name: health care, medicine, doctors.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get financeCategoryHealth;

  /// Expense category name: entertainment and leisure. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get financeCategoryFun;

  /// Expense category name.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get financeCategoryEducation;

  /// Expense category name for anything else.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get financeCategoryOther;

  /// Category of a savings transfer: money moved into savings or investments.
  ///
  /// In en, this message translates to:
  /// **'Savings & investing'**
  String get financeCategorySavings;

  /// Title of the Finances screen.
  ///
  /// In en, this message translates to:
  /// **'Finances'**
  String get financeTitle;

  /// Title of the finance settings screen, also the tooltip of the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Budget & currency'**
  String get financeSettingsTitle;

  /// Alert when spending in a category is above its monthly limit. spent and cap are formatted money amounts.
  ///
  /// In en, this message translates to:
  /// **'{category} is over its cap ({spent} / {cap}).'**
  String financeAlertOverCap(String category, String spent, String cap);

  /// Alert when spending in a category is close to its monthly limit. spent and cap are formatted money amounts.
  ///
  /// In en, this message translates to:
  /// **'{category} is close to its cap ({spent} / {cap}).'**
  String financeAlertNearCap(String category, String spent, String cap);

  /// No description provided for @financeAlertSpendingAboveIncome.
  ///
  /// In en, this message translates to:
  /// **'You have spent more than you earned this month.'**
  String get financeAlertSpendingAboveIncome;

  /// Alert when the user spent in a category that belongs to a higher money-path level.
  ///
  /// In en, this message translates to:
  /// **'{category} spending belongs to Level {level} — it may slow this level\'s goals.'**
  String financeAlertLockedCategory(String category, int level);

  /// Heading of the card showing the user's level on the 5-level money path.
  ///
  /// In en, this message translates to:
  /// **'Money path · Level {level}'**
  String financeLevelCardTitle(int level);

  /// Checklist item for reaching the next level: log transactions on at least this many days each month.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{Log money on {days}+ days a month}}'**
  String financeCriteriaLoggingDays(int days);

  /// Checklist item for reaching the next level: at least this percentage of income is not spent.
  ///
  /// In en, this message translates to:
  /// **'Keep {percent}%+ of income unspent'**
  String financeCriteriaSavingsRate(int percent);

  /// Checklist item for reaching the next level. amount is a formatted money amount.
  ///
  /// In en, this message translates to:
  /// **'Save at least {amount} a month'**
  String financeCriteriaMinSavings(String amount);

  /// Checklist item for reaching the next level: stay under each category's monthly spending limit.
  ///
  /// In en, this message translates to:
  /// **'Stay within every category cap'**
  String get financeCriteriaCaps;

  /// Checklist item for reaching the next level.
  ///
  /// In en, this message translates to:
  /// **'Move money into savings or investments'**
  String get financeCriteriaTransfer;

  /// Checklist item for reaching the next level: income from investments pays for one month of essential spending.
  ///
  /// In en, this message translates to:
  /// **'Investment income covers a month of essentials'**
  String get financeCriteriaPassiveIncome;

  /// Heading above the checklist of what the next level needs; the checklist items follow it.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{To reach Level {level}: {months} month in a row with} other{To reach Level {level}: {months} months in a row with}}'**
  String financeNextLevelHeading(int level, int months);

  /// Shown before any complete month has been checked. month is a month name, e.g. October.
  ///
  /// In en, this message translates to:
  /// **'Your first full month counts — checked when {month} begins.'**
  String financeFirstMonthPending(String month);

  /// Progress toward the next level: count of the required total months in a row met the criteria. date is a month and year, e.g. September 2026.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{count}/{total} qualifying month in a row (last checked: {date}).} other{{count}/{total} qualifying months in a row (last checked: {date}).}}'**
  String financeQualifyingMonths(int count, int total, String date);

  /// Snackbar after claiming the next money-path level.
  ///
  /// In en, this message translates to:
  /// **'Money level up! Now Level {level}.'**
  String financeLevelUpSnack(int level);

  /// Button to claim the next money-path level once earned.
  ///
  /// In en, this message translates to:
  /// **'Claim Level {level}'**
  String financeClaimLevel(int level);

  /// Section label about credit cards/loans at this level. status is a short status text from the level data.
  ///
  /// In en, this message translates to:
  /// **'Credit — {status}'**
  String financeCreditStatus(String status);

  /// Section label about debit/bank account use at this level. status is a short status text from the level data.
  ///
  /// In en, this message translates to:
  /// **'Debit — {status}'**
  String financeDebitStatus(String status);

  /// Heading of the card showing spending per category (pie chart).
  ///
  /// In en, this message translates to:
  /// **'Where it goes'**
  String get financeBreakdownTitle;

  /// Filter chip that shows spending for all tags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get financeAllTags;

  /// No description provided for @financeNoSpendingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No spending logged this month yet.'**
  String get financeNoSpendingThisMonth;

  /// Chart legend entry: category name, formatted money amount, and share of the month's spending.
  ///
  /// In en, this message translates to:
  /// **'{category} · {amount} ({percent}%)'**
  String financeBreakdownLegend(String category, String amount, int percent);

  /// Heading of the card ranking the user's tags by money spent.
  ///
  /// In en, this message translates to:
  /// **'Top spending tags'**
  String get financeTopSpendingTags;

  /// Label above a bar comparing the month's income and spending.
  ///
  /// In en, this message translates to:
  /// **'Income vs spending'**
  String get financeIncomeVsSpending;

  /// Heading of the month summary card; the big number below it is the money not spent that month. month is a month and year, e.g. September 2026.
  ///
  /// In en, this message translates to:
  /// **'{month} · not spent'**
  String financeSummaryTitle(String month);

  /// Tooltip of the button that shows the previous month.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get financePreviousMonth;

  /// Tooltip of the button that shows the next month.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get financeNextMonth;

  /// Label above the month's total income amount.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financeStatIncome;

  /// Label above the month's total spending amount.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get financeStatSpent;

  /// Label above the total money moved into savings or investments this month.
  ///
  /// In en, this message translates to:
  /// **'Saved / invested'**
  String get financeStatSaved;

  /// Label of the progress bar: money spent this month against the monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Spending budget'**
  String get financeSpendingBudget;

  /// Label of the progress bar: money not spent this month against the monthly savings goal.
  ///
  /// In en, this message translates to:
  /// **'Savings goal'**
  String get financeSavingsGoal;

  /// Button shown while browsing an earlier month; returns to the current month.
  ///
  /// In en, this message translates to:
  /// **'Back to this month'**
  String get financeBackToThisMonth;

  /// No description provided for @financeDeleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get financeDeleteTransactionTitle;

  /// Delete confirmation. label is the transaction's note or category; amount is a formatted money amount.
  ///
  /// In en, this message translates to:
  /// **'{label} · {amount}. The XP it earned is removed too.'**
  String financeDeleteTransactionBody(String label, String amount);

  /// No description provided for @financeNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions logged yet.'**
  String get financeNoTransactions;

  /// Empty state when a tag filter matches nothing. tag is a tag the user typed.
  ///
  /// In en, this message translates to:
  /// **'No transactions found for tag \"{tag}\".'**
  String financeNoTransactionsForTag(String tag);

  /// Snackbar when the device region has no supported currency.
  ///
  /// In en, this message translates to:
  /// **'Could not detect a currency for this device region. Choose one below.'**
  String get financeCurrencyDetectFailed;

  /// Snackbar after picking the currency from the device region. code is a currency code such as EUR.
  ///
  /// In en, this message translates to:
  /// **'Currency set to {code} based on your device region.'**
  String financeCurrencySetFromRegion(String code);

  /// Slider label in finance settings.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending budget'**
  String get financeMonthlySpendingBudget;

  /// Slider label in finance settings.
  ///
  /// In en, this message translates to:
  /// **'Monthly savings goal'**
  String get financeMonthlySavingsGoal;

  /// No description provided for @financeSavingsAboveBudgetWarning.
  ///
  /// In en, this message translates to:
  /// **'Your savings goal is higher than your spending budget — double-check both.'**
  String get financeSavingsAboveBudgetWarning;

  /// Section label showing the selected currency code and its symbol.
  ///
  /// In en, this message translates to:
  /// **'Currency · {code} ({symbol})'**
  String financeCurrencyLabel(String code, String symbol);

  /// No description provided for @financeCurrencyChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Changing it relabels targets only — past transactions keep the currency they were logged in.'**
  String get financeCurrencyChangeNote;

  /// Button that picks the currency from the device's region setting.
  ///
  /// In en, this message translates to:
  /// **'Use device region'**
  String get financeUseDeviceRegion;

  /// Title of the screen for logging income, an expense or savings.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get financeAddTransactionTitle;

  /// Explains the Savings transaction type in the transaction editor.
  ///
  /// In en, this message translates to:
  /// **'Money moved into savings, deposits or investments. It is not spending — it counts toward what you keep.'**
  String get financeTransferExplainer;

  /// Label of the money amount field.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get financeAmountLabel;

  /// Validation error for currencies without decimals (e.g. JPY).
  ///
  /// In en, this message translates to:
  /// **'Enter a whole amount'**
  String get financeAmountWholeError;

  /// Validation error when the amount is not a valid number for the currency. digits is the number of decimal places allowed (usually 2).
  ///
  /// In en, this message translates to:
  /// **'{digits, plural, =1{Enter an amount with up to {digits} decimal} other{Enter an amount with up to {digits} decimals}}'**
  String financeAmountDecimalsError(int digits);

  /// Validation error for a zero or negative amount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero'**
  String get financeAmountPositiveError;

  /// Label above the category chips in the transaction editor.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get financeCategoryLabel;

  /// Label of the subcategory dropdown in the transaction editor.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get financeSubcategoryLabel;

  /// Label above suggested tags in the transaction editor.
  ///
  /// In en, this message translates to:
  /// **'Popular tags'**
  String get financePopularTags;

  /// Label of the field for typing your own tag.
  ///
  /// In en, this message translates to:
  /// **'Custom tag'**
  String get financeCustomTagLabel;

  /// Example text in the custom tag field.
  ///
  /// In en, this message translates to:
  /// **'e.g. team lunch'**
  String get financeCustomTagHint;

  /// Label of the optional note field of a transaction.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get financeNoteLabel;

  /// Example text in the transaction note field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lunch with team'**
  String get financeNoteHint;

  /// Save button in the transaction editor when the type is Income.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get financeAddIncome;

  /// Save button in the transaction editor when the type is Expense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get financeAddExpense;

  /// Save button in the transaction editor when the type is Savings (a transfer into savings or investments).
  ///
  /// In en, this message translates to:
  /// **'Add savings'**
  String get financeAddSavings;

  /// Tooltip on a locked category chip: the category belongs to this money-path level.
  ///
  /// In en, this message translates to:
  /// **'Part of Level {level}'**
  String financeCategoryLockedTooltip(int level);

  /// Dialog title when logging spending in a category that belongs to a higher level.
  ///
  /// In en, this message translates to:
  /// **'{category} is a Level {level} category'**
  String financeLockedCategoryTitle(String category, int level);

  /// Dialog title when an expense goes over the category's monthly limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly cap reached'**
  String get financeCapReachedTitle;

  /// Dialog text when logging spending in a category that belongs to a higher level. level is the user's current level.
  ///
  /// In en, this message translates to:
  /// **'At Level {level} the path focuses on essentials. Logging this is fine — it just counts against this level\'s goals.'**
  String financeLockedCategoryBody(int level);

  /// Dialog text when an expense goes over the category's monthly limit. cap is a formatted money amount.
  ///
  /// In en, this message translates to:
  /// **'{category} has a monthly cap of {cap} at Level {level}, and this entry goes over it. Staying within caps is part of earning the next level.'**
  String financeCapReachedBody(String category, String cap, int level);

  /// Dialog button: go back and change the transaction instead of saving it.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get financeCapReview;

  /// Dialog button: save the transaction despite the warning.
  ///
  /// In en, this message translates to:
  /// **'Log anyway'**
  String get financeCapLogAnyway;

  /// Validation error for an amount field in finance onboarding.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get financeEnterValidAmount;

  /// Small label at the top of the finance setup screen.
  ///
  /// In en, this message translates to:
  /// **'Finance Onboarding'**
  String get financeOnboardingLabel;

  /// Headline of the finance setup screen.
  ///
  /// In en, this message translates to:
  /// **'Set your baseline in 60 seconds'**
  String get financeOnboardingHeadline;

  /// Explains how the starting money-path level is calculated.
  ///
  /// In en, this message translates to:
  /// **'Your starting level weighs your monthly income (60%) and bank balance (40%), adjusted for what money buys where you live. It only sets your starting lane — every level after that is earned from your logged months.'**
  String get financeOnboardingIntro;

  /// No description provided for @financeOnboardingCurrencyChanged.
  ///
  /// In en, this message translates to:
  /// **'Currency changed. Enter income and balance again to refresh your recommended starting level.'**
  String get financeOnboardingCurrencyChanged;

  /// No description provided for @financeChooseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Choose your currency'**
  String get financeChooseCurrency;

  /// Label of the monthly income field in finance setup.
  ///
  /// In en, this message translates to:
  /// **'Monthly income'**
  String get financeMonthlyIncome;

  /// Example amount in the monthly income field. Use your locale's digit grouping.
  ///
  /// In en, this message translates to:
  /// **'e.g. 50,000'**
  String get financeMonthlyIncomeHint;

  /// Label of the bank balance field in finance setup.
  ///
  /// In en, this message translates to:
  /// **'Current bank balance'**
  String get financeBankBalance;

  /// Example amount in the bank balance field (Indian digit grouping for 120,000). Use your locale's digit grouping.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1,20,000'**
  String get financeBankBalanceHint;

  /// Button that saves the finance setup answers.
  ///
  /// In en, this message translates to:
  /// **'Start my financial journey'**
  String get financeOnboardingStart;

  /// Button that skips finance setup and starts at the first level.
  ///
  /// In en, this message translates to:
  /// **'Skip for now (start at level 1)'**
  String get financeOnboardingSkip;

  /// No description provided for @financeOnboardingNextLevelsNote.
  ///
  /// In en, this message translates to:
  /// **'Next levels are earned from your logged months: tracking, savings rate and staying within caps.'**
  String get financeOnboardingNextLevelsNote;

  /// App bar title of the Habits tab, which lists the habits the user is building.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsScreenTitle;

  /// Floating action button on the Habits tab that opens the editor to create a habit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get habitsNewHabitButton;

  /// Heading above the progress bar showing how many of today's habits are done.
  ///
  /// In en, this message translates to:
  /// **'Today\'s momentum'**
  String get habitsTodaysMomentum;

  /// Below the daily progress bar: how many of the habits scheduled for today are done, e.g. '2 of 5 habits due today completed'.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of {total} habit due today completed} other{{done} of {total} habits due today completed}}'**
  String habitsDueTodayProgress(int done, int total);

  /// Heading shown on the Habits tab when the user has no habits yet.
  ///
  /// In en, this message translates to:
  /// **'Start with one too-easy-to-fail habit'**
  String get habitsEmptyTitle;

  /// Advice shown under the empty Habits tab heading: make the first habit tiny.
  ///
  /// In en, this message translates to:
  /// **'Scale it to under 2 minutes. Consistency beats intensity.'**
  String get habitsEmptyBody;

  /// App bar title of the screen showing one habit's details.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get habitsDetailTitle;

  /// Shown when the habit being opened no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Habit not found'**
  String get habitsNotFound;

  /// A habit's level number followed by the name of that level stage, e.g. 'Level 2 · Anchor & Stack'.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · {title}'**
  String habitsLevelWithTitle(int level, String title);

  /// Label under the current streak number on a habit's detail screen. unit is 'week' for weekly habits, otherwise 'day'.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, week{Current streak (weeks)} other{Current streak (days)}}'**
  String habitsCurrentStreakLabel(String unit);

  /// Label under the longest streak number on a habit's detail screen. unit is 'week' for weekly habits, otherwise 'day'.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, week{Longest streak (weeks)} other{Longest streak (days)}}'**
  String habitsLongestStreakLabel(String unit);

  /// Heading of the card showing progress toward the habit's next level.
  ///
  /// In en, this message translates to:
  /// **'Level progress'**
  String get habitsLevelProgressTitle;

  /// Shown instead of level progress when the habit is at the highest level.
  ///
  /// In en, this message translates to:
  /// **'Max level — protect the streak.'**
  String get habitsMaxLevelNote;

  /// Progress toward the next level for a daily habit: qualifying days so far out of the days needed, e.g. '3/7 days'.
  ///
  /// In en, this message translates to:
  /// **'{progress}/{count, plural, =1{{count} day} other{{count} days}}'**
  String habitsLevelProgressDays(int progress, int count);

  /// Progress toward the next level for a weekly habit: qualifying weeks so far out of the weeks needed, e.g. '1/4 weeks'.
  ///
  /// In en, this message translates to:
  /// **'{progress}/{count, plural, =1{{count} week} other{{count} weeks}}'**
  String habitsLevelProgressWeeks(int progress, int count);

  /// Snackbar after the user moves a habit up to the next level.
  ///
  /// In en, this message translates to:
  /// **'Leveled up! New challenge unlocked.'**
  String get habitsLeveledUpSnack;

  /// Button that moves the habit to the next level. Lv is the short form of Level.
  ///
  /// In en, this message translates to:
  /// **'Level up to Lv{level}'**
  String habitsLevelUpButton(int level);

  /// Button shown after two missed periods in a row, suggesting to move the habit down one level. Lv is the short form of Level.
  ///
  /// In en, this message translates to:
  /// **'Missed twice — drop to Lv{level}'**
  String habitsDropLevelSuggested(int level);

  /// Button that moves the habit down one level. Lv is the short form of Level.
  ///
  /// In en, this message translates to:
  /// **'Drop to Lv{level}'**
  String habitsDropLevelButton(int level);

  /// Heading above the user's backup plan for busy days (e.g. 'If I am traveling, then I will do 10 air squats').
  ///
  /// In en, this message translates to:
  /// **'If-Then fallback'**
  String get habitsIfThenTitle;

  /// Button that marks the habit as done today.
  ///
  /// In en, this message translates to:
  /// **'Complete for today'**
  String get habitsCompleteForToday;

  /// Shown instead of the complete button once the habit is done today.
  ///
  /// In en, this message translates to:
  /// **'Completed today ✓'**
  String get habitsCompletedToday;

  /// Button that hides the habit from the active list.
  ///
  /// In en, this message translates to:
  /// **'Archive habit'**
  String get habitsArchiveHabit;

  /// Title of the dialog confirming that the habit moves down to this level.
  ///
  /// In en, this message translates to:
  /// **'Drop to Level {level}?'**
  String habitsDropLevelDialogTitle(int level);

  /// Body of the dialog confirming a habit level drop. XP is experience points.
  ///
  /// In en, this message translates to:
  /// **'A smaller habit you keep beats a big one you skip. Level progress restarts; XP you earned stays.'**
  String get habitsDropLevelDialogBody;

  /// Confirm button of the level drop dialog.
  ///
  /// In en, this message translates to:
  /// **'Drop a level'**
  String get habitsDropLevelConfirm;

  /// Heading of the card listing all four habit level stages and what each one asks for.
  ///
  /// In en, this message translates to:
  /// **'The level path'**
  String get habitsLevelPathTitle;

  /// App bar title of the editor when creating a habit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get habitsEditorTitleNew;

  /// App bar title of the editor when changing an existing habit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitsEditorTitleEdit;

  /// Label of the habit name text field.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitsNameLabel;

  /// Example text inside the empty habit name field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1 push-up after waking'**
  String get habitsNameHint;

  /// Validation error when the habit name field is empty.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get habitsNameRequired;

  /// Label above the habit category choices (Fitness, Focus & Learning, ...).
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get habitsCategoryLabel;

  /// Label above the choice of how often the habit is done.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get habitsScheduleLabel;

  /// Schedule option: the habit is done every day. Short segmented button label.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get habitsScheduleDaily;

  /// Schedule option: the habit is done a number of times per week, on any days. Short segmented button label.
  ///
  /// In en, this message translates to:
  /// **'Per week'**
  String get habitsSchedulePerWeek;

  /// Schedule option: the habit is done on chosen days of the week. Short segmented button label.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get habitsScheduleWeekdays;

  /// How often a weekly habit is done, e.g. '3× a week'.
  ///
  /// In en, this message translates to:
  /// **'{times, plural, other{{times}× a week}}'**
  String habitsTimesPerWeek(int times);

  /// Note in the habit editor when creating a habit.
  ///
  /// In en, this message translates to:
  /// **'Every habit starts at level 1 — level up by keeping it.'**
  String get habitsStartsAtLevelOne;

  /// Label above the slider for how many minutes the habit takes each time.
  ///
  /// In en, this message translates to:
  /// **'Target minutes'**
  String get habitsTargetMinutesLabel;

  /// Label of the field for an existing routine the new habit follows (habit stacking: 'After I ..., I will ...').
  ///
  /// In en, this message translates to:
  /// **'Anchor (habit stacking)'**
  String get habitsAnchorLabel;

  /// Example text inside the empty anchor field.
  ///
  /// In en, this message translates to:
  /// **'After I pour my morning coffee…'**
  String get habitsAnchorHint;

  /// Label of the field for a backup plan used on busy days.
  ///
  /// In en, this message translates to:
  /// **'If-Then fallback plan'**
  String get habitsIfThenLabel;

  /// Example text inside the empty if-then fallback field.
  ///
  /// In en, this message translates to:
  /// **'If I am traveling, then I will do 10 air squats.'**
  String get habitsIfThenHint;

  /// Tappable row that opens a time picker for a daily habit reminder.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get habitsAddReminder;

  /// Shows the chosen reminder time, e.g. 'Reminder at 8:00 AM'.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String habitsReminderAt(String time);

  /// Button that saves edits to an existing habit.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get habitsSaveChanges;

  /// Button that creates the new habit.
  ///
  /// In en, this message translates to:
  /// **'Create habit'**
  String get habitsCreateHabit;

  /// Subtitle on a habit card: short level, level stage name and schedule, e.g. 'Lv2 · Anchor & Stack · Every day'. Lv is the short form of Level.
  ///
  /// In en, this message translates to:
  /// **'Lv{level} · {title} · {schedule}'**
  String habitsCardSubtitle(int level, String title, String schedule);

  /// Current streak of a daily habit on its card: consecutive days done.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day streak} other{{count} days streak}}'**
  String habitsStreakDays(int count);

  /// Current streak of a weekly habit on its card: consecutive weeks where the weekly target was met.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} week streak} other{{count} weeks streak}}'**
  String habitsStreakWeeks(int count);

  /// Streak label on a habit card when the habit is not scheduled today. streak is the translated streak text, e.g. '5 days streak'.
  ///
  /// In en, this message translates to:
  /// **'{streak} · rest day'**
  String habitsStreakRestDay(String streak);

  /// Small badge on a habit card when the habit can move to the next level.
  ///
  /// In en, this message translates to:
  /// **'Ready to level up'**
  String get habitsReadyToLevelUp;

  /// Warning on a habit card after two missed periods in a row.
  ///
  /// In en, this message translates to:
  /// **'Missed twice — drop a level instead of quitting.'**
  String get habitsNudgeMissedTwice;

  /// Warning on a habit card after one missed period.
  ///
  /// In en, this message translates to:
  /// **'Missed once — never miss twice.'**
  String get habitsNudgeMissedOnce;

  /// Heading of the calendar grid showing on which days the habit was done.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get habitsHistoryTitle;

  /// Under the history heading: how many days the habit was done in the period shown, e.g. '12 completions in the last 15 weeks'.
  ///
  /// In en, this message translates to:
  /// **'{done, plural, =1{{done} completion in the last {weeks} weeks} other{{done} completions in the last {weeks} weeks}}'**
  String habitsHistorySummary(int done, int weeks);

  /// Legend of the habit history grid: color for days the habit was done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get habitsLegendDone;

  /// Legend of the habit history grid: color for scheduled days the habit was not done.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get habitsLegendNotDone;

  /// Legend of the habit history grid: outline for days the habit is not scheduled.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get habitsLegendRestDay;

  /// Schedule of a daily habit, shown on its card and detail screen.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitsScheduleEveryDay;

  /// How a habit done a number of times per week reaches the next level.
  ///
  /// In en, this message translates to:
  /// **'{periods, plural, other{Hit {times}× a week for {periods} weeks in a row. One miss is forgiven; two in a row reset progress.}}'**
  String habitsLevelUpRequirementWeekly(int times, int periods);

  /// How a habit done on chosen days of the week reaches the next level.
  ///
  /// In en, this message translates to:
  /// **'{periods, plural, other{Complete {periods} scheduled days in a row. One miss is forgiven; two in a row reset progress.}}'**
  String habitsLevelUpRequirementWeekdays(int periods);

  /// How a daily habit reaches the next level.
  ///
  /// In en, this message translates to:
  /// **'{periods, plural, other{Complete it {periods} days in a row. One miss is forgiven; two in a row reset progress.}}'**
  String habitsLevelUpRequirementDaily(int periods);

  /// Habit category: exercise and physical activity.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get habitsCategoryFitness;

  /// Habit category: study, reading and focused work.
  ///
  /// In en, this message translates to:
  /// **'Focus & Learning'**
  String get habitsCategoryLearning;

  /// Habit category: meditation, breathing and calm.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get habitsCategoryMindfulness;

  /// Habit category: tidying up and keeping things in order.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get habitsCategoryOrganization;

  /// Name of habit level stage 1: tiny habits that take under 2 minutes.
  ///
  /// In en, this message translates to:
  /// **'Micro-Habits'**
  String get habitsLevel1Title;

  /// Goal of habit level stage 1 (Micro-Habits).
  ///
  /// In en, this message translates to:
  /// **'Build the identity without relying on willpower. Under 2 minutes.'**
  String get habitsLevel1Goal;

  /// What the user does at habit level stage 1 (Micro-Habits).
  ///
  /// In en, this message translates to:
  /// **'Scale the habit to its absolute minimum — 1 push-up, 1 page, 3 breaths, clear 1 item.'**
  String get habitsLevel1Activity;

  /// Name of habit level stage 2: attach the habit to an existing routine (habit stacking).
  ///
  /// In en, this message translates to:
  /// **'Anchor & Stack'**
  String get habitsLevel2Title;

  /// Goal of habit level stage 2 (Anchor & Stack).
  ///
  /// In en, this message translates to:
  /// **'Link a 5-10 minute habit to an existing automatic routine.'**
  String get habitsLevel2Goal;

  /// What the user does at habit level stage 2 (Anchor & Stack). The bracketed parts are placeholders the user fills in mentally; translate them.
  ///
  /// In en, this message translates to:
  /// **'Use habit stacking: \"After I [anchor], I will [new habit].\" 5-10 minutes.'**
  String get habitsLevel2Activity;

  /// Name of habit level stage 3: a longer, distraction-free block of time.
  ///
  /// In en, this message translates to:
  /// **'Deep Focus Block'**
  String get habitsLevel3Title;

  /// Goal of habit level stage 3 (Deep Focus Block).
  ///
  /// In en, this message translates to:
  /// **'Expand into a meaningful 20-30 minute, distraction-free block.'**
  String get habitsLevel3Goal;

  /// What the user does at habit level stage 3 (Deep Focus Block).
  ///
  /// In en, this message translates to:
  /// **'Protect a 20-30 minute timed block with notifications off before the clock starts.'**
  String get habitsLevel3Activity;

  /// Name of habit level stage 4, the final one: the full-size habit. Game metaphor for the final challenge.
  ///
  /// In en, this message translates to:
  /// **'The Boss Fight'**
  String get habitsLevel4Title;

  /// Goal of habit level stage 4 (The Boss Fight).
  ///
  /// In en, this message translates to:
  /// **'Scale to full capacity with tracking and an if-then fallback.'**
  String get habitsLevel4Goal;

  /// What the user does at habit level stage 4 (The Boss Fight).
  ///
  /// In en, this message translates to:
  /// **'Run a full 45-60 minute session. Add an \"If-Then\" plan so the habit survives chaos.'**
  String get habitsLevel4Activity;

  /// Title of the scheduled notification reminding the user to do a habit.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak alive 🔥'**
  String get habitsReminderTitle;

  /// Body of the habit reminder notification: the habit's name and its level stage name.
  ///
  /// In en, this message translates to:
  /// **'{habitName} — {levelTitle}'**
  String habitsReminderBody(String habitName, String levelTitle);

  /// Tooltip of the button that clears a habit reminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get habitsRemoveReminder;

  /// Title of the Health screen (nutrition and physical activity).
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthTitle;

  /// Tooltip of the button that opens the daily calorie/protein target settings, and the title of that settings screen.
  ///
  /// In en, this message translates to:
  /// **'Daily targets'**
  String get healthDailyTargets;

  /// Heading of the card summarizing today's calories and macros.
  ///
  /// In en, this message translates to:
  /// **'Today\'s nutrition'**
  String get healthTodaysNutrition;

  /// Label for food energy (kcal), used on a progress bar and as a number field label.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get healthCalories;

  /// Macronutrient label on the daily protein progress bar.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get healthProtein;

  /// Short for carbohydrates; macronutrient label.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get healthCarbs;

  /// Dietary fat; macronutrient label.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get healthFat;

  /// Button that opens the food entry editor, and that editor's title.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get healthAddFood;

  /// Empty state under the nutrition card.
  ///
  /// In en, this message translates to:
  /// **'No food logged yet today.'**
  String get healthNoFoodToday;

  /// Subtitle of a logged food entry: energy and protein grams.
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal · {protein}g protein'**
  String healthFoodEntrySummary(int calories, int protein);

  /// Heading of the physical-activity card with the user's current activity level.
  ///
  /// In en, this message translates to:
  /// **'Activity · Level {level}'**
  String healthActivityCardTitle(int level);

  /// Number of qualifying activity sessions logged in the current week, shown at the top right of the activity card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} this week}}'**
  String healthActivitiesThisWeek(int count);

  /// Progress toward the next activity level: qualifying days done out of days required, followed by the level-up rule sentence.
  ///
  /// In en, this message translates to:
  /// **'{target, plural, =1{{progress} / {target} qualifying day · {rule}} other{{progress} / {target} qualifying days · {rule}}}'**
  String healthActivityProgress(int progress, int target, String rule);

  /// Snackbar after the user advances their activity level.
  ///
  /// In en, this message translates to:
  /// **'Activity level up! Now Level {level}.'**
  String healthActivityLevelUpSnack(int level);

  /// Button that advances the activity level; {level} is the next level.
  ///
  /// In en, this message translates to:
  /// **'Level up to Level {level}'**
  String healthActivityLevelUpButton(int level);

  /// Button that opens the activity session editor, and that editor's title. 'Log' is a verb.
  ///
  /// In en, this message translates to:
  /// **'Log activity'**
  String get healthLogActivity;

  /// Empty state for the recent activity sessions list.
  ///
  /// In en, this message translates to:
  /// **'No activity sessions logged yet.'**
  String get healthNoActivity;

  /// Subtitle of a logged activity session: duration in minutes, intensity name, and date.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min · {intensity} · {date}'**
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  );

  /// Segmented-button option: pick a food from the built-in food list.
  ///
  /// In en, this message translates to:
  /// **'From library'**
  String get healthFoodFromLibrary;

  /// Segmented-button option: type a food and its macros by hand. Also referred to in healthFoodNoMatches and healthFoodPickRequired.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get healthFoodManual;

  /// Field label above the meal choice chips (breakfast, lunch, ...).
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get healthMeal;

  /// Save button of the food entry editor.
  ///
  /// In en, this message translates to:
  /// **'Add to log'**
  String get healthAddToLog;

  /// Label of the search field in the food library.
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get healthSearchFoods;

  /// Filter chip showing foods from every cuisine/region.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get healthRegionAll;

  /// Shown when the food library search finds nothing. 'Manual' is the healthFoodManual option.
  ///
  /// In en, this message translates to:
  /// **'No matches. Switch to Manual to add a custom item.'**
  String get healthFoodNoMatches;

  /// Validation error when saving without choosing a food from the library. 'Manual' is the healthFoodManual option.
  ///
  /// In en, this message translates to:
  /// **'Pick a food or use Manual entry'**
  String get healthFoodPickRequired;

  /// Subtitle of a food in the library: energy, protein grams, and the serving size (serving text is not translated).
  ///
  /// In en, this message translates to:
  /// **'{calories} kcal · {protein}g protein · {serving}'**
  String healthFoodItemSummary(int calories, int protein, String serving);

  /// Label of the name field for a manually entered food.
  ///
  /// In en, this message translates to:
  /// **'Food name'**
  String get healthFoodName;

  /// Example placeholder in the food name field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Grilled chicken bowl'**
  String get healthFoodNameHint;

  /// Validation error when the manual food name is empty.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get healthFoodNameRequired;

  /// Number field label; g = grams.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get healthProteinGrams;

  /// Number field label; carbohydrates in grams.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get healthCarbsGrams;

  /// Number field label; dietary fat in grams.
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get healthFatGrams;

  /// Field label above the activity type chips (walking, running, ...).
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get healthActivity;

  /// Label of an optional free-text name for an activity session.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get healthActivityLabelOptional;

  /// Example placeholder for the activity session name.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning park loop'**
  String get healthActivityLabelHint;

  /// Field label above the session duration slider.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get healthDuration;

  /// Shown when the chosen duration is long enough to count toward the activity level.
  ///
  /// In en, this message translates to:
  /// **'Counts toward your activity level progress.'**
  String get healthSessionQualifies;

  /// Shown when the chosen duration is too short to count; {minutes} is the minimum qualifying duration.
  ///
  /// In en, this message translates to:
  /// **'Tip: {minutes}+ minutes counts toward level progress.'**
  String healthSessionTip(int minutes);

  /// Field label above the intensity chips (light, moderate, vigorous).
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get healthIntensity;

  /// Label of an optional notes field for an activity session.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get healthNotesOptional;

  /// Save button of the activity session editor. 'Log' is a verb.
  ///
  /// In en, this message translates to:
  /// **'Log session'**
  String get healthLogSession;

  /// Slider label for the daily calorie target.
  ///
  /// In en, this message translates to:
  /// **'Daily calories'**
  String get healthDailyCalories;

  /// Slider label for the daily protein target.
  ///
  /// In en, this message translates to:
  /// **'Daily protein'**
  String get healthDailyProtein;

  /// Save button on the daily targets screen.
  ///
  /// In en, this message translates to:
  /// **'Save targets'**
  String get healthSaveTargets;

  /// Meal type.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get healthMealBreakfast;

  /// Meal type.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get healthMealLunch;

  /// Meal type.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get healthMealDinner;

  /// Meal type.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get healthMealSnack;

  /// Physical activity type.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get healthActivityTypeWalking;

  /// Physical activity type.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get healthActivityTypeRunning;

  /// Physical activity type.
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get healthActivityTypeCycling;

  /// Physical activity type.
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get healthActivityTypeSwimming;

  /// Physical activity type: strength training.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get healthActivityTypeStrength;

  /// Physical activity type: stretching/mobility work.
  ///
  /// In en, this message translates to:
  /// **'Mobility'**
  String get healthActivityTypeMobility;

  /// Physical activity type: playing a sport.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get healthActivityTypeSports;

  /// Physical activity type: anything else.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get healthActivityTypeOther;

  /// Exercise intensity (low effort).
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get healthIntensityLight;

  /// Exercise intensity (medium effort).
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get healthIntensityModerate;

  /// Exercise intensity (high effort).
  ///
  /// In en, this message translates to:
  /// **'Vigorous'**
  String get healthIntensityVigorous;

  /// Food library filter: international staple foods.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get healthRegionGlobal;

  /// Food library filter: South Asian cuisine.
  ///
  /// In en, this message translates to:
  /// **'South Asian'**
  String get healthRegionSouthAsian;

  /// Food library filter: East Asian cuisine.
  ///
  /// In en, this message translates to:
  /// **'East Asian'**
  String get healthRegionEastAsian;

  /// Food library filter: Mediterranean cuisine.
  ///
  /// In en, this message translates to:
  /// **'Mediterranean'**
  String get healthRegionMediterranean;

  /// Name of activity level 1 of 4.
  ///
  /// In en, this message translates to:
  /// **'Foundation & Habit Building'**
  String get healthActivityLevel1Title;

  /// Guidance for activity level 1. 'Activity snacks' are short bursts of movement spread through the day.
  ///
  /// In en, this message translates to:
  /// **'Break sedentary patterns: 10-15 min daily walks, activity snacks, movement by design.'**
  String get healthActivityLevel1Focus;

  /// How to leave activity level 1.
  ///
  /// In en, this message translates to:
  /// **'Move on 7 qualifying days, then level up.'**
  String get healthActivityLevel1Rule;

  /// Name of activity level 2 of 4.
  ///
  /// In en, this message translates to:
  /// **'Building Aerobic Base'**
  String get healthActivityLevel2Title;

  /// Guidance for activity level 2.
  ///
  /// In en, this message translates to:
  /// **'Brisk walking 20-30 min, 4-5 days/week; add low-impact swimming or cycling.'**
  String get healthActivityLevel2Focus;

  /// How to leave activity level 2.
  ///
  /// In en, this message translates to:
  /// **'Sustain the aerobic base for 14 qualifying days.'**
  String get healthActivityLevel2Rule;

  /// Name of activity level 3 of 4.
  ///
  /// In en, this message translates to:
  /// **'Functional Strength'**
  String get healthActivityLevel3Title;

  /// Guidance for activity level 3 (exercise names).
  ///
  /// In en, this message translates to:
  /// **'Bodyweight circuits 2-3 days/week: squats, incline push-ups, glute bridges, planks.'**
  String get healthActivityLevel3Focus;

  /// How to leave activity level 3.
  ///
  /// In en, this message translates to:
  /// **'Hold the cardio + strength mix for 20 qualifying days.'**
  String get healthActivityLevel3Rule;

  /// Name of activity level 4 of 4 (the final level).
  ///
  /// In en, this message translates to:
  /// **'Health Optimization Zone'**
  String get healthActivityLevel4Title;

  /// Guidance for activity level 4.
  ///
  /// In en, this message translates to:
  /// **'150 min moderate cardio/week + 2 full-body strength sessions.'**
  String get healthActivityLevel4Focus;

  /// Shown at the final activity level, where there is no further level to reach.
  ///
  /// In en, this message translates to:
  /// **'Optimization is ongoing — protect the routine.'**
  String get healthActivityLevel4Rule;

  /// Snackbar shown at startup when the local database was unreadable and had to be reset.
  ///
  /// In en, this message translates to:
  /// **'Data on this device could not be read, so it was reset. If you use an account, your progress is being restored from your backup.'**
  String get appDataResetNotice;

  /// Snackbar shown when writing to local storage fails.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes could not be saved on this device. Check free storage space.'**
  String get appSaveFailedNotice;

  /// Loading text on the startup screen.
  ///
  /// In en, this message translates to:
  /// **'Starting up...'**
  String get appStartingUp;

  /// Heading on the screen shown when the app could not start.
  ///
  /// In en, this message translates to:
  /// **'Startup failed'**
  String get appStartupFailed;

  /// Fallback shown under 'Startup failed' when there is no error detail.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get appUnknownError;

  /// Shown when a link points to a habit that no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Habit not found.'**
  String get appHabitNotFound;

  /// Shown when a link points to a quest that no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Quest not found.'**
  String get appQuestNotFound;

  /// Name of the finances life area (money, budgeting).
  ///
  /// In en, this message translates to:
  /// **'Finances'**
  String get categoryFinances;

  /// Name of the health life area (food and physical activity).
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// Name of the habits life area.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get categoryHabits;

  /// Name of the life area for the user's own quests.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get categoryCustom;

  /// Short tagline under the Finances area name.
  ///
  /// In en, this message translates to:
  /// **'Stability to wealth'**
  String get categoryFinancesTagline;

  /// Short tagline under the Health area name.
  ///
  /// In en, this message translates to:
  /// **'Food & physical activity'**
  String get categoryHealthTagline;

  /// Short tagline under the Habits area name.
  ///
  /// In en, this message translates to:
  /// **'Build identity, beat resistance'**
  String get categoryHabitsTagline;

  /// Short tagline under the Custom area name.
  ///
  /// In en, this message translates to:
  /// **'Your own quests'**
  String get categoryCustomTagline;

  /// Title of the lowest player rank (E-rank), game-style.
  ///
  /// In en, this message translates to:
  /// **'Awakened'**
  String get rankAwakened;

  /// Title of the D-rank player rank, game-style.
  ///
  /// In en, this message translates to:
  /// **'Seeker'**
  String get rankSeeker;

  /// Title of the C-rank player rank, game-style.
  ///
  /// In en, this message translates to:
  /// **'Adept'**
  String get rankAdept;

  /// Title of the B-rank player rank, game-style.
  ///
  /// In en, this message translates to:
  /// **'Veteran'**
  String get rankVeteran;

  /// Title of the A-rank player rank, game-style.
  ///
  /// In en, this message translates to:
  /// **'Elite'**
  String get rankElite;

  /// Title of the highest player rank (S-rank), game-style.
  ///
  /// In en, this message translates to:
  /// **'Sovereign'**
  String get rankSovereign;

  /// Rank badge, e.g. 'C-rank · Adept'. letter is the rank letter (E, D, C, B, A, S) and stays as is.
  ///
  /// In en, this message translates to:
  /// **'{letter}-rank · {title}'**
  String rankBadgeLabel(String letter, String title);

  /// Hint for the level needed to reach the next rank, e.g. 'B-rank at level 20'.
  ///
  /// In en, this message translates to:
  /// **'{letter}-rank at level {level}'**
  String rankNextAt(String letter, int level);

  /// App bar title of the page shown for missing pages or records.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get sharedNotFoundTitle;

  /// No description provided for @sharedPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'This page does not exist.'**
  String get sharedPageNotFound;

  /// Button that returns to the main dashboard screen.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get sharedBackToDashboard;

  /// Very short uppercase abbreviation of 'level' shown above the level number in a progress ring.
  ///
  /// In en, this message translates to:
  /// **'LVL'**
  String get sharedLevelRingLabel;

  /// XP earned in the current level out of the XP needed for the next level.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total} XP'**
  String sharedXpProgress(int current, int total);

  /// Progress value next to its target, e.g. '1,200 kcal / 2,000 kcal'. Both values are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{value} / {target}'**
  String sharedValueOfTarget(String value, String target);

  /// Celebration banner shown when the player's overall level rises.
  ///
  /// In en, this message translates to:
  /// **'LEVEL UP! You reached Level {level}.'**
  String sharedLevelUpBanner(int level);

  /// Title of the dialog shown before the system notification permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders?'**
  String get notifyAllowRemindersTitle;

  /// Explains why the app asks for notification permission.
  ///
  /// In en, this message translates to:
  /// **'{appName} only sends the reminders you set, at the time you choose. Nothing else.'**
  String notifyAllowRemindersBody(String appName);

  /// No description provided for @notifyPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You can turn them on in system settings.'**
  String get notifyPermissionDenied;

  /// Name of the notification channel shown in the system notification settings.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get notifyChannelHabitsName;

  /// Description of the habit reminder notification channel in system settings.
  ///
  /// In en, this message translates to:
  /// **'Nudges to keep your streak alive'**
  String get notifyChannelHabitsDescription;

  /// No description provided for @authNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Accounts need an internet connection. Try again later.'**
  String get authNeedsConnection;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authGoogleFailed;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address looks invalid.'**
  String get authInvalidEmail;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already uses that email.'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Use a password with at least 6 characters.'**
  String get authWeakPassword;

  /// No description provided for @authRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get authRecentLogin;

  /// No description provided for @authNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again when online.'**
  String get authNetworkFailed;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and retry.'**
  String get authTooManyRequests;

  /// No description provided for @authFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed.'**
  String get authFailed;

  /// Display name for a guest user whose data exists only on this device.
  ///
  /// In en, this message translates to:
  /// **'Local hero'**
  String get authLocalHero;

  /// Display name for a guest user without an account.
  ///
  /// In en, this message translates to:
  /// **'Guest hero'**
  String get authGuestHero;

  /// No description provided for @authIntro.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your progress and use it on all your devices. Everything you logged as a guest is kept.'**
  String get authIntro;

  /// Button that signs in with a Google account.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// Label of the email address field on the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Label of the password field on the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Button text while sign-in is in progress.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get authPleaseWait;

  /// Submit button of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// Submit button of the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// Switches the form from registration to sign-in.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authHaveAccount;

  /// Switches the form from sign-in to registration.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get authCreateNewAccount;

  /// No description provided for @authAccountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Accounts are unavailable right now. You can keep using the app — progress is saved on this device.'**
  String get authAccountsUnavailable;

  /// Button to keep using the app without an account.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get authContinueAsGuest;

  /// Title of the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Name shown on the profile when the user has none.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get profileDefaultName;

  /// Shown under the name on the profile when the user has no account.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuest;

  /// Section heading listing XP earned in each life area.
  ///
  /// In en, this message translates to:
  /// **'XP by category'**
  String get profileXpByCategory;

  /// Subtitle of the 'Account & sync' link for signed-in users.
  ///
  /// In en, this message translates to:
  /// **'Backup, sign out, delete account'**
  String get profileAccountSubtitleSignedIn;

  /// Subtitle of the 'Account & sync' link for guests.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your progress'**
  String get profileAccountSubtitleGuest;

  /// Title of the account and cloud sync screen, and the profile link to it.
  ///
  /// In en, this message translates to:
  /// **'Account & sync'**
  String get accountTitle;

  /// Title of the account deletion page and heading of the deletion section.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// Button that opens the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account'**
  String get accountSignInOrCreate;

  /// Button (and dialog confirm button) that signs the user out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// Title of the sign-out confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutConfirmTitle;

  /// No description provided for @accountSignOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress stays in your account. This device is cleared and starts a new guest session.'**
  String get accountSignOutConfirmBody;

  /// Snackbar after signing out.
  ///
  /// In en, this message translates to:
  /// **'Signed out.'**
  String get accountSignedOut;

  /// Fallback title of the identity card when the account has no email or name.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get accountSignedIn;

  /// No description provided for @accountBackedUpToAccount.
  ///
  /// In en, this message translates to:
  /// **'Your progress is backed up to your account.'**
  String get accountBackedUpToAccount;

  /// Identity card title for a guest session that is backed up to the cloud.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get accountGuest;

  /// No description provided for @accountGuestCloudBody.
  ///
  /// In en, this message translates to:
  /// **'Progress is backed up to this guest session. Sign in to keep it if you reinstall or switch devices.'**
  String get accountGuestCloudBody;

  /// Identity card title for a guest whose data is only on this device.
  ///
  /// In en, this message translates to:
  /// **'Guest (this device only)'**
  String get accountGuestLocalTitle;

  /// No description provided for @accountGuestLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Progress is saved on this device.'**
  String get accountGuestLocalBody;

  /// No description provided for @accountSyncOff.
  ///
  /// In en, this message translates to:
  /// **'Sync is off — progress is saved on this device.'**
  String get accountSyncOff;

  /// No description provided for @accountSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — changes will upload when you reconnect.'**
  String get accountSyncOffline;

  /// Sync status while uploading or downloading.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get accountSyncing;

  /// Sync status when everything is synced.
  ///
  /// In en, this message translates to:
  /// **'Up to date.'**
  String get accountUpToDate;

  /// Sync status with the time of the last successful sync.
  ///
  /// In en, this message translates to:
  /// **'Up to date · {time}'**
  String accountUpToDateAt(String time);

  /// No description provided for @accountSyncError.
  ///
  /// In en, this message translates to:
  /// **'Some changes have not uploaded yet — retrying automatically.'**
  String get accountSyncError;

  /// Tooltip of the button that starts a sync immediately.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNow;

  /// Title of the account deletion confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete account and data?'**
  String get accountDeleteConfirmTitle;

  /// No description provided for @accountDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and everything you logged — habits, health, finances, quests and XP — from the cloud and this device. It cannot be undone.'**
  String get accountDeleteConfirmBody;

  /// No description provided for @accountDeleteGoogleReauth.
  ///
  /// In en, this message translates to:
  /// **'You will be asked to sign in with Google again to confirm.'**
  String get accountDeleteGoogleReauth;

  /// Label of the password field in the account deletion dialog.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get accountConfirmPassword;

  /// Confirm button that permanently deletes the account.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get accountDeleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account and data were deleted.'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Deletion failed. Please try again.'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Removes your account and all data you logged, from the cloud and this device.'**
  String get accountDeleteDescription;

  /// Button that opens the account deletion dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete account and data'**
  String get accountDeleteButton;

  /// Title of the privacy policy screen and links to it.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyTitle;

  /// App bar title of the Custom tab, where the user manages personal quests (self-set goals in a self-improvement game).
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get questsScreenTitle;

  /// Shown on the Custom tab when the user has no active quests. A quest is a personal goal.
  ///
  /// In en, this message translates to:
  /// **'No custom quests yet. Create one to start earning XP.'**
  String get questsEmptyHint;

  /// Section header above the list of archived quests.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get questsArchivedHeader;

  /// Floating action button that opens the editor to create a new quest (personal goal).
  ///
  /// In en, this message translates to:
  /// **'New quest'**
  String get questsNewQuestButton;

  /// Heading of the intro card on the Custom tab. A questline is a chain of personal goals the user sets up.
  ///
  /// In en, this message translates to:
  /// **'Design your own questline'**
  String get questsSummaryTitle;

  /// Explanation on the Custom tab intro card. A milestone is one step toward the quest (personal goal).
  ///
  /// In en, this message translates to:
  /// **'Create a personal objective, break each level into milestones, and level it up by finishing them. Five levels complete a quest.'**
  String get questsSummaryBody;

  /// Label of a statistic: number of quests in progress. The number is shown below it.
  ///
  /// In en, this message translates to:
  /// **'Active quests'**
  String get questsActiveQuestsStat;

  /// Label of a statistic: number of finished milestones (steps toward a quest). The number is shown below it.
  ///
  /// In en, this message translates to:
  /// **'Completed milestones'**
  String get questsCompletedMilestonesStat;

  /// Status line on a finished quest's card.
  ///
  /// In en, this message translates to:
  /// **'Completed · Level {level}'**
  String questsCardStatusCompleted(int level);

  /// Status line on a quest card: current level out of the maximum, then milestones (steps) finished out of the milestones of this level, e.g. 'Level 2/5 · 1/3 milestones'.
  ///
  /// In en, this message translates to:
  /// **'Level {level}/{maxLevel} · {total, plural, =1{{completed}/{total} milestone} other{{completed}/{total} milestones}}'**
  String questsCardStatusProgress(
    int level,
    int maxLevel,
    int completed,
    int total,
  );

  /// App bar title of the screen showing one quest (personal goal).
  ///
  /// In en, this message translates to:
  /// **'Quest details'**
  String get questsDetailTitle;

  /// Shown when the quest being opened no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Quest not found'**
  String get questsNotFound;

  /// Title of the confirmation dialog before deleting a quest.
  ///
  /// In en, this message translates to:
  /// **'Delete quest?'**
  String get questsDeleteDialogTitle;

  /// Body of the delete confirmation dialog. title is the quest name the user typed.
  ///
  /// In en, this message translates to:
  /// **'This removes \"{title}\", all of its milestones and the XP they earned.'**
  String questsDeleteDialogBody(String title);

  /// Snackbar after a quest reaches a new level; the user now adds that level's milestones (steps).
  ///
  /// In en, this message translates to:
  /// **'Quest level up! Level {level} — add its milestones.'**
  String questsLevelUpToast(int level);

  /// Snackbar after the user finishes a quest at its final level.
  ///
  /// In en, this message translates to:
  /// **'Quest complete! 🏆'**
  String get questsCompleteToast;

  /// Header above the list of milestones (steps) that belong to one quest level.
  ///
  /// In en, this message translates to:
  /// **'Level {level} milestones'**
  String questsLevelMilestonesHeader(int level);

  /// Label of the text field for adding a milestone (a step toward the quest).
  ///
  /// In en, this message translates to:
  /// **'Add milestone'**
  String get questsAddMilestoneLabel;

  /// Shown when the current quest level has no milestones; the add field is above this text.
  ///
  /// In en, this message translates to:
  /// **'No milestones for this level yet. Add one above.'**
  String get questsNoMilestonesHint;

  /// Header above milestones of quest levels that are already done.
  ///
  /// In en, this message translates to:
  /// **'Earlier levels'**
  String get questsEarlierLevelsHeader;

  /// Row in the history of earlier levels: compact level label, then the milestone name the user typed.
  ///
  /// In en, this message translates to:
  /// **'Lv{level} · {title}'**
  String questsPastMilestone(int level, String title);

  /// Shown on a finished quest. date is the completion date, formatted for the locale.
  ///
  /// In en, this message translates to:
  /// **'Quest complete on {date}.'**
  String questsCompletedOn(DateTime date);

  /// Hint on a quest at its last level.
  ///
  /// In en, this message translates to:
  /// **'Final level: finish every milestone to complete the quest.'**
  String get questsFinalLevelRequirement;

  /// Hint explaining how the quest reaches its next level.
  ///
  /// In en, this message translates to:
  /// **'Finish every Level {level} milestone to reach Level {nextLevel}.'**
  String questsLevelRequirement(int level, int nextLevel);

  /// Quest progress under the quest name, e.g. 'Level 2 of 5'.
  ///
  /// In en, this message translates to:
  /// **'Level {level} of {maxLevel}'**
  String questsLevelOfMax(int level, int maxLevel);

  /// Label of the disabled button on a quest that is already finished.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get questsCompletedButton;

  /// Button that finishes a quest at its final level.
  ///
  /// In en, this message translates to:
  /// **'Complete quest'**
  String get questsCompleteQuestButton;

  /// Button (verb) that moves a quest to its next level.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get questsLevelUpButton;

  /// Button that moves an archived quest back to the active list.
  ///
  /// In en, this message translates to:
  /// **'Restore quest'**
  String get questsRestoreQuestButton;

  /// Button that archives a quest (hides it from the active list without deleting it).
  ///
  /// In en, this message translates to:
  /// **'Archive quest'**
  String get questsArchiveQuestButton;

  /// Button that deletes a quest (asks for confirmation first).
  ///
  /// In en, this message translates to:
  /// **'Delete quest'**
  String get questsDeleteQuestButton;

  /// Title of the dialog for renaming a milestone (a step toward a quest).
  ///
  /// In en, this message translates to:
  /// **'Rename milestone'**
  String get questsRenameMilestoneTitle;

  /// Label of the text field holding a milestone's name.
  ///
  /// In en, this message translates to:
  /// **'Milestone title'**
  String get questsMilestoneTitleLabel;

  /// App bar title of the editor when changing an existing quest.
  ///
  /// In en, this message translates to:
  /// **'Edit quest'**
  String get questsEditorEditTitle;

  /// App bar title of the editor when creating a quest.
  ///
  /// In en, this message translates to:
  /// **'New quest'**
  String get questsEditorNewTitle;

  /// Label of the text field for the quest's name.
  ///
  /// In en, this message translates to:
  /// **'Quest title'**
  String get questsTitleLabel;

  /// Example quest name shown as a hint in the empty title field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Learn guitar solos'**
  String get questsTitleHint;

  /// Validation error when the quest title field is empty.
  ///
  /// In en, this message translates to:
  /// **'Give the quest a title'**
  String get questsTitleRequired;

  /// Label of the optional text field describing the quest.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get questsDescriptionLabel;

  /// Hint in the empty quest description field.
  ///
  /// In en, this message translates to:
  /// **'What does success look like?'**
  String get questsDescriptionHint;

  /// Help text under 'Level 1 milestones' in the new-quest editor. 'them' refers to the level 1 milestones.
  ///
  /// In en, this message translates to:
  /// **'Finish all of them to reach level 2. You add the next level\'s milestones when you get there.'**
  String get questsEditorMilestonesHelp;

  /// Label of one of the milestone fields in the new-quest editor, e.g. 'Milestone 2'.
  ///
  /// In en, this message translates to:
  /// **'Milestone {number}'**
  String questsMilestoneNumberLabel(int number);

  /// Hint in an empty field that may be left blank.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get questsOptionalHint;

  /// Button that saves edits to an existing quest.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get questsSaveChangesButton;

  /// Button that creates the new quest.
  ///
  /// In en, this message translates to:
  /// **'Create quest'**
  String get questsCreateQuestButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'fr',
    'hi',
    'ja',
    'ko',
    'pt',
    'sv',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'sv':
      return AppLocalizationsSv();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
