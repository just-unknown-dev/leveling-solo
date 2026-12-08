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

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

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

  /// Dialog title when an expense goes over the category's monthly limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly cap reached'**
  String get financeCapReachedTitle;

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
  /// **'Level up to Lv {level}'**
  String habitsLevelUpButton(int level);

  /// Button shown after two missed periods in a row, suggesting to move the habit down one level. Lv is the short form of Level.
  ///
  /// In en, this message translates to:
  /// **'Missed twice — drop to Lv {level}'**
  String habitsDropLevelSuggested(int level);

  /// Button that moves the habit down one level. Lv is the short form of Level.
  ///
  /// In en, this message translates to:
  /// **'Drop to Lv {level}'**
  String habitsDropLevelButton(int level);

  /// Heading above the user's backup plan for busy days (e.g. 'If I am traveling, then I will do 10 air squats').
  ///
  /// In en, this message translates to:
  /// **'If-Then fallback'**
  String get habitsIfThenTitle;

  /// Main button at the top of a habit's page: mark it done for today.
  ///
  /// In en, this message translates to:
  /// **'Complete today'**
  String get habitsCompleteForToday;

  /// Shown at the top of a habit's page once it is done today, after a check-mark icon and next to an Undo button.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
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

  /// Second line of a habit card: level number, level title and schedule, e.g. 'Lv 2 · Anchor & Stack · Every day'.
  ///
  /// In en, this message translates to:
  /// **'Lv {level} · {title} · {schedule}'**
  String habitsCardSubtitle(int level, String title, String schedule);

  /// A daily habit's current streak on its card, e.g. '12-day streak'.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{{count}-day streak} other{{count}-day streak}}'**
  String habitsStreakDays(int count);

  /// A weekly habit's current streak on its card, e.g. '3-week streak'.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{{count}-week streak} other{{count}-week streak}}'**
  String habitsStreakWeeks(int count);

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
  /// **'Money'**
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
  /// **'Quests'**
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

  /// Title of the Quests tab, where the user manages personal quests (big self-set goals split into small steps, in a self-improvement game).
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get questsScreenTitle;

  /// Section header above the list of archived quests.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get questsArchivedHeader;

  /// Button in the Quests tab header that opens the editor to create a new quest (personal goal).
  ///
  /// In en, this message translates to:
  /// **'New quest'**
  String get questsNewQuestButton;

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

  /// Header above milestones of quest levels that are already done.
  ///
  /// In en, this message translates to:
  /// **'Earlier levels'**
  String get questsEarlierLevelsHeader;

  /// Row in the history of earlier levels: compact level label, then the milestone name the user typed.
  ///
  /// In en, this message translates to:
  /// **'Lv {level} · {title}'**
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

  /// Bottom navigation tab: the daily overview.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// Bottom navigation tab: habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get navHabits;

  /// Bottom navigation tab: food and activity.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get navHealth;

  /// Bottom navigation tab: finances. Keep it short (one word).
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get navMoney;

  /// Bottom navigation tab: personal quests (goals with milestones).
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get navQuests;

  /// Snack bar action that reverts the action just taken.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// Screen reader label of the rank gem, e.g. 'C-rank'.
  ///
  /// In en, this message translates to:
  /// **'{letter}-rank'**
  String appRankGemLabel(String letter);

  /// Button on the not-found page that opens the Today tab.
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get appBackToToday;

  /// Small HUD label above the Habits page title (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get habitsDisciplineLabel;

  /// Habits page: how many of today's habits are done, next to the progress bar, e.g. '3 of 5 done'.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String habitsTodayDone(int done, int total);

  /// Screen reader label and tooltip of a habit's round check button before it is done today.
  ///
  /// In en, this message translates to:
  /// **'Complete {name}'**
  String habitsCompleteHabitAction(String name);

  /// Screen reader label and tooltip of a habit's round check button once it is done today.
  ///
  /// In en, this message translates to:
  /// **'{name}, done today'**
  String habitsDoneTodayStatus(String name);

  /// Rest-day habit card: how often a weekly habit was done this week (its target is already met).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{done once this week} =2{done twice this week} other{done {count} times this week}}'**
  String habitsDoneThisWeek(int count);

  /// Second line of a rest-day habit card: the schedule, then a detail such as 'done twice this week' or the streak.
  ///
  /// In en, this message translates to:
  /// **'{schedule} · {detail}'**
  String habitsRestMeta(String schedule, String detail);

  /// Snack bar after checking off a habit from the list (with an Undo action).
  ///
  /// In en, this message translates to:
  /// **'{name} done for today'**
  String habitsCompletedSnack(String name);

  /// Snack bar after archiving a habit (with an Undo action).
  ///
  /// In en, this message translates to:
  /// **'{name} archived'**
  String habitsArchivedSnack(String name);

  /// Tooltip of the habit page's overflow menu button (it holds 'Archive habit').
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get habitsMoreOptions;

  /// Tooltip of the minus button next to a weekly habit's 'N× a week' count in the editor.
  ///
  /// In en, this message translates to:
  /// **'Fewer times a week'**
  String get habitsFewerTimesPerWeek;

  /// Tooltip of the plus button next to a weekly habit's 'N× a week' count in the editor.
  ///
  /// In en, this message translates to:
  /// **'More times a week'**
  String get habitsMoreTimesPerWeek;

  /// Title of the Settings screen and the profile link to it.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Subtitle of the Settings link on the profile screen.
  ///
  /// In en, this message translates to:
  /// **'Theme, sound and companion'**
  String get settingsSubtitle;

  /// Settings section header: how the app looks.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Label above the Night/Day theme picker.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Theme option: follow the device's light/dark setting. Keep it short (segmented button).
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// Theme option: the dark theme. Keep it short (segmented button).
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get settingsThemeNight;

  /// Theme option: the light theme. Keep it short (segmented button).
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get settingsThemeDay;

  /// One-line explanation under the theme picker.
  ///
  /// In en, this message translates to:
  /// **'System follows your device\'s light or dark setting.'**
  String get settingsThemeHint;

  /// Settings section header: sound and vibration.
  ///
  /// In en, this message translates to:
  /// **'Sound and haptics'**
  String get settingsFeedback;

  /// Switch label: play sound effects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSound;

  /// One-line explanation under the sound switch.
  ///
  /// In en, this message translates to:
  /// **'Soft sounds when you finish something.'**
  String get settingsSoundHint;

  /// Shown under the disabled sound switch in the web version.
  ///
  /// In en, this message translates to:
  /// **'Sound isn\'t available on the web yet'**
  String get settingsSoundWebNote;

  /// Switch label: vibrate on taps and rewards.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// One-line explanation under the haptics switch.
  ///
  /// In en, this message translates to:
  /// **'Gentle vibrations on taps and rewards.'**
  String get settingsHapticsHint;

  /// Settings section header: Pip, the companion character.
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get settingsCompanion;

  /// Switch label: show the companion character. name is the companion's name (default Pip).
  ///
  /// In en, this message translates to:
  /// **'Show {name}'**
  String settingsCompanionShow(String name);

  /// One-line explanation under the companion switch. name is the companion's name.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves one short, friendly line on some screens.'**
  String settingsCompanionHint(String name);

  /// Label of the text field for the companion's name.
  ///
  /// In en, this message translates to:
  /// **'Companion\'s name'**
  String get settingsPipName;

  /// Helper text under the companion name field.
  ///
  /// In en, this message translates to:
  /// **'Saves when you finish typing.'**
  String get settingsPipNameHelper;

  /// Snackbar after renaming the companion, e.g. 'Mochi it is.'
  ///
  /// In en, this message translates to:
  /// **'{name} it is.'**
  String settingsPipNameSaved(String name);

  /// Settings section header with links to Account & sync and the privacy policy.
  ///
  /// In en, this message translates to:
  /// **'Account and privacy'**
  String get settingsAccountSection;

  /// HUD label at the top of the profile's status panel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get profileStatus;

  /// HUD label before the player's level number.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get profileLevelLabel;

  /// XP earned in the current level out of the XP needed for the next level.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} XP'**
  String profileXpProgress(int current, int total);

  /// XP still needed for the next level.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}'**
  String profileXpToNext(int xp, int level);

  /// Profile section header: XP earned in each life area.
  ///
  /// In en, this message translates to:
  /// **'XP by area'**
  String get profileXpByArea;

  /// Profile section header: earned achievements.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get profileBadges;

  /// How many achievements are earned, next to the Badges header.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total}'**
  String profileBadgesCount(int earned, int total);

  /// Button opening the full achievements list.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get profileBadgesSeeAll;

  /// Shown in the Badges section before any achievement is earned.
  ///
  /// In en, this message translates to:
  /// **'Your first badge is one small step away.'**
  String get profileBadgesEmpty;

  /// Profile link to the shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get profileShop;

  /// Subtitle of the shop link on the profile.
  ///
  /// In en, this message translates to:
  /// **'Spend motes on treats for your companion'**
  String get profileShopSubtitle;

  /// Title of the achievements screen.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achTitle;

  /// Summary at the top of the achievements screen.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} earned'**
  String achEarnedCount(int earned, int total);

  /// Explains how to choose a profile title on the achievements screen.
  ///
  /// In en, this message translates to:
  /// **'Some badges come with a title. Tap one you\'ve earned to wear it.'**
  String get achTitleHint;

  /// The title currently shown under the player's name.
  ///
  /// In en, this message translates to:
  /// **'Your title: {title}'**
  String achCurrentTitle(String title);

  /// When an achievement was earned.
  ///
  /// In en, this message translates to:
  /// **'Earned {date}'**
  String achEarnedOn(DateTime date);

  /// Screen-reader label for an achievement not earned yet.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get achLocked;

  /// On an achievement card: the profile title it grants.
  ///
  /// In en, this message translates to:
  /// **'Title: {title}'**
  String achUnlocksTitle(String title);

  /// Screen-reader label for the check on the badge whose title is worn.
  ///
  /// In en, this message translates to:
  /// **'Your title'**
  String get achWearing;

  /// Button: show this achievement's title under the player's name.
  ///
  /// In en, this message translates to:
  /// **'Use as title'**
  String get achUseTitle;

  /// Button: remove the title shown under the player's name.
  ///
  /// In en, this message translates to:
  /// **'Stop using title'**
  String get achRemoveTitle;

  /// Snackbar after choosing a title.
  ///
  /// In en, this message translates to:
  /// **'You\'re now {title}.'**
  String achTitleSet(String title);

  /// Snackbar after removing the title.
  ///
  /// In en, this message translates to:
  /// **'Title removed.'**
  String get achTitleCleared;

  /// Achievement tier.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get achTierBronze;

  /// Achievement tier.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get achTierSilver;

  /// Achievement tier.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get achTierGold;

  /// Achievement tier.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get achTierPlatinum;

  /// Achievement name: first habit completed.
  ///
  /// In en, this message translates to:
  /// **'First step'**
  String get achFirstHabitName;

  /// Achievement name: a 7-long habit streak.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get achStreak7Name;

  /// Achievement name: a 30-long habit streak.
  ///
  /// In en, this message translates to:
  /// **'Unbroken'**
  String get achStreak30Name;

  /// Achievement name: many meals logged.
  ///
  /// In en, this message translates to:
  /// **'Well fed'**
  String get achMeals50Name;

  /// Achievement name: many activities logged.
  ///
  /// In en, this message translates to:
  /// **'On the move'**
  String get achMoves25Name;

  /// Achievement name: many transactions logged.
  ///
  /// In en, this message translates to:
  /// **'Bookkeeper'**
  String get achSpends100Name;

  /// Achievement name: many quest milestones reached.
  ///
  /// In en, this message translates to:
  /// **'Milestone maker'**
  String get achMilestones10Name;

  /// Achievement name: first quest finished.
  ///
  /// In en, this message translates to:
  /// **'Quest complete'**
  String get achQuestCompleteName;

  /// Achievement name: reaching a player rank, e.g. 'C-rank'.
  ///
  /// In en, this message translates to:
  /// **'{letter}-rank'**
  String achRankName(String letter);

  /// Achievement name: first weekly boss defeated.
  ///
  /// In en, this message translates to:
  /// **'Boss down'**
  String get achFirstBossName;

  /// Achievement name: several weekly bosses defeated.
  ///
  /// In en, this message translates to:
  /// **'Boss hunter'**
  String get achBossHunterName;

  /// Achievement name: first rewarded mini-game played.
  ///
  /// In en, this message translates to:
  /// **'Play time'**
  String get achFirstPlayName;

  /// Achievement name: first shop purchase.
  ///
  /// In en, this message translates to:
  /// **'First treasure'**
  String get achFirstPurchaseName;

  /// Achievement name: the companion reached its final form.
  ///
  /// In en, this message translates to:
  /// **'Fully grown'**
  String get achFullyGrownName;

  /// Achievement goal: habit completions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Complete a habit for the first time.} other{Complete {count} habits.}}'**
  String achHabitsDesc(int count);

  /// Achievement goal: the longest habit streak (in the habit's own days or weeks).
  ///
  /// In en, this message translates to:
  /// **'Reach a streak of {count} on any habit.'**
  String achStreakDesc(int count);

  /// Achievement goal: meals logged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Log a meal.} other{Log {count} meals.}}'**
  String achMealsDesc(int count);

  /// Achievement goal: activities logged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Log an activity that earns XP.} other{Log {count} activities that earn XP.}}'**
  String achMovesDesc(int count);

  /// Achievement goal: money transactions logged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Log a transaction.} other{Log {count} transactions.}}'**
  String achTransactionsDesc(int count);

  /// Achievement goal: quest milestones reached.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reach a quest milestone.} other{Reach {count} quest milestones.}}'**
  String achMilestonesDesc(int count);

  /// Achievement goal: quests finished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish a quest.} other{Finish {count} quests.}}'**
  String achQuestsDesc(int count);

  /// Achievement goal: the player level.
  ///
  /// In en, this message translates to:
  /// **'Reach level {level}.'**
  String achLevelDesc(int level);

  /// Achievement goal: weekly bosses defeated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Defeat a weekly boss.} other{Defeat {count} weekly bosses.}}'**
  String achBossesDesc(int count);

  /// Achievement goal: rewarded mini-game plays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Finish a rewarded game in the Grove.} other{Finish {count} rewarded games in the Grove.}}'**
  String achPlaysDesc(int count);

  /// Achievement goal: shop purchases.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Buy something in the shop.} other{Buy {count} things in the shop.}}'**
  String achPurchasesDesc(int count);

  /// Achievement goal: the level at which the companion is fully grown.
  ///
  /// In en, this message translates to:
  /// **'Help your companion grow all the way: reach level {level}.'**
  String achFullyGrownDesc(int level);

  /// Profile title granted by the 7-streak achievement.
  ///
  /// In en, this message translates to:
  /// **'The Steady'**
  String get achTitleSteady;

  /// Profile title granted by the 30-streak achievement.
  ///
  /// In en, this message translates to:
  /// **'The Unbroken'**
  String get achTitleUnbroken;

  /// Profile title granted by finishing a first quest.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder'**
  String get achTitlePathfinder;

  /// Profile title granted by defeating a first weekly boss.
  ///
  /// In en, this message translates to:
  /// **'Bossbreaker'**
  String get achTitleBossbreaker;

  /// Profile title granted by defeating several weekly bosses.
  ///
  /// In en, this message translates to:
  /// **'Boss Hunter'**
  String get achTitleBossHunter;

  /// Profile title granted when the companion is fully grown.
  ///
  /// In en, this message translates to:
  /// **'Grove Keeper'**
  String get achTitleGroveKeeper;

  /// Divider between Google sign-in and the email form.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// Tooltip of the button revealing the password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// Tooltip of the button hiding the password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// Under the 'Continue as guest' button.
  ///
  /// In en, this message translates to:
  /// **'You can sign in any time from your profile.'**
  String get authGuestNote;

  /// HUD label above who is signed in on the Account & sync screen.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountStatus;

  /// HUD label above the sync status on the Account & sync screen.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get accountSync;

  /// Big number on the Health nutrition panel: calories still available today before reaching the daily target.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal left'**
  String healthKcalLeft(int value);

  /// Big number on the Health nutrition panel when today's calories are above the daily target. Neutral and factual, not a warning.
  ///
  /// In en, this message translates to:
  /// **'{value} kcal over'**
  String healthKcalOver(int value);

  /// Section heading (shown in small capitals) above today's logged food, grouped by meal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s meals'**
  String get healthMealsToday;

  /// Section heading (shown in small capitals) above the list of recent physical-activity sessions.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get healthRecentSessions;

  /// Tooltip and screen reader label of the delete button on a logged food entry or activity session.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String healthDeleteTooltip(String name);

  /// Snack bar after deleting a food entry or activity session; it has an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String healthEntryRemoved(String name);

  /// Heading (shown in small capitals) above foods logged in the last two weeks, at the top of the food picker.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get healthRecentFoods;

  /// Tooltip of the minus button next to a daily target or duration.
  ///
  /// In en, this message translates to:
  /// **'Decrease by {amount}'**
  String healthStepDown(String amount);

  /// Tooltip of the plus button next to a daily target or duration.
  ///
  /// In en, this message translates to:
  /// **'Increase by {amount}'**
  String healthStepUp(String amount);

  /// Small label above the Quests tab title (shown in capitals). A questline is the user's chain of personal quests.
  ///
  /// In en, this message translates to:
  /// **'Questline'**
  String get questsHudLabel;

  /// Speech bubble of Pip, the app's friendly mascot, on the empty Quests tab. Below it are three example quests to pick from.
  ///
  /// In en, this message translates to:
  /// **'Quests are big goals split into small steps. Pick one to start, or make your own.'**
  String get questsPipIntro;

  /// Small label (shown in capitals) above the list of example quests on the empty Quests tab.
  ///
  /// In en, this message translates to:
  /// **'Start with'**
  String get questsStartWithHeader;

  /// Subtitle of an example quest: how many levels it has and how many steps (milestones) its first level starts with, e.g. '5 levels · starts with 3 steps'.
  ///
  /// In en, this message translates to:
  /// **'{levels} levels · starts with {steps, plural, =1{{steps} step} other{{steps} steps}}'**
  String questsTemplateMeta(int levels, int steps);

  /// Example quest (personal goal): be able to run a 10-kilometre race.
  ///
  /// In en, this message translates to:
  /// **'Run a 10K'**
  String get questsTemplateRunTitle;

  /// First step of the example quest 'Run a 10K'.
  ///
  /// In en, this message translates to:
  /// **'Run 2 km without stopping'**
  String get questsTemplateRunStep1;

  /// Second step of the example quest 'Run a 10K'.
  ///
  /// In en, this message translates to:
  /// **'Go for three runs in one week'**
  String get questsTemplateRunStep2;

  /// Third step of the example quest 'Run a 10K': choose when to run it (a race or a personal date).
  ///
  /// In en, this message translates to:
  /// **'Pick a date for your 10K'**
  String get questsTemplateRunStep3;

  /// Example quest (personal goal): read twelve books within the year.
  ///
  /// In en, this message translates to:
  /// **'Read 12 books this year'**
  String get questsTemplateReadTitle;

  /// First step of the example quest 'Read 12 books this year'.
  ///
  /// In en, this message translates to:
  /// **'Choose your first book'**
  String get questsTemplateReadStep1;

  /// Second step of the example quest 'Read 12 books this year'.
  ///
  /// In en, this message translates to:
  /// **'Read 20 pages a day for a week'**
  String get questsTemplateReadStep2;

  /// Third step of the example quest 'Read 12 books this year'.
  ///
  /// In en, this message translates to:
  /// **'Finish your first book'**
  String get questsTemplateReadStep3;

  /// Example quest (personal goal): save enough money to cover three months of essential costs.
  ///
  /// In en, this message translates to:
  /// **'Build a 3-month emergency fund'**
  String get questsTemplateFundTitle;

  /// First step of the example quest 'Build a 3-month emergency fund': work out what one month of rent, food, bills etc. costs.
  ///
  /// In en, this message translates to:
  /// **'Add up one month of essential costs'**
  String get questsTemplateFundStep1;

  /// Second step of the example quest 'Build a 3-month emergency fund'.
  ///
  /// In en, this message translates to:
  /// **'Open a separate savings account'**
  String get questsTemplateFundStep2;

  /// Third step of the example quest 'Build a 3-month emergency fund': a standing order into the savings account.
  ///
  /// In en, this message translates to:
  /// **'Set up an automatic monthly transfer'**
  String get questsTemplateFundStep3;

  /// Button on the empty Quests tab that opens an empty quest editor.
  ///
  /// In en, this message translates to:
  /// **'Create your own quest'**
  String get questsCreateOwnButton;

  /// Short level indicator on a quest card: current level out of the maximum, e.g. 'Lv 2/5'. 'Lv' abbreviates 'Level'.
  ///
  /// In en, this message translates to:
  /// **'Lv {level}/{maxLevel}'**
  String questsCardLevel(int level, int maxLevel);

  /// Milestones (steps) finished out of the milestones of the quest's current level, e.g. '1/3 milestones'.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =0{No milestones yet} =1{{done}/{total} milestone} other{{done}/{total} milestones}}'**
  String questsCardMilestones(int done, int total);

  /// Status on the card of a quest that has been finished at its last level.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get questsStatusCompleted;

  /// Shown on a quest card when every milestone of its level is done and it can move to the next level.
  ///
  /// In en, this message translates to:
  /// **'Ready to level up'**
  String get questsCardReadyToLevelUp;

  /// Shown on a quest card at its last level when every milestone is done and the quest can be finished.
  ///
  /// In en, this message translates to:
  /// **'Ready to complete'**
  String get questsCardReadyToComplete;

  /// Screen reader text of a quest's milestone progress bar.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of 1 milestone done} other{{done} of {total} milestones done}}'**
  String questsMilestonesDoneSemantics(int done, int total);

  /// Small label (shown in capitals) above the quest's level number on the quest screen.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get questsLevelLabel;

  /// Tooltip of the menu button on the quest screen (archive, delete).
  ///
  /// In en, this message translates to:
  /// **'Quest options'**
  String get questsQuestMenuTooltip;

  /// Tooltip of the menu button next to a milestone (rename, delete).
  ///
  /// In en, this message translates to:
  /// **'Milestone options'**
  String get questsMilestoneMenuTooltip;

  /// Menu item that moves an archived quest back to the active quests.
  ///
  /// In en, this message translates to:
  /// **'Unarchive quest'**
  String get questsUnarchiveQuestButton;

  /// Snack bar after archiving a quest; it has an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Quest archived'**
  String get questsArchivedToast;

  /// Snack bar after deleting a quest; it has an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Quest deleted'**
  String get questsDeletedToast;

  /// Snack bar after deleting a milestone (a step of a quest); it has an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Milestone deleted'**
  String get questsMilestoneDeletedToast;

  /// Note on the screen of an archived quest; unarchiving is in the quest's options menu.
  ///
  /// In en, this message translates to:
  /// **'This quest is archived. Unarchive it to keep going.'**
  String get questsArchivedNote;

  /// Shown on the quest screen when the current level has no milestones (steps); an 'Add milestone' field follows.
  ///
  /// In en, this message translates to:
  /// **'No milestones for this level yet.'**
  String get questsNoMilestonesYet;

  /// Shown when a quest level already has the most milestones (steps) allowed.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} milestones per level.'**
  String questsMilestoneLimitHint(int max);

  /// Menu item that renames a milestone (a step of a quest).
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get questsRenameMilestoneAction;

  /// Tooltip of the button that removes a milestone field in the quest editor.
  ///
  /// In en, this message translates to:
  /// **'Remove milestone {number}'**
  String questsRemoveMilestoneTooltip(int number);

  /// Error in the quest editor when every milestone (step) field is empty.
  ///
  /// In en, this message translates to:
  /// **'Add at least one milestone'**
  String get questsMilestoneRequired;

  /// Small uppercase HUD label on the card showing the user's stage on the 5-level money path.
  ///
  /// In en, this message translates to:
  /// **'Money path'**
  String get financeMoneyPathLabel;

  /// Small uppercase HUD label above the list of tips for the current money level.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get financeTipsLabel;

  /// Title of a collapsible section with advice on credit cards/loans and on day-to-day spending at the current money level.
  ///
  /// In en, this message translates to:
  /// **'Cards, loans and everyday spending'**
  String get financeLevelGuideTitle;

  /// Heading of the advice on credit cards and loans at this level. status is a short status text from the level data.
  ///
  /// In en, this message translates to:
  /// **'Cards & loans · {status}'**
  String financeCardsLoansStatus(String status);

  /// Heading of the advice on day-to-day spending at this level. status is a short status text from the level data.
  ///
  /// In en, this message translates to:
  /// **'Everyday spending · {status}'**
  String financeEverydaySpendingStatus(String status);

  /// Small uppercase HUD label above the month's big number: income minus spending (money not spent).
  ///
  /// In en, this message translates to:
  /// **'Not spent'**
  String get financeNotSpentLabel;

  /// Small uppercase HUD label above the list of logged transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get financeTransactionsTitle;

  /// Snack bar after deleting a transaction (it has an Undo action). label is the transaction's note or category.
  ///
  /// In en, this message translates to:
  /// **'{label} deleted'**
  String financeTransactionDeleted(String label);

  /// Label above the date choices (Today, Yesterday, Earlier) in the transaction editor.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get financeDateLabel;

  /// Chip in the transaction editor that opens a date picker for a day before yesterday.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get financeDateEarlier;

  /// Heading of the date picker in the transaction editor: how far back a transaction can be dated.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Log up to {days} day back} other{Log up to {days} days back}}'**
  String financeDatePickerHelp(int days);

  /// Title of the collapsed section in the transaction editor that holds tags and an optional note.
  ///
  /// In en, this message translates to:
  /// **'Tags & note'**
  String get financeTagsAndNote;

  /// Title of the card on the Money screen (and of the page it opens) where the user enters monthly income and bank balance to get a starting level.
  ///
  /// In en, this message translates to:
  /// **'Set your baseline'**
  String get financeBaselineTitle;

  /// Text of the 'Set your baseline' card on the Money screen.
  ///
  /// In en, this message translates to:
  /// **'Add your monthly income and bank balance to find your starting level. It takes a minute.'**
  String get financeBaselineBody;

  /// Button on the 'Set your baseline' card that opens the baseline page.
  ///
  /// In en, this message translates to:
  /// **'Set baseline'**
  String get financeBaselineAction;

  /// One-line privacy note on the baseline page, below the income and balance questions' introduction.
  ///
  /// In en, this message translates to:
  /// **'Your numbers stay on your device and in your private backup.'**
  String get financeOnboardingPrivacy;

  /// Shown on the baseline page: the suggested monthly spending budget and savings goal. budget and savings are formatted money amounts.
  ///
  /// In en, this message translates to:
  /// **'Starting targets: spend up to {budget} and save {savings} a month. You can change them any time.'**
  String financeOnboardingTargets(String budget, String savings);

  /// Name of a weekly boss: a sleepy slime standing for oversleeping. Playful, never scary.
  ///
  /// In en, this message translates to:
  /// **'Snooze Slime'**
  String get bossNameSnoozeSlime;

  /// Name of a weekly boss: a glowing wisp standing for endless phone scrolling.
  ///
  /// In en, this message translates to:
  /// **'Doomscroll Wisp'**
  String get bossNameDoomscrollWisp;

  /// Name of a weekly boss: a friendly heap of things standing for clutter.
  ///
  /// In en, this message translates to:
  /// **'Clutter Golem'**
  String get bossNameClutterGolem;

  /// Name of a weekly boss: a tiny imp standing for impulse buying.
  ///
  /// In en, this message translates to:
  /// **'Impulse Imp'**
  String get bossNameImpulseImp;

  /// One-line description of the Snooze Slime boss.
  ///
  /// In en, this message translates to:
  /// **'It loves the snooze button a little too much.'**
  String get bossFlavourSnoozeSlime;

  /// One-line description of the Doomscroll Wisp boss.
  ///
  /// In en, this message translates to:
  /// **'It glows brighter with every “one more scroll”.'**
  String get bossFlavourDoomscrollWisp;

  /// One-line description of the Clutter Golem boss.
  ///
  /// In en, this message translates to:
  /// **'A friendly heap of things that never got put away.'**
  String get bossFlavourClutterGolem;

  /// One-line description of the Impulse Imp boss.
  ///
  /// In en, this message translates to:
  /// **'It grabs coins for things you didn’t need.'**
  String get bossFlavourImpulseImp;

  /// Screen reader description of the Snooze Slime pixel art.
  ///
  /// In en, this message translates to:
  /// **'Snooze Slime, a sleepy slime in a nightcap'**
  String get bossSpriteSnoozeSlime;

  /// Screen reader description of the Doomscroll Wisp pixel art.
  ///
  /// In en, this message translates to:
  /// **'Doomscroll Wisp, a little wisp lit up by a phone'**
  String get bossSpriteDoomscrollWisp;

  /// Screen reader description of the Clutter Golem pixel art.
  ///
  /// In en, this message translates to:
  /// **'Clutter Golem, a friendly pile of boxes and books'**
  String get bossSpriteClutterGolem;

  /// Screen reader description of the Impulse Imp pixel art.
  ///
  /// In en, this message translates to:
  /// **'Impulse Imp, a small imp hugging a coin'**
  String get bossSpriteImpulseImp;

  /// Small HUD label above the boss's name (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Weekly boss'**
  String get bossScreenLabel;

  /// Days left to beat this week's boss, counting today (the week ends on Sunday).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last day} other{{count} days left}}'**
  String bossDaysLeft(int count);

  /// Short label of the boss's health bar (hit points).
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get bossHpLabel;

  /// The boss's hit points left out of its maximum, e.g. '36 / 100'.
  ///
  /// In en, this message translates to:
  /// **'{hp} / {max}'**
  String bossHpValue(int hp, int max);

  /// Screen reader label of the boss's health bar.
  ///
  /// In en, this message translates to:
  /// **'Boss health {hp} of {max}'**
  String bossHpSemantics(int hp, int max);

  /// How the weekly boss takes damage. cap is the most damage per day.
  ///
  /// In en, this message translates to:
  /// **'Habits, meals, workouts and money you log this week all hit the boss, and finished quests and level-ups hit hardest. The boss takes at most {cap} damage a day.'**
  String bossRule(int cap);

  /// HUD label above the list of this week's latest hits on the boss (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Last hits'**
  String get bossLastHits;

  /// Shown instead of the hit list before anything hit the boss this week.
  ///
  /// In en, this message translates to:
  /// **'No hits yet. Finish a habit or log a meal to land the first one.'**
  String get bossNoHits;

  /// Damage dealt to the boss, shown with a minus sign, e.g. '−8'.
  ///
  /// In en, this message translates to:
  /// **'−{damage}'**
  String bossDamage(int damage);

  /// Screen reader text of one hit in the list.
  ///
  /// In en, this message translates to:
  /// **'{label}, {damage} damage'**
  String bossHitSemantics(String label, int damage);

  /// Hit list label for a habit completion whose habit no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Habit done'**
  String get bossHitHabit;

  /// Hit list label: a logged meal hit the boss.
  ///
  /// In en, this message translates to:
  /// **'Meal logged'**
  String get bossHitMeal;

  /// Hit list label: a logged workout or activity hit the boss.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get bossHitActivity;

  /// Hit list label: a logged transaction hit the boss.
  ///
  /// In en, this message translates to:
  /// **'Money logged'**
  String get bossHitMoney;

  /// Hit list label: a finished quest milestone hit the boss.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get bossHitMilestone;

  /// Hit list label: a level-up hit the boss.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get bossHitLevelUp;

  /// Hit list label: a completed quest hit the boss.
  ///
  /// In en, this message translates to:
  /// **'Quest complete'**
  String get bossHitQuest;

  /// Hit list label for any other kind of progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get bossHitOther;

  /// Reward card title: the boss must be beaten before the week ends.
  ///
  /// In en, this message translates to:
  /// **'Defeat it by Sunday'**
  String get bossRewardTitle;

  /// Reward card body: what beating the boss pays. Motes are the shop currency.
  ///
  /// In en, this message translates to:
  /// **'{motes} motes. Your first boss, and your fourth, also earn a title.'**
  String bossRewardBody(int motes);

  /// Shown once this week's boss is beaten; date is the weekday it fell.
  ///
  /// In en, this message translates to:
  /// **'Defeated on {date}'**
  String bossDefeatedTitle(DateTime date);

  /// Reward line under 'Defeated on …'.
  ///
  /// In en, this message translates to:
  /// **'+{motes} motes for Pip’s grove. A new boss arrives on Monday.'**
  String bossDefeatedBody(int motes);

  /// Small badge on the battle stage once the boss is beaten.
  ///
  /// In en, this message translates to:
  /// **'Defeated'**
  String get bossDefeatedBadge;

  /// HUD label of the recap of last week's boss (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get bossLastWeekLabel;

  /// Recap: last week's boss was defeated. name is a boss name.
  ///
  /// In en, this message translates to:
  /// **'You beat the {name}.'**
  String bossLastWeekBeaten(String name);

  /// Recap: last week's boss survived. Calm, never scolding.
  ///
  /// In en, this message translates to:
  /// **'The {name} got away with {hp} HP left. This week is a fresh start.'**
  String bossLastWeekEscaped(String name, int hp);

  /// Small HUD label above the shop title (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopScreenLabel;

  /// Title of the shop, where motes buy Pip accessories and grove decorations.
  ///
  /// In en, this message translates to:
  /// **'Treats for Pip'**
  String get shopTitle;

  /// Screen reader text of a mote amount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} mote} other{{count} motes}}'**
  String shopMotesSemantics(int count);

  /// Shop section: things Pip wears.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get shopTabAccessories;

  /// Shop section: things placed in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get shopTabDecorations;

  /// Explains where motes come from.
  ///
  /// In en, this message translates to:
  /// **'Motes come from rewarded plays in Pip’s grove, achievements and the weekly boss. They never change your XP.'**
  String get shopHint;

  /// Title of a gentle notice about a purchase that couldn't be paid yet.
  ///
  /// In en, this message translates to:
  /// **'A purchase is waiting for motes'**
  String get shopUnfundedTitle;

  /// Explains an unpaid purchase made on another device. items is one or more item names.
  ///
  /// In en, this message translates to:
  /// **'Waiting for motes: {items}. Purchases made on another device before there were enough motes unlock on their own once you have enough.'**
  String shopUnfundedBody(String items);

  /// Item card state: Pip is wearing this accessory.
  ///
  /// In en, this message translates to:
  /// **'Wearing'**
  String get shopStateWearing;

  /// Item card state: bought, not in use.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopStateOwned;

  /// Item card state: this decoration is shown in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'In the grove'**
  String get shopStateInGrove;

  /// Item card state: this owned decoration is hidden from the grove.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get shopStateHidden;

  /// Item card state: the player's rank is too low to buy it.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {letter}-rank'**
  String shopStateLocked(String letter);

  /// Item card state: motes still needed to buy it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more mote} other{{count} more motes}}'**
  String shopStateNeedMore(int count);

  /// Item card state: bought on another device, not paid for yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for motes'**
  String get shopStateWaiting;

  /// Shop accessory for Pip.
  ///
  /// In en, this message translates to:
  /// **'Bandana'**
  String get shopItemBandana;

  /// Shop accessory for Pip: a small bell on a ribbon.
  ///
  /// In en, this message translates to:
  /// **'Bell'**
  String get shopItemBell;

  /// Shop accessory for Pip.
  ///
  /// In en, this message translates to:
  /// **'Cape'**
  String get shopItemCape;

  /// Shop accessory for Pip: two leaves worn like wings.
  ///
  /// In en, this message translates to:
  /// **'Leaf wings'**
  String get shopItemLeafWings;

  /// Shop accessory Pip holds: a small lantern.
  ///
  /// In en, this message translates to:
  /// **'Lantern'**
  String get shopItemLantern;

  /// Shop accessory Pip holds: a small book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get shopItemBook;

  /// Grove decoration: a lamp post.
  ///
  /// In en, this message translates to:
  /// **'Lantern post'**
  String get shopItemLanternPost;

  /// Grove decoration.
  ///
  /// In en, this message translates to:
  /// **'Flower bed'**
  String get shopItemFlowerBed;

  /// Grove decoration: a small wooden bench.
  ///
  /// In en, this message translates to:
  /// **'Bench'**
  String get shopItemBench;

  /// Grove decoration: stepping stones.
  ///
  /// In en, this message translates to:
  /// **'Stone path'**
  String get shopItemStonePath;

  /// Grove decoration: hanging stars that turn in the breeze.
  ///
  /// In en, this message translates to:
  /// **'Star mobile'**
  String get shopItemStarMobile;

  /// Grove decoration: a koi fish for the pond.
  ///
  /// In en, this message translates to:
  /// **'Koi'**
  String get shopItemKoi;

  /// Shop description of the bandana.
  ///
  /// In en, this message translates to:
  /// **'A soft scarf for small adventures.'**
  String get shopDescBandana;

  /// Shop description of the bell.
  ///
  /// In en, this message translates to:
  /// **'A little bell that jingles when Pip hops.'**
  String get shopDescBell;

  /// Shop description of the cape.
  ///
  /// In en, this message translates to:
  /// **'A short cape for brave days.'**
  String get shopDescCape;

  /// Shop description of the leaf wings.
  ///
  /// In en, this message translates to:
  /// **'Two leaves that flutter like wings.'**
  String get shopDescLeafWings;

  /// Shop description of the lantern.
  ///
  /// In en, this message translates to:
  /// **'A tiny lantern for late walks.'**
  String get shopDescLantern;

  /// Shop description of the book.
  ///
  /// In en, this message translates to:
  /// **'A pocket book for quiet moments.'**
  String get shopDescBook;

  /// Shop description of the lantern post.
  ///
  /// In en, this message translates to:
  /// **'A warm light beside the path.'**
  String get shopDescLanternPost;

  /// Shop description of the flower bed.
  ///
  /// In en, this message translates to:
  /// **'A patch of calm blooms.'**
  String get shopDescFlowerBed;

  /// Shop description of the bench.
  ///
  /// In en, this message translates to:
  /// **'A place to sit and rest a while.'**
  String get shopDescBench;

  /// Shop description of the stone path.
  ///
  /// In en, this message translates to:
  /// **'Stepping stones through the grass.'**
  String get shopDescStonePath;

  /// Shop description of the star mobile.
  ///
  /// In en, this message translates to:
  /// **'Little stars that turn in the breeze.'**
  String get shopDescStarMobile;

  /// Shop description of the koi.
  ///
  /// In en, this message translates to:
  /// **'A slow, happy koi for the pond.'**
  String get shopDescKoi;

  /// Where Pip wears this accessory. Pip wears one accessory per spot.
  ///
  /// In en, this message translates to:
  /// **'Worn at the neck'**
  String get shopSlotNeck;

  /// Where Pip wears this accessory.
  ///
  /// In en, this message translates to:
  /// **'Worn on the back'**
  String get shopSlotBack;

  /// Where Pip wears this accessory: carried in hand.
  ///
  /// In en, this message translates to:
  /// **'Held by Pip'**
  String get shopSlotHeld;

  /// Where a decoration goes once bought.
  ///
  /// In en, this message translates to:
  /// **'Placed in Pip’s grove'**
  String get shopDecorationNote;

  /// Screen reader label of an accessory preview.
  ///
  /// In en, this message translates to:
  /// **'Pip wearing the {item}'**
  String shopPreviewAccessory(String item);

  /// Button that buys the item.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price} motes'**
  String shopBuyButton(int price);

  /// Title of the purchase confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Buy the {item}?'**
  String shopBuyConfirmTitle(String item);

  /// Body of the purchase confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'It costs {price} motes. You’ll have {left} left.'**
  String shopBuyConfirmBody(int price, int left);

  /// Confirm button of the purchase dialog.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shopBuyConfirm;

  /// Snack bar after a successful purchase.
  ///
  /// In en, this message translates to:
  /// **'The {item} is yours!'**
  String shopResultOk(String item);

  /// Snack bar when a purchase fails for lack of motes.
  ///
  /// In en, this message translates to:
  /// **'Not enough motes yet.'**
  String get shopResultNotEnough;

  /// Snack bar when the player's rank is too low.
  ///
  /// In en, this message translates to:
  /// **'This unlocks at {letter}-rank.'**
  String shopResultRankLocked(String letter);

  /// Snack bar when the item was already bought.
  ///
  /// In en, this message translates to:
  /// **'You already own this.'**
  String get shopResultAlreadyOwned;

  /// Snack bar when the item is not sold.
  ///
  /// In en, this message translates to:
  /// **'This item isn’t in the shop any more.'**
  String get shopResultUnknown;

  /// Shown when the player can't afford an item.
  ///
  /// In en, this message translates to:
  /// **'You have {balance} motes. Rewarded plays in the grove and the weekly boss earn more.'**
  String shopNotEnoughHint(int balance);

  /// Shown on an item the player's rank can't buy yet.
  ///
  /// In en, this message translates to:
  /// **'Reach {letter}-rank (level {level}) to buy this.'**
  String shopLockedHint(String letter, int level);

  /// Shown on an item bought elsewhere that isn't paid for yet.
  ///
  /// In en, this message translates to:
  /// **'Bought on another device. It unlocks once you have {price} motes.'**
  String shopWaitingHint(int price);

  /// Disabled buy button of an item the player can't buy yet.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get shopLockedButton;

  /// Button: Pip puts on this accessory.
  ///
  /// In en, this message translates to:
  /// **'Wear'**
  String get shopWear;

  /// Button: Pip takes off this accessory.
  ///
  /// In en, this message translates to:
  /// **'Take off'**
  String get shopTakeOff;

  /// Hint: wearing this replaces the accessory in the same spot.
  ///
  /// In en, this message translates to:
  /// **'Pip takes off the {item} to wear this.'**
  String shopWearReplaces(String item);

  /// Button: show this decoration in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Show in grove'**
  String get shopShowInGrove;

  /// Button: hide this decoration from Pip's grove (it stays owned).
  ///
  /// In en, this message translates to:
  /// **'Hide from grove'**
  String get shopHideFromGrove;

  /// Screen reader label of Pip, the pixel companion, e.g. 'Pip, happy, Bud form'.
  ///
  /// In en, this message translates to:
  /// **'{name}, {mood}, {form} form'**
  String pipSemantics(String name, String mood, String form);

  /// Pip's calm expression, used inside the screen reader label 'Pip, calm, Sprout form'.
  ///
  /// In en, this message translates to:
  /// **'calm'**
  String get pipMoodNeutral;

  /// Pip's happy expression, used inside the screen reader label.
  ///
  /// In en, this message translates to:
  /// **'happy'**
  String get pipMoodHappy;

  /// Pip's cheering expression (level ups, quest done), used inside the screen reader label.
  ///
  /// In en, this message translates to:
  /// **'cheering'**
  String get pipMoodCheer;

  /// Pip's thinking expression (tips), used inside the screen reader label.
  ///
  /// In en, this message translates to:
  /// **'thinking'**
  String get pipMoodThinking;

  /// Pip's sleepy expression (rest days, late nights), used inside the screen reader label.
  ///
  /// In en, this message translates to:
  /// **'sleepy'**
  String get pipMoodSleepy;

  /// Name of Pip's E-rank form: a single sprout on its head.
  ///
  /// In en, this message translates to:
  /// **'Sprout'**
  String get pipFormSprout;

  /// Name of Pip's D-rank form: two leaves on its head.
  ///
  /// In en, this message translates to:
  /// **'Two leaves'**
  String get pipFormTwoLeaves;

  /// Name of Pip's C-rank form: a flower bud on its head.
  ///
  /// In en, this message translates to:
  /// **'Bud'**
  String get pipFormBud;

  /// Name of Pip's B-rank form: an open flower on its head.
  ///
  /// In en, this message translates to:
  /// **'Bloom'**
  String get pipFormBloom;

  /// Name of Pip's A-rank form: a crown of leaves.
  ///
  /// In en, this message translates to:
  /// **'Leaf crown'**
  String get pipFormLeafCrown;

  /// Name of Pip's S-rank form: a golden crown.
  ///
  /// In en, this message translates to:
  /// **'Crown'**
  String get pipFormCrown;

  /// Screen reader hint on Pip's one-line message row: tapping it opens Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Opens {name}\'s grove'**
  String pipNoticeHint(String name);

  /// Pip's line on Today when every daily quest is done.
  ///
  /// In en, this message translates to:
  /// **'All done for today. Nice work.'**
  String get pipLineAllDone;

  /// Pip's line on Today in the evening, when habits with a running streak are still open. Encouraging, never guilt.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One more habit today keeps its streak going.} other{{count} more habits today keep their streaks going.}}'**
  String pipLineStreakAtRisk(int count);

  /// Pip's line on Today late at night while daily quests are still open. Gentle, no guilt.
  ///
  /// In en, this message translates to:
  /// **'It\'s late. Whatever\'s left can wait for tomorrow.'**
  String get pipLineLateNight;

  /// Pip's line on Today when a habit was missed once (the 'never miss twice' rule).
  ///
  /// In en, this message translates to:
  /// **'Missed yesterday? One miss is fine. Just don\'t miss twice.'**
  String get pipLineMissedYesterday;

  /// Pip's line on Today in the afternoon when no food has been logged.
  ///
  /// In en, this message translates to:
  /// **'No meal logged yet today. Want to add one?'**
  String get pipLineMealNotLogged;

  /// Pip's line on Today when the player is close to the next level.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}. You\'re close.'**
  String pipLineCloseToLevel(int xp, int level);

  /// Pip (speaking as itself) on Today when its next evolution (a new form at the next rank) is a level or two away.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One more level until my next form.} other{{count} levels until my next form.}}'**
  String pipLineEvolutionSoon(int count);

  /// Pip's line on Today when the user has habits but none is scheduled today.
  ///
  /// In en, this message translates to:
  /// **'No habits due today. Rest counts too.'**
  String get pipLineRestDay;

  /// Pip's line on Today for a new user who has not set anything up yet.
  ///
  /// In en, this message translates to:
  /// **'Start with one small thing. I\'ll keep track.'**
  String get pipLineNewUser;

  /// Pip's default line on Today: how many daily quests are still open.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One daily quest left. Small steps count.} other{{count} daily quests left. Small steps count.}}'**
  String pipLineQuestsLeft(int count);

  /// Small HUD label at the top of Today (shown in capitals), e.g. 'Saturday · September 26'.
  ///
  /// In en, this message translates to:
  /// **'{weekday} · {date}'**
  String todayDateLabel(String weekday, String date);

  /// Today page heading before noon.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String todayGreetingMorning(String name);

  /// Today page heading in the afternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String todayGreetingAfternoon(String name);

  /// Today page heading in the evening and at night.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String todayGreetingEvening(String name);

  /// Today page heading before noon when the user's name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get todayGreetingMorningPlain;

  /// Today page heading in the afternoon when the user's name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get todayGreetingAfternoonPlain;

  /// Today page heading in the evening when the user's name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get todayGreetingEveningPlain;

  /// Tooltip and screen reader label of the round profile button on Today.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get todayProfileTooltip;

  /// HUD label (shown in capitals) at the top of the status panel on Today.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get todayStatusLabel;

  /// HUD label (shown in capitals) next to the big player level number.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get todayLevelLabel;

  /// Under the XP bar: XP earned in the current level out of what the level needs, e.g. '740 / 1,200 XP'.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} XP'**
  String todayXpProgress(int current, int total);

  /// Under the XP bar: XP still needed for the next level.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}'**
  String todayXpToNext(int xp, int level);

  /// Screen reader label of the XP progress bar on Today.
  ///
  /// In en, this message translates to:
  /// **'XP toward level {level}'**
  String todayXpBarLabel(int level);

  /// Status panel stat under 'Habits': habits done today out of habits due today, e.g. '3/5'.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String todayStatHabitsValue(int done, int total);

  /// Screen reader label of the Habits stat in the status panel.
  ///
  /// In en, this message translates to:
  /// **'Habits: {done} of {total} done today'**
  String todayStatHabitsSemantics(int done, int total);

  /// Screen reader label of the Health stat (calories eaten today) in the status panel.
  ///
  /// In en, this message translates to:
  /// **'Health: {kcal} kcal logged today'**
  String todayStatHealthSemantics(int kcal);

  /// Screen reader label of the Money stat (income minus spending this month) in the status panel.
  ///
  /// In en, this message translates to:
  /// **'Money: {amount} net this month'**
  String todayStatMoneySemantics(String amount);

  /// Screen reader label of the Quests stat (active quests) in the status panel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Quests: {count} active} other{Quests: {count} active}}'**
  String todayStatQuestsSemantics(int count);

  /// Status panel stat when there is nothing to show yet for an area (a dash).
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get todayStatNone;

  /// Screen reader label of a status panel stat with nothing to show yet.
  ///
  /// In en, this message translates to:
  /// **'{area}: nothing yet'**
  String todayStatNoneSemantics(String area);

  /// HUD section label (shown in capitals) above today's checklist.
  ///
  /// In en, this message translates to:
  /// **'Daily quests'**
  String get todayDailyQuests;

  /// Next to the 'Daily quests' label: how many of today's quests are done.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String todayQuestsProgress(int done, int total);

  /// Shown instead of the daily quest list when it is empty (e.g. the chosen focus areas have nothing today).
  ///
  /// In en, this message translates to:
  /// **'Nothing on today\'s list. Enjoy the quiet.'**
  String get todayQuestsEmpty;

  /// Daily quest: log any food today.
  ///
  /// In en, this message translates to:
  /// **'Log a meal'**
  String get todayQuestMeal;

  /// Daily quest: log an activity of at least this many minutes.
  ///
  /// In en, this message translates to:
  /// **'Move for {minutes} minutes'**
  String todayQuestMove(int minutes);

  /// Daily quest: log a money transaction today.
  ///
  /// In en, this message translates to:
  /// **'Log today\'s spending'**
  String get todayQuestSpend;

  /// Daily quest list invitation for users without habits (opens the habit editor).
  ///
  /// In en, this message translates to:
  /// **'Start your first habit'**
  String get todayQuestSetupHabit;

  /// Second line of the 'Start your first habit' invitation.
  ///
  /// In en, this message translates to:
  /// **'Something small you can do every day'**
  String get todayQuestSetupHabitSubtitle;

  /// Daily quest list invitation for users without an active quest (opens the quest editor).
  ///
  /// In en, this message translates to:
  /// **'Start a quest'**
  String get todayQuestSetupQuest;

  /// Second line of the 'Start a quest' invitation.
  ///
  /// In en, this message translates to:
  /// **'A big goal, split into small steps'**
  String get todayQuestSetupQuestSubtitle;

  /// Daily quest list invitation for users who have not set up money tracking.
  ///
  /// In en, this message translates to:
  /// **'Set up money tracking'**
  String get todayQuestSetupMoney;

  /// Second line of the 'Set up money tracking' invitation.
  ///
  /// In en, this message translates to:
  /// **'Takes about a minute'**
  String get todayQuestSetupMoneySubtitle;

  /// Reward chip on a daily quest, and the XP orb after completing one.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String todayRewardXp(int xp);

  /// Tooltip and screen reader label of the round tick button of an open daily quest.
  ///
  /// In en, this message translates to:
  /// **'Complete: {title}'**
  String todayCompleteAction(String title);

  /// Screen reader label of the tick of a daily quest that is done (and cannot be undone here).
  ///
  /// In en, this message translates to:
  /// **'{title}, done'**
  String todayDoneStatus(String title);

  /// Tooltip and screen reader label of the tick of a done habit or milestone; tapping it takes the completion back.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done: {title}'**
  String todayUndoAction(String title);

  /// Snack bar (with Undo) after completing a daily quest that earned no XP (e.g. daily cap reached).
  ///
  /// In en, this message translates to:
  /// **'{title} done'**
  String todayQuestDoneSnack(String title);

  /// Snack bar (with Undo) after completing a daily quest: the XP it earned.
  ///
  /// In en, this message translates to:
  /// **'{title} done · +{xp} XP'**
  String todayQuestDoneXpSnack(String title, int xp);

  /// Screen reader label of the step dots on the welcome flow.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStep(int step, int total);

  /// Welcome flow: skips the current step.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Welcome flow: tooltip of the back button (previous step).
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// Welcome flow: main button to the next step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Welcome flow, first step: Pip introduces itself in a speech bubble.
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m {name}. I\'ll keep track of your progress and nudge you, gently.'**
  String onboardingMeetPip(String name);

  /// HUD label (shown in capitals) under Pip on the welcome flow, e.g. 'E-rank · Sprout'.
  ///
  /// In en, this message translates to:
  /// **'{rank}-rank · {form}'**
  String onboardingPipForm(String rank, String form);

  /// Welcome flow: Pip asks for the user's name (label of the name field).
  ///
  /// In en, this message translates to:
  /// **'What should I call you?'**
  String get onboardingNameQuestion;

  /// Placeholder of the name field on the welcome flow.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onboardingNameHint;

  /// Small note under the name field on the welcome flow.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Profile.'**
  String get onboardingNameNote;

  /// Pip's speech bubble on the focus step once the user gave a name.
  ///
  /// In en, this message translates to:
  /// **'Nice to meet you, {name}.'**
  String onboardingFocusGreeting(String name);

  /// Welcome flow: heading of the focus areas step.
  ///
  /// In en, this message translates to:
  /// **'What would you like to work on?'**
  String get onboardingFocusQuestion;

  /// Welcome flow: note under the focus area chips.
  ///
  /// In en, this message translates to:
  /// **'Pick any. Your daily quests follow them; none picked means all.'**
  String get onboardingFocusNote;

  /// Welcome flow: heading of the first-habit step.
  ///
  /// In en, this message translates to:
  /// **'Pick a first habit'**
  String get onboardingHabitQuestion;

  /// Welcome flow: note under the first-habit heading.
  ///
  /// In en, this message translates to:
  /// **'Small is the point. You can change it anytime.'**
  String get onboardingHabitNote;

  /// Welcome flow: button that creates the chosen habit and finishes.
  ///
  /// In en, this message translates to:
  /// **'Start with this habit'**
  String get onboardingHabitStart;

  /// Welcome flow: finishes the flow without a habit (opens Today).
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get onboardingFinish;

  /// First-habit template name.
  ///
  /// In en, this message translates to:
  /// **'Read 10 pages'**
  String get onboardingHabitRead;

  /// First-habit template name.
  ///
  /// In en, this message translates to:
  /// **'Drink a glass of water'**
  String get onboardingHabitWater;

  /// First-habit template name.
  ///
  /// In en, this message translates to:
  /// **'Walk for 10 minutes'**
  String get onboardingHabitWalk;

  /// First-habit template name.
  ///
  /// In en, this message translates to:
  /// **'Stretch for 5 minutes'**
  String get onboardingHabitStretch;

  /// First-habit template name.
  ///
  /// In en, this message translates to:
  /// **'Meditate for 5 minutes'**
  String get onboardingHabitMeditate;

  /// First-habit template name.
  ///
  /// In en, this message translates to:
  /// **'Plan tomorrow'**
  String get onboardingHabitPlan;

  /// Second line of a first-habit template: its category and daily minutes.
  ///
  /// In en, this message translates to:
  /// **'{category} · {minutes} min a day'**
  String onboardingHabitMeta(String category, int minutes);

  /// Snack bar when the first habit could not be created on the welcome flow.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the habit. You can add it later from Habits.'**
  String get onboardingHabitCreateError;

  /// Small HUD label above the grove title (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Pip’s grove'**
  String get groveHud;

  /// Title of Pip's Grove, the calm mini-game hub.
  ///
  /// In en, this message translates to:
  /// **'Take a break'**
  String get groveTitle;

  /// Screen reader description of the pixel-art grove scene.
  ///
  /// In en, this message translates to:
  /// **'Pip’s grove: a pond, a glowing tree and the weekly notice board'**
  String get groveSceneLabel;

  /// Name of the hopping mini game; hotspot button by the pond.
  ///
  /// In en, this message translates to:
  /// **'Pip Hop'**
  String get groveHop;

  /// Screen reader hint of the Pip Hop hotspot.
  ///
  /// In en, this message translates to:
  /// **'Play a hopping game at the pond'**
  String get groveHopHint;

  /// Hotspot button by the tree that opens the breathing exercise.
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get groveBreathe;

  /// Screen reader hint of the Breathe hotspot.
  ///
  /// In en, this message translates to:
  /// **'Breathe slowly with Pip'**
  String get groveBreatheHint;

  /// Hotspot button on the notice board that opens the weekly boss.
  ///
  /// In en, this message translates to:
  /// **'Weekly Boss'**
  String get groveBoss;

  /// Screen reader hint of the Weekly Boss hotspot.
  ///
  /// In en, this message translates to:
  /// **'See this week’s boss'**
  String get groveBossHint;

  /// Button that opens the shop (decorations and accessories bought with motes).
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get groveShop;

  /// Heading over the list of the grove's games and the weekly boss, shown beside the scene on large screens.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get groveGames;

  /// Screen reader hint of the Shop button.
  ///
  /// In en, this message translates to:
  /// **'Spend motes on decorations and accessories'**
  String get groveShopHint;

  /// Title of the panel counting today's mini-game plays that pay motes.
  ///
  /// In en, this message translates to:
  /// **'Rewarded plays today'**
  String get grovePlaysTitle;

  /// Rewarded plays still available today out of the daily maximum, e.g. '2 of 3'.
  ///
  /// In en, this message translates to:
  /// **'{left} of {max}'**
  String grovePlaysCount(int left, int max);

  /// Screen reader summary of the rewarded plays panel.
  ///
  /// In en, this message translates to:
  /// **'Rewarded plays left today: {left} of {max}. Used today: {used}.'**
  String grovePlaysSemantics(int left, int max, int used);

  /// Explains how rewarded plays are earned and that games never give XP.
  ///
  /// In en, this message translates to:
  /// **'Each daily quest you finish earns a play. Games give motes for Pip’s grove, never XP.'**
  String get grovePlaysBody;

  /// A number of motes (the grove currency), for screen readers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} mote} other{{count} motes}}'**
  String groveMotesLabel(int count);

  /// The word after a motes number in the motes chip ('240 motes').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{mote} other{motes}}'**
  String groveMotesUnit(int count);

  /// Shown while a finished mini-game play is being recorded.
  ///
  /// In en, this message translates to:
  /// **'Saving your play…'**
  String get groveRewardSaving;

  /// Motes a rewarded mini-game play paid.
  ///
  /// In en, this message translates to:
  /// **'+{motes} motes for Pip’s grove'**
  String groveRewardEarned(int motes);

  /// A finished play paid nothing because no rewarded play is unlocked right now.
  ///
  /// In en, this message translates to:
  /// **'Practice run. Finish a daily quest to earn a rewarded play.'**
  String get groveRewardPractice;

  /// A finished play paid nothing because all of today's rewarded plays are used.
  ///
  /// In en, this message translates to:
  /// **'Practice run. All {max} rewarded plays are used today.'**
  String groveRewardAllUsed(int max);

  /// Button that leaves a mini game and returns to Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Back to grove'**
  String get groveBackToGrove;

  /// Tooltip of the button that pauses a mini game.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get grovePause;

  /// Title of the sheet shown while a mini game is paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get grovePaused;

  /// Continues a paused mini game.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get groveResume;

  /// Restarts a paused mini game from the beginning.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get groveStartOver;

  /// How to play Pip Hop, shown at the bottom of the game.
  ///
  /// In en, this message translates to:
  /// **'Tap to hop · hold for a higher jump'**
  String get hopHint;

  /// Screen reader label of the Pip Hop play area.
  ///
  /// In en, this message translates to:
  /// **'Pip Hop. Tap to hop, hold for a higher jump.'**
  String get hopGameLabel;

  /// Screen reader text of the Pip Hop timer.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{{seconds} second left} other{{seconds} seconds left}}'**
  String hopTimeLeft(int seconds);

  /// Screen reader text of the Pip Hop hearts (lives).
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} hearts left'**
  String hopHearts(int left, int total);

  /// Pip Hop results title when the 60 seconds are over.
  ///
  /// In en, this message translates to:
  /// **'Time’s up!'**
  String get hopTimeUp;

  /// Pip Hop results title when Pip fell in the water too often.
  ///
  /// In en, this message translates to:
  /// **'Out of hearts'**
  String get hopOutOfHearts;

  /// Label of the Pip Hop score (motes collected plus pads landed).
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get hopScore;

  /// Label: motes collected in a Pip Hop run.
  ///
  /// In en, this message translates to:
  /// **'Motes'**
  String get hopMotes;

  /// Label: lily pads landed on in a Pip Hop run.
  ///
  /// In en, this message translates to:
  /// **'Pads'**
  String get hopPads;

  /// Label: best Pip Hop score on this device.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get hopBest;

  /// Shown when a Pip Hop run beat the best score.
  ///
  /// In en, this message translates to:
  /// **'New best!'**
  String get hopNewBest;

  /// Starts another Pip Hop run.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get hopPlayAgain;

  /// HUD title of the breathing exercise (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Breathe with Pip'**
  String get breatheHud;

  /// Chip naming the breathing pattern: box breathing, 4 seconds per step.
  ///
  /// In en, this message translates to:
  /// **'Box · 4-4-4-4'**
  String get breathePattern;

  /// Screen reader text of the breathing pattern chip.
  ///
  /// In en, this message translates to:
  /// **'Box breathing: breathe in, hold, breathe out and hold, 4 seconds each'**
  String get breathePatternLabel;

  /// Shown during the short countdown before the first breath.
  ///
  /// In en, this message translates to:
  /// **'Get ready'**
  String get breatheGetReady;

  /// Breathing phase: inhale.
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get breatheIn;

  /// Breathing phase: hold the breath.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get breatheHold;

  /// Breathing phase: exhale.
  ///
  /// In en, this message translates to:
  /// **'Breathe out'**
  String get breatheOut;

  /// Which breath of the exercise this is (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Breath {current} of {total}'**
  String breatheCycle(int current, int total);

  /// How to follow the breathing guide; holding is optional guidance.
  ///
  /// In en, this message translates to:
  /// **'Hold anywhere while you breathe in.\nLet go to breathe out.'**
  String get breatheHint;

  /// Chip naming a mindfulness habit due today that this exercise can count for.
  ///
  /// In en, this message translates to:
  /// **'Finishing counts toward {habit}'**
  String breatheCountsToward(String habit);

  /// Title of the sheet after the breathing exercise.
  ///
  /// In en, this message translates to:
  /// **'Nicely done'**
  String get breatheFinishedTitle;

  /// Summary after the breathing exercise.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One slow breath with Pip.} other{{count} slow breaths with Pip.}}'**
  String breatheFinishedBody(int count);

  /// Button that completes today's mindfulness habit after breathing.
  ///
  /// In en, this message translates to:
  /// **'Mark {habit} done'**
  String breatheMarkDone(String habit);

  /// Confirmation after marking the habit done.
  ///
  /// In en, this message translates to:
  /// **'{habit} is done for today'**
  String breatheMarkedDone(String habit);

  /// Starts the breathing exercise again.
  ///
  /// In en, this message translates to:
  /// **'Breathe again'**
  String get breatheAgain;

  /// Small HUD label at the top of the level-up sheet (shown in capitals). Also the sheet's screen reader label.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get celebrateLevelUp;

  /// Small HUD label before the big new level number on the level-up sheet (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get celebrateLevel;

  /// Compact level under the small 'before' Pip on the level-up sheet, e.g. 'Lv 12'.
  ///
  /// In en, this message translates to:
  /// **'Lv {level}'**
  String celebrateLevelShort(int level);

  /// Screen reader label for the before and after pictures of Pip, the pixel companion, on the level-up sheet. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} went from level {from} to level {to}'**
  String celebratePipGrewLabel(String name, int from, int to);

  /// Name of a growth mark Pip (the pixel companion) gains at a level-up: a small spot on its body.
  ///
  /// In en, this message translates to:
  /// **'Spot'**
  String get celebrateMarkSpot;

  /// Name of a growth mark Pip gains at a level-up: a sash across its body.
  ///
  /// In en, this message translates to:
  /// **'Sash'**
  String get celebrateMarkSash;

  /// Name of a growth mark Pip gains at a level-up: a little sparkle next to it.
  ///
  /// In en, this message translates to:
  /// **'Spark'**
  String get celebrateMarkSpark;

  /// Name of a growth mark Pip gains at a level-up: little arms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get celebrateMarkArms;

  /// Name of a growth mark Pip gains at a level-up: a tassel on its head.
  ///
  /// In en, this message translates to:
  /// **'Tassel'**
  String get celebrateMarkTassel;

  /// Name of a growth mark Pip gains at a level-up: a shine in its eyes.
  ///
  /// In en, this message translates to:
  /// **'Eye glint'**
  String get celebrateMarkEyeGlint;

  /// Name of a growth mark Pip gains at a level-up: rosy cheeks.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get celebrateMarkBlush;

  /// Name of a growth mark Pip gains at a level-up: a small pin showing the rank.
  ///
  /// In en, this message translates to:
  /// **'Rank pin'**
  String get celebrateMarkRankPin;

  /// Name of a growth mark Pip gains at a level-up: a soft glow around it.
  ///
  /// In en, this message translates to:
  /// **'Aura'**
  String get celebrateMarkAura;

  /// Name of a growth mark Pip gains at a level-up: a golden outline.
  ///
  /// In en, this message translates to:
  /// **'Gold rim'**
  String get celebrateMarkGoldRim;

  /// Small tag under Pip naming the growth mark just gained, e.g. '+ Spark'.
  ///
  /// In en, this message translates to:
  /// **'+ {mark}'**
  String celebrateMarkGained(String mark);

  /// Level-up sheet headline when Pip, the pixel companion, gains a spot mark. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} found a new spot'**
  String celebrateFoundSpot(String name);

  /// Level-up sheet headline when Pip gains its sash mark. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} found a sash'**
  String celebrateFoundSash(String name);

  /// Level-up sheet headline when Pip gains a spark (sparkle) mark. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} found a spark'**
  String celebrateFoundSpark(String name);

  /// Level-up sheet headline when Pip gains its arms. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} grew little arms'**
  String celebrateFoundArms(String name);

  /// Level-up sheet headline when Pip gains a tassel. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} found a tassel'**
  String celebrateFoundTassel(String name);

  /// Level-up sheet headline when Pip gains a shine in its eyes. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name}\'s eyes found a glint'**
  String celebrateFoundEyeGlint(String name);

  /// Level-up sheet headline when Pip gains rosy cheeks. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} found a soft blush'**
  String celebrateFoundBlush(String name);

  /// Level-up sheet headline when Pip gains a rank pin. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} earned a rank pin'**
  String celebrateFoundRankPin(String name);

  /// Level-up sheet headline when Pip gains a soft glow around it. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} found a gentle aura'**
  String celebrateFoundAura(String name);

  /// Level-up sheet headline when Pip gains a golden outline. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} earned a gold rim'**
  String celebrateFoundGoldRim(String name);

  /// Level-up sheet headline when several levels were gained at once and Pip gained several growth marks. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} found a new mark} other{{name} found {count} new marks}}'**
  String celebrateFoundMarks(String name, int count);

  /// Level-up sheet headline once Pip has every growth mark (no new mark to show). {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} is fully grown and proud of you'**
  String celebrateFullyGrown(String name);

  /// Level-up sheet: explains that Pip gains one small detail (growth mark) per level. Followed by how far the next form is.
  ///
  /// In en, this message translates to:
  /// **'One new growth mark per level.'**
  String get celebrateMarkPerLevel;

  /// Level-up sheet: levels left until Pip evolves into its next form (two leaves) at the next rank. letter is the rank letter (E, D, C, B, A, S) and stays as is. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more level until {name} grows two leaves at {letter}-rank.} other{{count} more levels until {name} grows two leaves at {letter}-rank.}}'**
  String celebrateUntilTwoLeaves(String name, int count, String letter);

  /// Level-up sheet: levels left until Pip evolves into its next form (a flower bud) at the next rank. letter is the rank letter and stays as is. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more level until {name} grows a bud at {letter}-rank.} other{{count} more levels until {name} grows a bud at {letter}-rank.}}'**
  String celebrateUntilBud(String name, int count, String letter);

  /// Level-up sheet: levels left until Pip evolves into its next form (a bloom) at the next rank. letter is the rank letter and stays as is. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more level until {name} blooms at {letter}-rank.} other{{count} more levels until {name} blooms at {letter}-rank.}}'**
  String celebrateUntilBloom(String name, int count, String letter);

  /// Level-up sheet: levels left until Pip evolves into its next form (a crown of leaves) at the next rank. letter is the rank letter and stays as is. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more level until {name} grows a leaf crown at {letter}-rank.} other{{count} more levels until {name} grows a leaf crown at {letter}-rank.}}'**
  String celebrateUntilLeafCrown(String name, int count, String letter);

  /// Level-up sheet: levels left until Pip evolves into its final form (a crown) at the top rank. letter is the rank letter and stays as is. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} more level until {name} earns its crown at {letter}-rank.} other{{count} more levels until {name} earns its crown at {letter}-rank.}}'**
  String celebrateUntilCrown(String name, int count, String letter);

  /// Level-up sheet: Pip has reached its last form (top rank) but still gains growth marks. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} is in its final form. Every level still adds a mark.'**
  String celebrateFinalForm(String name);

  /// XP earned toward the next level out of the XP needed, e.g. '0 / 1,300 XP'.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total} XP'**
  String celebrateXpProgress(int current, int total);

  /// Next to the XP bar on the level-up sheet: the level the bar leads to, e.g. 'to level 14'.
  ///
  /// In en, this message translates to:
  /// **'to level {level}'**
  String celebrateToLevel(int level);

  /// Button that closes the level-up sheet. Short and warm.
  ///
  /// In en, this message translates to:
  /// **'Nice'**
  String get celebrateNice;

  /// Small game-style HUD label at the top of the rank-up card (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'System notice'**
  String get celebrateSystemNotice;

  /// HUD label on the rank-up card announcing a new player rank (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Rank up'**
  String get celebrateRankUp;

  /// Rank-up card: congratulates the player on the level that earned the new rank.
  ///
  /// In en, this message translates to:
  /// **'You reached level {level}. Every habit, meal, expense and milestone you logged got you here.'**
  String celebrateRankReached(int level);

  /// Rank-up card: Pip, the pixel companion, evolved into its two-leaves form. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} grew two leaves'**
  String celebrateGrewTwoLeaves(String name);

  /// Rank-up card: Pip evolved into its bud form. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} grew a bud'**
  String celebrateGrewBud(String name);

  /// Rank-up card: Pip evolved into its bloom form. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} grew a bloom'**
  String celebrateGrewBloom(String name);

  /// Rank-up card: Pip evolved into its leaf-crown form. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} grew a leaf crown'**
  String celebrateGrewLeafCrown(String name);

  /// Rank-up card: Pip evolved into its final crown form. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'{name} grew a crown'**
  String celebrateGrewCrown(String name);

  /// Rank-up card: how Pip grows (a new body form at each rank, a small new detail at each level).
  ///
  /// In en, this message translates to:
  /// **'A new form every rank, a new mark every level.'**
  String get celebrateGrowthRule;

  /// Rank-up card: label of the player's total XP.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get celebrateTotalXp;

  /// Rank-up card: label of the level needed for the next rank.
  ///
  /// In en, this message translates to:
  /// **'Next rank'**
  String get celebrateNextRank;

  /// Rank-up card: shown instead of the next rank once the player is at the highest rank (S).
  ///
  /// In en, this message translates to:
  /// **'Top rank reached'**
  String get celebrateTopRank;

  /// Button that closes the rank-up card.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get celebrateContinue;

  /// Button that skips the short rank-up animation and shows the rank card.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get celebrateSkip;

  /// Screen reader announcement when the player's level rises.
  ///
  /// In en, this message translates to:
  /// **'Level up! You reached level {level}.'**
  String celebrateLevelUpAnnouncement(int level);

  /// Screen reader announcement when the player reaches a new rank. rank is the rank badge text, e.g. 'B-rank · Veteran'.
  ///
  /// In en, this message translates to:
  /// **'Rank up! You are now {rank}.'**
  String celebrateRankUpAnnouncement(String rank);

  /// Line under the 'Log a meal' daily quest on Today once the day's calories are used up (the area icon already shows it is Health). Short.
  ///
  /// In en, this message translates to:
  /// **'Any meal or snack'**
  String get todayQuestMealHint;

  /// Line under the 'Move for N minutes' daily quest on Today: any walk qualifies (the area icon already shows it is Health). Short.
  ///
  /// In en, this message translates to:
  /// **'A walk counts'**
  String get todayQuestMoveHint;

  /// Line under the 'Log today's spending' daily quest on Today (the area icon already shows it is Money). Short.
  ///
  /// In en, this message translates to:
  /// **'Anything you spent or earned'**
  String get todayQuestSpendHint;

  /// Value of the Money attribute on the Today character card before money tracking is set up; tapping it starts the setup. Very short (fits beside the MONEY label in half a small phone card).
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get todayAttrSetUp;

  /// Value of the Habits or Quests attribute on the Today character card when the user has none yet; tapping it creates the first one. Very short (fits beside the label in half a small phone card).
  ///
  /// In en, this message translates to:
  /// **'Start one'**
  String get todayAttrStartOne;

  /// Name of the mini game where Pip catches fireflies in a glass jar; hotspot button on the grove's meadow.
  ///
  /// In en, this message translates to:
  /// **'Firefly Catch'**
  String get fireflyTitle;

  /// Screen reader hint of the Firefly Catch hotspot in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Catch fireflies in a jar in the meadow'**
  String get fireflyHotspotHint;

  /// Screen reader label of the Firefly Catch play area.
  ///
  /// In en, this message translates to:
  /// **'Firefly Catch. Drag to move Pip and catch the fireflies in the jar.'**
  String get fireflyGameLabel;

  /// How to play Firefly Catch, shown at the bottom of the game until the first catch.
  ///
  /// In en, this message translates to:
  /// **'Drag to move Pip · catch the fireflies'**
  String get fireflyHint;

  /// Screen reader text of the jar counter in the Firefly Catch HUD (the run's points so far).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} firefly in the jar} other{{count} fireflies in the jar}}'**
  String fireflyJarLabel(int count);

  /// Small HUD label (shown in capitals) of the streak meter: catching several fireflies in a row makes the jar glow.
  ///
  /// In en, this message translates to:
  /// **'Glow'**
  String get fireflyGlow;

  /// Next to the glow meter: catches count double once it is full after this many catches in a row.
  ///
  /// In en, this message translates to:
  /// **'×2 at {count}'**
  String fireflyGlowAt(int count);

  /// Next to the glow meter while the jar glows: catches count double.
  ///
  /// In en, this message translates to:
  /// **'×2'**
  String get fireflyDouble;

  /// Screen reader text of the glow meter while it fills (catches in a row).
  ///
  /// In en, this message translates to:
  /// **'Glow streak: {count} of {total}'**
  String fireflyGlowStreak(int count, int total);

  /// Screen reader text of the glow meter while the jar glows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Glowing jar: the next catch counts double} other{Glowing jar: the next {count} catches count double}}'**
  String fireflyGlowActive(int count);

  /// Points a catch scored, floating up from the jar (e.g. '+1', '+3').
  ///
  /// In en, this message translates to:
  /// **'+{points}'**
  String fireflyPoints(int points);

  /// Label on the Firefly Catch results: fireflies caught in the run.
  ///
  /// In en, this message translates to:
  /// **'Fireflies'**
  String get fireflyFireflies;

  /// Label on the Firefly Catch results: golden motes caught in the run (short).
  ///
  /// In en, this message translates to:
  /// **'Golden'**
  String get fireflyGolden;

  /// Screen reader announcement when a Firefly Catch run ends.
  ///
  /// In en, this message translates to:
  /// **'{score, plural, =1{Time’s up! You scored {score} point.} other{Time’s up! You scored {score} points.}}'**
  String fireflyResultAnnounce(int score);

  /// Name of the mini game where Pip rides a falling leaf through gaps between branches; hotspot button in the sky by the grove's tree.
  ///
  /// In en, this message translates to:
  /// **'Leaf Glide'**
  String get glideTitle;

  /// Screen reader hint of the Leaf Glide hotspot in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Ride a falling leaf through the branches'**
  String get glideHotspotHint;

  /// Screen reader label of the Leaf Glide play area.
  ///
  /// In en, this message translates to:
  /// **'Leaf Glide. Tap to float and glide through the gaps between the branches.'**
  String get glideGameLabel;

  /// How to play Leaf Glide, shown at the bottom of the game until the first gap is passed. Each tap is a soft gust that lifts Pip's leaf.
  ///
  /// In en, this message translates to:
  /// **'Tap to float · glide through the gaps'**
  String get glideHint;

  /// Screen reader text of the score counter in the Leaf Glide HUD (gaps passed plus dew drops so far).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Score: {count} point} other{Score: {count} points}}'**
  String glideScoreLabel(int count);

  /// Label on the Leaf Glide results: gaps between branches the leaf floated through (short).
  ///
  /// In en, this message translates to:
  /// **'Gaps'**
  String get glideGaps;

  /// Label on the Leaf Glide results: dew drops collected in the gaps (short).
  ///
  /// In en, this message translates to:
  /// **'Dew'**
  String get glideDew;

  /// Screen reader announcement when a Leaf Glide run ends because all hearts are lost.
  ///
  /// In en, this message translates to:
  /// **'{score, plural, =1{Out of hearts. You scored {score} point.} other{Out of hearts. You scored {score} points.}}'**
  String glideOutOfHeartsAnnounce(int score);

  /// Name of the calm memory mini game: four lanterns light up in a sequence and the player taps them back in the same order; hotspot button in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Lantern Echo'**
  String get lanternTitle;

  /// Screen reader hint of the Lantern Echo hotspot in Pip's grove.
  ///
  /// In en, this message translates to:
  /// **'Watch the lanterns light up, then echo them in order'**
  String get lanternHotspotHint;

  /// Screen reader label of the Lantern Echo play area.
  ///
  /// In en, this message translates to:
  /// **'Lantern Echo. Watch the lanterns light up, then tap them in the same order.'**
  String get lanternGameLabel;

  /// How to play Lantern Echo, shown at the bottom of the game until the first round is completed.
  ///
  /// In en, this message translates to:
  /// **'Watch the lanterns · then tap them in order'**
  String get lanternHint;

  /// Small HUD label (shown in capitals) next to the number of the round being played; each round adds one lantern to the sequence.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get lanternRound;

  /// Screen reader text of the round counter in the Lantern Echo HUD.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String lanternRoundLabel(int round);

  /// Status pill (shown in capitals) while the lanterns play the sequence and taps are ignored. Short.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get lanternWatch;

  /// Status pill (shown in capitals) when the player repeats the sequence; also announced to screen readers when the lanterns finish playing. Short.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get lanternYourTurn;

  /// Next to the status pill instead of dots when the sequence is long: steps shown or tapped so far out of the sequence's length (e.g. '7/15').
  ///
  /// In en, this message translates to:
  /// **'{step}/{total}'**
  String lanternProgress(int step, int total);

  /// Screen reader text of the status pill while the lanterns play.
  ///
  /// In en, this message translates to:
  /// **'Watch: step {step} of {total}'**
  String lanternWatchStatus(int step, int total);

  /// Screen reader text of the status pill while the player repeats the sequence (steps tapped so far).
  ///
  /// In en, this message translates to:
  /// **'Your turn: step {step} of {total}'**
  String lanternTurnStatus(int step, int total);

  /// Name of the green lantern with a leaf on it (used in 'Leaf lantern').
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get lanternLeaf;

  /// Name of the blue lantern with a crescent moon on it (used in 'Moon lantern').
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get lanternMoon;

  /// Name of the amber lantern with a star on it (used in 'Star lantern').
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get lanternStar;

  /// Name of the teal lantern with a water drop on it (used in 'Drop lantern').
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get lanternDrop;

  /// Screen reader label of a lantern button; {name} is one of the lantern names (Leaf, Moon, Star, Drop).
  ///
  /// In en, this message translates to:
  /// **'{name} lantern'**
  String lanternButton(String name);

  /// Screen reader label of a lantern button while that lantern is lit; {name} is one of the lantern names.
  ///
  /// In en, this message translates to:
  /// **'{name} lantern, lit'**
  String lanternButtonLit(String name);

  /// Screen reader announcement after tapping a wrong lantern: a heart is lost and the same sequence plays again.
  ///
  /// In en, this message translates to:
  /// **'Not that one. Watch again.'**
  String get lanternMistakeAnnounce;

  /// Label on the Lantern Echo results: lanterns tapped in the right order over the whole run (short).
  ///
  /// In en, this message translates to:
  /// **'Lanterns'**
  String get lanternLanterns;

  /// Title of the Lantern Echo results after echoing every round (the longest sequence) without running out of hearts.
  ///
  /// In en, this message translates to:
  /// **'Perfect echo!'**
  String get lanternPerfect;

  /// Screen reader announcement when a Lantern Echo run ends because all hearts are lost; the score is the number of rounds repeated.
  ///
  /// In en, this message translates to:
  /// **'{score, plural, =1{Out of hearts. You echoed {score} round.} other{Out of hearts. You echoed {score} rounds.}}'**
  String lanternOutOfHeartsAnnounce(int score);

  /// Screen reader announcement when a Lantern Echo run ends after the last round.
  ///
  /// In en, this message translates to:
  /// **'{score, plural, =1{Perfect echo! You echoed {score} round.} other{Perfect echo! You echoed all {score} rounds.}}'**
  String lanternPerfectAnnounce(int score);

  /// Pip (the pixel companion, speaking as itself) in a speech bubble when tapped in its grove, in the morning (5 am to noon). Calm and warm.
  ///
  /// In en, this message translates to:
  /// **'Good morning! The pond is still waking up.'**
  String get grovePipGreetMorning;

  /// Pip's speech bubble when tapped in its grove in the afternoon (noon to 6 pm). Calm and warm.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon. The grass is warm today.'**
  String get grovePipGreetAfternoon;

  /// Pip's speech bubble when tapped in its grove in the evening or at night (from 6 pm). Calm and warm.
  ///
  /// In en, this message translates to:
  /// **'Good evening. The grove is so quiet now.'**
  String get grovePipGreetEvening;

  /// Pip greets the user by the name they gave in onboarding, in a speech bubble when tapped in its grove.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}. I’m glad you came by.'**
  String grovePipGreetName(String name);

  /// Pip gently suggests a mini game in a speech bubble while rewarded plays (plays that earn motes) are left today. {game} is a game's name, e.g. 'Pip Hop', 'Breathe', 'Firefly Catch', 'Leaf Glide' or 'Lantern Echo'. Short, never pushy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} rewarded play left. {game}?} other{{count} rewarded plays left. {game}?}}'**
  String grovePipNudge(int count, String game);

  /// Pip comments on the user's motes balance (motes are the soft currency for the shop) in a speech bubble in its grove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} mote saved so far. They add up.} other{{count} motes saved so far. They add up.}}'**
  String grovePipMotes(int count);

  /// Pip's speech bubble in its grove when the user has no motes (the shop's soft currency) yet.
  ///
  /// In en, this message translates to:
  /// **'No motes yet. Rewarded plays bring a few.'**
  String get grovePipMotesNone;

  /// An idle thought from Pip in its grove, in the Night theme (the grove shows fireflies).
  ///
  /// In en, this message translates to:
  /// **'The fireflies are out tonight.'**
  String get grovePipIdleFireflies;

  /// An idle thought from Pip in its grove, in the Day theme (tiny pollen specks drift over the meadow).
  ///
  /// In en, this message translates to:
  /// **'Look, the pollen is dancing.'**
  String get grovePipIdlePollen;

  /// An idle thought from Pip in its grove.
  ///
  /// In en, this message translates to:
  /// **'I like it here.'**
  String get grovePipIdleHere;

  /// An idle thought from Pip about the pond in its grove.
  ///
  /// In en, this message translates to:
  /// **'The pond is so still. Nice, isn’t it?'**
  String get grovePipIdlePond;

  /// An idle thought from Pip about the glowing tree in its grove.
  ///
  /// In en, this message translates to:
  /// **'The old tree hums when the wind blows.'**
  String get grovePipIdleTree;

  /// Pip giggles in a speech bubble after being petted (stroked) three times in a row in its grove.
  ///
  /// In en, this message translates to:
  /// **'That tickles!'**
  String get grovePipTickles;

  /// Pip in a speech bubble when woken up from a doze in its grove. Playful.
  ///
  /// In en, this message translates to:
  /// **'Oh! Just resting my eyes.'**
  String get grovePipWake;

  /// Screen reader label of Pip, the pixel companion, standing in its grove. {name} is the name the user gave Pip (default 'Pip'). Pip's card shows its form, growth marks and what it wears.
  ///
  /// In en, this message translates to:
  /// **'{name}. Tap to talk, long-press for {name}’s card'**
  String grovePipLabel(String name);

  /// Screen reader action on Pip in its grove: pets (strokes) Pip, which makes it happy. {name} is the name the user gave Pip (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'Pet {name}'**
  String grovePipPetAction(String name);

  /// Pip's card: its current form (body shape, one per rank), e.g. 'Bud form'. {form} is a form name such as Sprout, Two leaves, Bud, Bloom, Leaf crown or Crown.
  ///
  /// In en, this message translates to:
  /// **'{form} form'**
  String grovePipCardForm(String form);

  /// Pip's card: growth marks (small details Pip gains one per level; they reset when Pip evolves) earned in its current form, e.g. '7 of 15 growth marks'.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} growth marks'**
  String grovePipCardMarks(int count, int total);

  /// Pip's card, under the 'Wearing' label, when Pip wears no shop accessory.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. The shop has a few treats.'**
  String get grovePipCardWearingNone;

  /// Title of the dialog that renames Pip, the pixel companion. {name} is its current name (default 'Pip').
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String grovePipRenameTitle(String name);

  /// Shelf of the food library and filter chip in Add food: breakfast dishes (poha, upma, paratha).
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get foodCategoryBreakfast;

  /// Shelf of the food library and filter chip: rotis, naans, rice dishes.
  ///
  /// In en, this message translates to:
  /// **'Rice & breads'**
  String get foodCategoryBreadsRice;

  /// Shelf of the food library and filter chip: lentil and bean dishes (dal, rajma, chole).
  ///
  /// In en, this message translates to:
  /// **'Dals'**
  String get foodCategoryDals;

  /// Shelf of the food library and filter chip: vegetable, paneer and meat curries.
  ///
  /// In en, this message translates to:
  /// **'Curries'**
  String get foodCategoryCurries;

  /// Shelf of the food library and filter chip: idli, dosa, sambar and similar.
  ///
  /// In en, this message translates to:
  /// **'South Indian'**
  String get foodCategorySouthIndian;

  /// Shelf of the food library and filter chip: samosa, pakora, chaat, namkeen.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get foodCategorySnacks;

  /// Shelf of the food library and filter chip: desserts and mithai.
  ///
  /// In en, this message translates to:
  /// **'Sweets'**
  String get foodCategorySweets;

  /// Shelf of the food library and filter chip: chai, lassi, juices, milk.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get foodCategoryDrinks;

  /// Shelf of the food library and filter chip: fruits, salads and plain vegetables.
  ///
  /// In en, this message translates to:
  /// **'Fruit & veg'**
  String get foodCategoryFruitsVeg;

  /// Shelf of the food library and filter chip: milk, curd, paneer, eggs, nuts, protein powder.
  ///
  /// In en, this message translates to:
  /// **'Dairy, eggs & nuts'**
  String get foodCategoryProtein;

  /// Shelf of the food library and filter chip: foods from outside India and everyday basics (bread, pasta, oats).
  ///
  /// In en, this message translates to:
  /// **'Everyday & global'**
  String get foodCategoryGlobal;

  /// Small label (shown in capitals) above the name of a food the user created, in the amount sheet.
  ///
  /// In en, this message translates to:
  /// **'My food'**
  String get foodCategoryMine;

  /// First filter chip in Add food: every food.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get foodFilterAll;

  /// Filter chip in Add food (and heading) listing only the foods the user created.
  ///
  /// In en, this message translates to:
  /// **'My foods'**
  String get foodFilterMine;

  /// Unit after an amount of grams, e.g. '100 g'.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get foodUnitGram;

  /// Unit after an amount of millilitres, e.g. '250 ml'.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get foodUnitMl;

  /// Size word after a number of whole foods, e.g. '1 small' (apple). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{small}}'**
  String foodUnitSmall(int count);

  /// Size word after a number of whole foods, e.g. '1½ medium' (parathas). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{medium}}'**
  String foodUnitMedium(int count);

  /// Size word after a number of whole foods, e.g. '2 large' (bananas). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{large}}'**
  String foodUnitLarge(int count);

  /// Unit after a number, e.g. '2 pieces' (idli, samosa). count is 1 for amounts up to 1 (½ piece, 1 piece), 2 for more (1½ pieces).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{piece} other{pieces}}'**
  String foodUnitPiece(int count);

  /// Indian household measure: a small steel bowl (about 150 g of dal). Keep the Indian word where natural. count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{katori} other{katoris}}'**
  String foodUnitKatori(int count);

  /// Household measure: a bowl, bigger than a katori. count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{bowl} other{bowls}}'**
  String foodUnitBowl(int count);

  /// Household measure: a plate of food (rice, poha). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{plate} other{plates}}'**
  String foodUnitPlate(int count);

  /// Household measure: a cup (chai, coffee). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{cup} other{cups}}'**
  String foodUnitCup(int count);

  /// Household measure: a glass (lassi, milk, juice). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{glass} other{glasses}}'**
  String foodUnitGlass(int count);

  /// Abbreviation of tablespoon after a number, e.g. '2 tbsp' (ghee, chutney). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{tbsp}}'**
  String foodUnitTbsp(int count);

  /// Abbreviation of teaspoon after a number, e.g. '1 tsp' (sugar). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{tsp}}'**
  String foodUnitTsp(int count);

  /// Unit after a number, e.g. '2 slices' (bread, pizza). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{slice} other{slices}}'**
  String foodUnitSlice(int count);

  /// Unit after a number, e.g. '1 scoop' (protein powder, ice cream). count is 1 for amounts up to 1, 2 for more.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{scoop} other{scoops}}'**
  String foodUnitScoop(int count);

  /// An amount of food: a number (may be '1½') and its unit word, e.g. '1½ katori', '100 g'.
  ///
  /// In en, this message translates to:
  /// **'{qty} {unit}'**
  String foodAmount(String qty, String unit);

  /// A counted amount followed by its weight, e.g. '1 medium (80 g)'.
  ///
  /// In en, this message translates to:
  /// **'{amount} ({weight})'**
  String foodAmountWithWeight(String amount, String weight);

  /// Grams of protein in a food row, e.g. '5 g protein'. value may have one decimal.
  ///
  /// In en, this message translates to:
  /// **'{value} g protein'**
  String foodProteinAmount(String value);

  /// Grams of dietary fibre in a food row, e.g. '2.5 g fibre'. value may have one decimal.
  ///
  /// In en, this message translates to:
  /// **'{value} g fibre'**
  String foodFibreAmount(String value);

  /// Totals of a plate or a logged meal, e.g. '612 kcal · 22 g protein · 14 g fibre'. Values are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal · {protein} g protein · {fibre} g fibre'**
  String foodTotalsSummary(String kcal, String protein, String fibre);

  /// Under a food's name in the amount sheet: its values for 100 grams, e.g. 'Per 100 g: 290 kcal · 6 g protein · 2.5 g fibre'.
  ///
  /// In en, this message translates to:
  /// **'Per 100 g: {values}'**
  String foodPer100g(String values);

  /// Under a drink's name in the amount sheet: its values for 100 millilitres.
  ///
  /// In en, this message translates to:
  /// **'Per 100 ml: {values}'**
  String foodPer100ml(String values);

  /// Dietary fibre, next to Protein, Carbs and Fat.
  ///
  /// In en, this message translates to:
  /// **'Fibre'**
  String get foodFibre;

  /// Unit next to a big calorie number (kilocalories).
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get foodKcalUnit;

  /// Small label (shown in capitals) above 'Add food': the meal being logged, today. Tapping it changes the meal.
  ///
  /// In en, this message translates to:
  /// **'{meal} · Today'**
  String foodMealToday(String meal);

  /// Tooltip of the meal label at the top of Add food; opens a menu of Breakfast, Lunch, Dinner, Snack.
  ///
  /// In en, this message translates to:
  /// **'Change meal'**
  String get foodChangeMeal;

  /// Button in Add food (and sheet title): type in calories and macros yourself instead of picking a food.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get foodQuickAdd;

  /// Hint in the food search field; the examples are Indian dishes (keep them, or use common local foods).
  ///
  /// In en, this message translates to:
  /// **'Search foods: poha, dal, chawal…'**
  String get foodSearchHint;

  /// Tooltip of the x button in the food search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get foodSearchClear;

  /// Small heading (shown in capitals) above the user's saved meals in Add food.
  ///
  /// In en, this message translates to:
  /// **'My meals'**
  String get foodMyMeals;

  /// Under a saved meal's name: how many foods it has and its calories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item · {kcal} kcal} other{{count} items · {kcal} kcal}}'**
  String foodSavedMealSummary(int count, String kcal);

  /// Button on a saved meal card: puts all its foods on the plate.
  ///
  /// In en, this message translates to:
  /// **'Add all'**
  String get foodAddAll;

  /// Screen reader label of the Add all button of a saved meal.
  ///
  /// In en, this message translates to:
  /// **'Add all of {name} to the plate'**
  String foodAddAllOf(String name);

  /// Tooltip of the ⋮ menu button of a saved meal or a logged meal.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String foodOptionsFor(String name);

  /// Menu item of a saved meal in Add food.
  ///
  /// In en, this message translates to:
  /// **'Delete saved meal'**
  String get foodDeleteSavedMeal;

  /// Snack bar after deleting a saved meal or a food the user created; it has an Undo action.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}'**
  String foodDeleted(String name);

  /// Title of the dashed card shown in My meals when there are no saved meals yet.
  ///
  /// In en, this message translates to:
  /// **'Save a plate'**
  String get foodSavePlateTitle;

  /// Text of the dashed 'Save a plate' card: saved meals can be logged again with one tap.
  ///
  /// In en, this message translates to:
  /// **'Log it again in one tap'**
  String get foodSavePlateBody;

  /// Small heading (shown in capitals) above the list of foods in Add food.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Library · 1 food} other{Library · {count} foods}}'**
  String foodLibraryCount(int count);

  /// Small heading (shown in capitals) above the search results in Add food.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String foodMatches(int count);

  /// Tooltip of the round + button of a food row: puts its usual amount on the plate.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String foodAddTooltip(String name);

  /// Tooltip of a food row's + button for a moment after it was pressed.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String foodAdded(String name);

  /// Tag in front of a food row's details when the user created that food.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get foodYours;

  /// Under the food list, before the 'Create a food' link.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it?'**
  String get foodCantFind;

  /// Link and editor title: add your own food with its values per 100 g.
  ///
  /// In en, this message translates to:
  /// **'Create a food'**
  String get foodCreateFood;

  /// Empty search result in Add food.
  ///
  /// In en, this message translates to:
  /// **'No matches for “{query}”'**
  String foodNoMatches(String query);

  /// Under 'No matches': the two ways forward, the Create a food and Quick add buttons below.
  ///
  /// In en, this message translates to:
  /// **'Create it once and it\'s here next time, or quick add the numbers.'**
  String get foodNoMatchesBody;

  /// Bar at the bottom of Add food while foods are on the plate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Plate · 1 item} other{Plate · {count} items}}'**
  String foodPlateItems(int count);

  /// Button on the plate bar: opens the plate to check it and log it.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get foodReview;

  /// Dialog when leaving Add food with foods on the plate.
  ///
  /// In en, this message translates to:
  /// **'Discard this plate?'**
  String get foodDiscardTitle;

  /// Body of the 'Discard this plate?' dialog.
  ///
  /// In en, this message translates to:
  /// **'The foods on it won\'t be logged.'**
  String get foodDiscardBody;

  /// Confirm button of the 'Discard this plate?' dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get foodDiscard;

  /// Screen reader label of the spinner while the food library loads.
  ///
  /// In en, this message translates to:
  /// **'Loading foods'**
  String get foodLoading;

  /// Label above the Small / Medium / Large chips in the amount sheet.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get foodSize;

  /// Label above household measure chips (katori, bowl, piece…) in the amount sheet.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get foodMeasure;

  /// Chip in the amount sheet: measure the food in grams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get foodGramsChip;

  /// Chip in the amount sheet for drinks: measure in millilitres.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get foodMlChip;

  /// Screen reader label of the editable grams field in the amount sheet; typing in it measures the food in grams.
  ///
  /// In en, this message translates to:
  /// **'Total weight'**
  String get foodTotalWeight;

  /// Main button of the amount and quick add sheets: puts the food on the plate being put together.
  ///
  /// In en, this message translates to:
  /// **'Add to plate'**
  String get foodAddToPlate;

  /// Second button of the amount and quick add sheets: logs this one food as a meal right away.
  ///
  /// In en, this message translates to:
  /// **'Log just this'**
  String get foodLogJustThis;

  /// Button of the amount sheet when changing a food already on the plate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get foodUpdate;

  /// Button of the amount sheet: takes the food off the plate.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get foodRemove;

  /// Tooltip of the edit button in the amount sheet of a food the user created; also the editor's title.
  ///
  /// In en, this message translates to:
  /// **'Edit food'**
  String get foodEditFood;

  /// Title of the plate review page.
  ///
  /// In en, this message translates to:
  /// **'Your plate'**
  String get foodYourPlate;

  /// Tooltip of the back button of the plate review page.
  ///
  /// In en, this message translates to:
  /// **'Back to search'**
  String get foodBackToSearch;

  /// Screen reader label of the amount button of a food on the plate.
  ///
  /// In en, this message translates to:
  /// **'Change amount of {name}'**
  String foodChangeAmountOf(String name);

  /// Tooltip of the x button of a food on the plate.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String foodRemoveItem(String name);

  /// Link on the plate review page back to the food search.
  ///
  /// In en, this message translates to:
  /// **'Add more food'**
  String get foodAddMore;

  /// Plate review page after removing every food.
  ///
  /// In en, this message translates to:
  /// **'Your plate is empty.'**
  String get foodPlateEmpty;

  /// After the big calorie number of the plate review, e.g. '514 kcal on this plate'.
  ///
  /// In en, this message translates to:
  /// **'kcal on this plate'**
  String get foodOnThisPlate;

  /// Label of the bar showing today's calories including this plate, against the daily target.
  ///
  /// In en, this message translates to:
  /// **'After this meal'**
  String get foodAfterThisMeal;

  /// Small note on the plate review: calories and nutrients are approximate.
  ///
  /// In en, this message translates to:
  /// **'Values are estimates'**
  String get foodEstimates;

  /// Switch on the plate review (and menu item of a logged meal): keep this plate to log again later.
  ///
  /// In en, this message translates to:
  /// **'Save as my meal'**
  String get foodSaveAsMeal;

  /// Under the 'Save as my meal' switch.
  ///
  /// In en, this message translates to:
  /// **'Log this plate again in one tap'**
  String get foodSaveAsMealBody;

  /// Label of the name field of a meal being saved.
  ///
  /// In en, this message translates to:
  /// **'Meal name'**
  String get foodMealName;

  /// Suggested name of a saved meal, from the meal it was logged as.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{My breakfast} lunch{My lunch} dinner{My dinner} other{My snack}}'**
  String foodDefaultMealName(String meal);

  /// Main button of the plate review page.
  ///
  /// In en, this message translates to:
  /// **'Log meal · {kcal} kcal'**
  String foodLogMeal(String kcal);

  /// Snack bar after logging a meal; it has an Undo action.
  ///
  /// In en, this message translates to:
  /// **'{meal} logged · {kcal} kcal'**
  String foodMealLogged(String meal, String kcal);

  /// Snack bar after saving a logged meal to My meals.
  ///
  /// In en, this message translates to:
  /// **'Saved as {name}'**
  String foodMealSaved(String name);

  /// Under the Quick add sheet title.
  ///
  /// In en, this message translates to:
  /// **'Type in the values from a label or a menu.'**
  String get foodQuickAddBody;

  /// Label of the calories field in Quick add and in the food editor.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get foodKcalLabel;

  /// Error under an empty calories field.
  ///
  /// In en, this message translates to:
  /// **'Enter the calories'**
  String get foodKcalRequired;

  /// Label of the fibre field in grams.
  ///
  /// In en, this message translates to:
  /// **'Fibre (g)'**
  String get foodFibreGrams;

  /// Error under a number field whose value is too high.
  ///
  /// In en, this message translates to:
  /// **'At most {max}'**
  String foodValueTooHigh(String max);

  /// Heading in the food editor above the calorie and macro fields.
  ///
  /// In en, this message translates to:
  /// **'Values per 100 g'**
  String get foodEditorPer100;

  /// Under 'Values per 100 g' in the food editor.
  ///
  /// In en, this message translates to:
  /// **'Copy them from the pack or a recipe. You can change them later.'**
  String get foodEditorPer100Hint;

  /// Label of an optional field in the food editor: the weight of one piece in grams.
  ///
  /// In en, this message translates to:
  /// **'One piece weighs (optional)'**
  String get foodPieceWeight;

  /// Helper under the piece weight field.
  ///
  /// In en, this message translates to:
  /// **'Lets you log it by the piece.'**
  String get foodPieceWeightHelp;

  /// Button of the food editor.
  ///
  /// In en, this message translates to:
  /// **'Save food'**
  String get foodSaveFood;

  /// Shown when opening a created food that was deleted.
  ///
  /// In en, this message translates to:
  /// **'This food no longer exists.'**
  String get foodNotFound;

  /// Screen reader hint of a logged food on the Health page: tapping changes its amount.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String foodEditItem(String name);

  /// Menu item of a logged meal: change its meal type.
  ///
  /// In en, this message translates to:
  /// **'Move to {meal}'**
  String foodMoveTo(String meal);

  /// Menu item of a logged meal on the Health page.
  ///
  /// In en, this message translates to:
  /// **'Delete meal'**
  String get foodDeleteMeal;

  /// Label of the daily fibre target in the Health targets settings.
  ///
  /// In en, this message translates to:
  /// **'Daily fibre'**
  String get healthDailyFibre;

  /// Error under a number field holding something that is not a number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get foodEnterNumber;

  /// Android notification channel name (system settings) for meal-plan reminders.
  ///
  /// In en, this message translates to:
  /// **'Meal reminders'**
  String get notifyChannelMealsName;

  /// Android notification channel description for meal-plan reminders.
  ///
  /// In en, this message translates to:
  /// **'A nudge at meal time when a planned meal is not logged yet'**
  String get notifyChannelMealsDescription;

  /// Title of the meal-plan reminder notification at breakfast time, when a planned breakfast is not logged yet.
  ///
  /// In en, this message translates to:
  /// **'Breakfast time'**
  String get mealReminderTitleBreakfast;

  /// Title of the meal-plan reminder notification at lunch time, when a planned lunch is not logged yet.
  ///
  /// In en, this message translates to:
  /// **'Lunch time'**
  String get mealReminderTitleLunch;

  /// Title of the meal-plan reminder notification at dinner time, when a planned dinner is not logged yet.
  ///
  /// In en, this message translates to:
  /// **'Dinner time'**
  String get mealReminderTitleDinner;

  /// Title of the meal-plan reminder notification at snack time, when a planned snack is not logged yet.
  ///
  /// In en, this message translates to:
  /// **'Snack time'**
  String get mealReminderTitleSnack;

  /// Body of a meal-plan reminder notification: the foods planned for that meal, as a comma-separated list of food names (never translated).
  ///
  /// In en, this message translates to:
  /// **'Planned: {foods}'**
  String mealReminderBody(String foods);

  /// Snack bar after ticking the 'Eat as planned' quest on Today, which logs the next planned meal as planned. {meal} is the meal name (Breakfast, Lunch, Dinner or Snack).
  ///
  /// In en, this message translates to:
  /// **'{meal} logged · {kcal} kcal'**
  String planQuestMealLogged(String meal, int kcal);

  /// Screen-reader label of the green veg mark (a square with a circle) shown before a library food's name.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get dietVeg;

  /// Screen-reader label of the yellow-brown egg mark (a square with an oval) shown before a library food's name.
  ///
  /// In en, this message translates to:
  /// **'Contains egg'**
  String get dietEgg;

  /// Screen-reader label of the red non-veg mark (a square with a triangle) shown before a library food's name.
  ///
  /// In en, this message translates to:
  /// **'Non-vegetarian'**
  String get dietNonVeg;

  /// Quiet row in the food search: how many library foods matching the search were hidden by the user's diet preference (veg / egg / non-veg). Followed by a 'Show all' button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hidden by your diet} other{{count} hidden by your diet}}'**
  String dietHidden(int count);

  /// Button: show the foods hidden by the diet preference on this screen (not saved).
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get dietShowAll;

  /// Quiet row in the food search after 'Show all': foods outside the user's diet are shown too. Followed by a 'Hide again' button.
  ///
  /// In en, this message translates to:
  /// **'Showing all foods'**
  String get dietShowingAll;

  /// Button: hide the foods outside the user's diet again.
  ///
  /// In en, this message translates to:
  /// **'Hide again'**
  String get dietHideAgain;

  /// Title of the food search empty state when every match was hidden by the diet preference.
  ///
  /// In en, this message translates to:
  /// **'Nothing here fits your diet'**
  String get dietNoMatchesTitle;

  /// Body of the food search empty state when every match was hidden by the diet preference. query is what the user typed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 food matches “{query}” but not your diet.} other{{count} foods match “{query}” but not your diet.}}'**
  String dietNoMatchesBody(int count, String query);

  /// Title of the add-food screen and the plate review when planning a meal for the weekly meal plan (nothing is logged).
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{Plan breakfast} lunch{Plan lunch} dinner{Plan dinner} other{Plan a snack}}'**
  String foodPlanTitle(String meal);

  /// Small uppercase line above the title when planning a meal, e.g. 'LUNCH · MON, 28 SEP'. meal is the meal name, date a short date with the weekday.
  ///
  /// In en, this message translates to:
  /// **'{meal} · {date}'**
  String foodPlanHud(String meal, String date);

  /// Label of the progress bar on the plan review: calories of everything planned that day (with this plate) against the daily target.
  ///
  /// In en, this message translates to:
  /// **'Planned for the day'**
  String get foodPlanForDay;

  /// Label above the choice between the weekly plan ('Every Monday') and one date only ('Only Mon, 28 Sep').
  ///
  /// In en, this message translates to:
  /// **'Plan it for'**
  String get foodPlanRepeat;

  /// Choice: save the planned meal in the repeating weekly plan, on this weekday of every week.
  ///
  /// In en, this message translates to:
  /// **'Every {weekday}'**
  String foodPlanEveryWeekday(String weekday);

  /// Choice: save the planned meal for this one date only (a one-day change to the weekly plan).
  ///
  /// In en, this message translates to:
  /// **'Only {date}'**
  String foodPlanOnlyDate(String date);

  /// Main button of the plan review: saves the plate to the meal plan (does not log it).
  ///
  /// In en, this message translates to:
  /// **'Save to plan · {kcal} kcal'**
  String foodPlanSave(String kcal);

  /// Snack bar when a planned meal has too many foods to store.
  ///
  /// In en, this message translates to:
  /// **'This plate is too big to plan. Take a few foods off.'**
  String get foodPlanTooBig;

  /// Snack bar when trying to save a plan for a date that has passed.
  ///
  /// In en, this message translates to:
  /// **'Past days can\'t be changed.'**
  String get foodPlanPastDay;

  /// Dialog title when leaving the plan editor with unsaved changes to a planned meal.
  ///
  /// In en, this message translates to:
  /// **'Discard these changes?'**
  String get foodPlanDiscardTitle;

  /// Dialog body when leaving the plan editor with unsaved changes; the meal plan is not changed.
  ///
  /// In en, this message translates to:
  /// **'The plan stays as it was.'**
  String get foodPlanDiscardBody;

  /// Title of the weekly meal plan screen; also the tooltip of the calendar button on Health and the 'Meal plan' link above today's meals.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get planTitle;

  /// Small uppercase line on the meal plan: the ISO week number and its dates, e.g. 'WEEK 40 · 28 SEP – 4 OCT'.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · {range}'**
  String planWeekLabel(int week, String range);

  /// A range of two already formatted dates, e.g. '28 Sep – 4 Oct'.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String planDateRange(String from, String to);

  /// Tooltip of the button that shows the week before on the meal plan.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get planPreviousWeek;

  /// Tooltip of the button that shows the week after on the meal plan.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get planNextWeek;

  /// Tooltip of the meal plan's overflow menu (copy day, templates, clear day).
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get planMoreOptions;

  /// Button and menu item: copy the selected day's planned meals to other days.
  ///
  /// In en, this message translates to:
  /// **'Copy day'**
  String get planCopyDay;

  /// Button and menu item, and title of the sheet: saved week templates of the meal plan.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get planTemplates;

  /// Menu item: remove every planned meal of the selected day (asks this day only or every week).
  ///
  /// In en, this message translates to:
  /// **'Clear day'**
  String get planClearDay;

  /// Menu item: drop the one-day changes of a day (or a meal) so it follows the repeating weekly plan again.
  ///
  /// In en, this message translates to:
  /// **'Use weekly plan'**
  String get planUseWeekly;

  /// Everything planned on a day against the daily targets, e.g. '1,484 / 2,000 kcal · 24 / 30 g fibre'. Numbers are already formatted.
  ///
  /// In en, this message translates to:
  /// **'{kcal} / {kcalTarget} kcal · {fibre} / {fibreTarget} g fibre'**
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  );

  /// Small tag on a planned meal of today that differs from the weekly plan (a one-day change).
  ///
  /// In en, this message translates to:
  /// **'Changed for today'**
  String get planChangedToday;

  /// Small tag on a planned meal of another date that differs from the weekly plan (a one-day change).
  ///
  /// In en, this message translates to:
  /// **'Changed for this day'**
  String get planChangedThisDay;

  /// Dashed tile on the meal plan for a meal with nothing planned; tapping it opens the food search to plan that meal.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{Plan breakfast} lunch{Plan lunch} dinner{Plan dinner} other{Plan a snack}}'**
  String planAddMeal(String meal);

  /// Quiet line on a past day's meal that had nothing planned (past days can't be changed).
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get planNothingPlanned;

  /// Menu item of a planned meal: copy this one meal to other days of the week.
  ///
  /// In en, this message translates to:
  /// **'Copy to other days'**
  String get planCopyToDays;

  /// Menu item of a planned meal: remove it for this date only; the weekly plan stays.
  ///
  /// In en, this message translates to:
  /// **'Clear for this day'**
  String get planClearThisDay;

  /// Menu item of a planned meal: remove it from the weekly plan, so it is gone on this weekday of every week.
  ///
  /// In en, this message translates to:
  /// **'Clear every {weekday}'**
  String planClearEveryWeek(String weekday);

  /// Snack bar (with Undo) after clearing a planned meal. meal is the meal name (Breakfast, Lunch, Dinner or Snack).
  ///
  /// In en, this message translates to:
  /// **'{meal} cleared'**
  String planMealCleared(String meal);

  /// Snack bar (with Undo) after clearing every planned meal of a day. day is a weekday name.
  ///
  /// In en, this message translates to:
  /// **'{day} cleared'**
  String planDayCleared(String day);

  /// Snack bar (with Undo) after 'Use weekly plan' dropped a day's one-day changes. day is a weekday name.
  ///
  /// In en, this message translates to:
  /// **'{day} follows your weekly plan again'**
  String planBackToWeekly(String day);

  /// Quiet note under the planned meals of a day.
  ///
  /// In en, this message translates to:
  /// **'Your plan repeats every week. Tap a meal to change it.'**
  String get planRepeatsNote;

  /// A planned food eaten in pieces, with how many, in a list of food names, e.g. '2 Roti'. food is a food name (never translated).
  ///
  /// In en, this message translates to:
  /// **'{qty} {food}'**
  String planItemCounted(String qty, String food);

  /// Title of the meal plan's empty state (nothing planned at all yet).
  ///
  /// In en, this message translates to:
  /// **'Plan your meals once'**
  String get planEmptyTitle;

  /// One line under the meal plan's empty-state title, explaining how the weekly plan works.
  ///
  /// In en, this message translates to:
  /// **'The plan repeats every week, and any day can be changed on its own.'**
  String get planEmptyBody;

  /// Main button of the meal plan's empty state: plan the next meal of today.
  ///
  /// In en, this message translates to:
  /// **'Plan today\'s meals'**
  String get planEmptyStart;

  /// Button of the meal plan's empty state when saved week templates exist: opens them.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get planEmptyTemplate;

  /// Hint in the meal plan's empty state: meals saved earlier can be added when planning.
  ///
  /// In en, this message translates to:
  /// **'Your saved meals (My meals) are there to pick from.'**
  String get planEmptyMyMeals;

  /// Title of the dialog that clears every planned meal of a day. day is a weekday name.
  ///
  /// In en, this message translates to:
  /// **'Clear {day}?'**
  String planClearDayTitle(String day);

  /// Body of the dialog that clears a day's planned meals.
  ///
  /// In en, this message translates to:
  /// **'Clear this date only, or every {weekday} in your weekly plan?'**
  String planClearDayBody(String weekday);

  /// Dialog button: clear the day's planned meals for this date only.
  ///
  /// In en, this message translates to:
  /// **'This date only'**
  String get planClearOnlyThisDate;

  /// Title of the sheet that copies a day's planned meals to other days. day is a weekday name.
  ///
  /// In en, this message translates to:
  /// **'Copy {day}'**
  String planCopyDayTitle(String day);

  /// Title of the sheet that copies one planned meal to other days. day is a weekday name.
  ///
  /// In en, this message translates to:
  /// **'{meal, select, breakfast{Copy breakfast from {day}} lunch{Copy lunch from {day}} dinner{Copy dinner from {day}} other{Copy the snack from {day}}}'**
  String planCopyMealTitle(String meal, String day);

  /// Label above the weekday chips of the copy sheet.
  ///
  /// In en, this message translates to:
  /// **'Copy to'**
  String get planCopyTo;

  /// Label above the choice between copying into the weekly plan or only onto these dates.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get planCopyRepeat;

  /// Choice in the copy sheet: copy into the repeating weekly plan.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get planCopyEveryWeek;

  /// Choice in the copy sheet: copy onto the chosen dates only (one-day changes).
  ///
  /// In en, this message translates to:
  /// **'Only these dates'**
  String get planCopyOnlyDates;

  /// Note in the copy sheet: copying overwrites the chosen days' plans.
  ///
  /// In en, this message translates to:
  /// **'This replaces what\'s planned on those days.'**
  String get planCopyReplaces;

  /// Main button of the copy sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Copy} =1{Copy to 1 day} other{Copy to {count} days}}'**
  String planCopyConfirm(int count);

  /// Snack bar after copying a day or a meal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied to 1 day} other{Copied to {count} days}}'**
  String planCopied(int count);

  /// Snack bar when copying a day that has nothing planned.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned on this day yet.'**
  String get planCopyNothing;

  /// Screen-reader label of a weekday chip in the copy sheet that can't be chosen because the date has passed.
  ///
  /// In en, this message translates to:
  /// **'{day}, past'**
  String planDayPast(String day);

  /// Templates sheet with no saved templates.
  ///
  /// In en, this message translates to:
  /// **'Save a week you like, then apply it again any time.'**
  String get planTemplatesEmpty;

  /// How many planned meals a saved week template holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal} other{{count} meals}}'**
  String planTemplateMeals(int count);

  /// Button: apply a saved week template to the weekly plan (asks first).
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get planTemplateApply;

  /// Menu item: rename a saved week template.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get planTemplateRename;

  /// Button in the templates sheet: keep the viewed week's plan as a named template.
  ///
  /// In en, this message translates to:
  /// **'Save this week as a template'**
  String get planTemplateSaveWeek;

  /// Suggested name of a new week template; date is the week's Monday, e.g. 'Week of 28 Sep'.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String planTemplateDefaultName(String date);

  /// Label of the name field when saving or renaming a week template.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get planTemplateName;

  /// Error under the template name field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get planTemplateNameRequired;

  /// Calm note when the most templates are already saved.
  ///
  /// In en, this message translates to:
  /// **'You can keep up to {count} templates. Delete one to save another.'**
  String planTemplateLimit(int count);

  /// Note in the templates sheet when the viewed week has nothing planned (nothing to save).
  ///
  /// In en, this message translates to:
  /// **'Plan a few meals this week to save it.'**
  String get planTemplateEmptyWeek;

  /// Title of the dialog before applying a week template.
  ///
  /// In en, this message translates to:
  /// **'Apply “{name}”?'**
  String planTemplateApplyTitle(String name);

  /// Body of the dialog before applying a week template.
  ///
  /// In en, this message translates to:
  /// **'It replaces your weekly plan. Past days stay as they were.'**
  String get planTemplateApplyBody;

  /// Switch in the apply dialog: also drop one-day changes from today on, so every day follows the template.
  ///
  /// In en, this message translates to:
  /// **'Also reset days you changed'**
  String get planTemplateResetChanged;

  /// Snack bar after applying a week template.
  ///
  /// In en, this message translates to:
  /// **'Applied “{name}”'**
  String planTemplateApplied(String name);

  /// Quiet row in the templates sheet after deleting a template, followed by an Undo button.
  ///
  /// In en, this message translates to:
  /// **'Deleted “{name}”'**
  String planTemplateDeleted(String name);

  /// Small uppercase tag on Health's card for a meal that is planned today but not logged yet.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planPlannedTag;

  /// Button on a planned meal card: log the planned meal as planned, in one tap.
  ///
  /// In en, this message translates to:
  /// **'Ate this'**
  String get planAteThis;

  /// Button on a planned meal card: open Add food with the planned meal on the plate, to adjust it before logging.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get planChange;

  /// Screen-reader label of the 'Ate this' button. meal is the meal name.
  ///
  /// In en, this message translates to:
  /// **'Log {meal} as planned'**
  String planLogMeal(String meal);

  /// Subtle invitation under today's meals on Health when nothing is planned yet.
  ///
  /// In en, this message translates to:
  /// **'Plan meals once, they repeat every week'**
  String get planInvite;

  /// Action line of the meal plan invitation (and the grocery list's empty state).
  ///
  /// In en, this message translates to:
  /// **'Open meal plan'**
  String get planInviteAction;

  /// Title of Today's meal quest on a day with a meal plan: planned meals logged out of planned meals. The spaces from 'planned' on are non-breaking, so '· 1 of 3' never starts a line on its own.
  ///
  /// In en, this message translates to:
  /// **'Eat as planned · {done} of {total}'**
  String todayQuestPlanTitle(int done, int total);

  /// Line under Today's 'Eat as planned' quest: the next planned meal and its foods (names never translated), e.g. 'Lunch next: Rajma · Jeera rice'.
  ///
  /// In en, this message translates to:
  /// **'{meal} next: {foods}'**
  String todayQuestPlanNext(String meal, String foods);

  /// Line under Today's 'Eat as planned' quest once every planned meal is logged.
  ///
  /// In en, this message translates to:
  /// **'All planned meals logged'**
  String get todayQuestPlanDone;

  /// Screen-reader label and tooltip of the tick on Today's 'Eat as planned' quest: it logs the next planned meal as planned.
  ///
  /// In en, this message translates to:
  /// **'Log {meal} as planned'**
  String todayQuestPlanLog(String meal);

  /// Title of the grocery list screen and tooltip of its button on the meal plan.
  ///
  /// In en, this message translates to:
  /// **'Grocery list'**
  String get groceryTitle;

  /// Segment of the grocery list: the current week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get groceryThisWeek;

  /// Segment of the grocery list: the week after.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get groceryNextWeek;

  /// Section of the grocery list: foods bought as they are (fruit, milk, bread), with amounts.
  ///
  /// In en, this message translates to:
  /// **'To buy'**
  String get groceryToBuy;

  /// Section of the grocery list: dishes to cook, with how many planned meals include them.
  ///
  /// In en, this message translates to:
  /// **'To cook'**
  String get groceryToCook;

  /// Section of the grocery list: items the user added.
  ///
  /// In en, this message translates to:
  /// **'My items'**
  String get groceryMine;

  /// Count next to a grocery list section heading.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ticked'**
  String groceryTicked(int done, int total);

  /// How many planned meals include a dish on the 'To cook' list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal} other{{count} meals}}'**
  String groceryMeals(int count);

  /// How many pieces of a food to buy, e.g. '× 6' bananas.
  ///
  /// In en, this message translates to:
  /// **'× {count}'**
  String groceryTimes(String count);

  /// A weight in kilograms on the grocery list, e.g. '1.5 kg'.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String groceryKg(String value);

  /// A volume in litres on the grocery list, e.g. '1.5 L'.
  ///
  /// In en, this message translates to:
  /// **'{value} L'**
  String groceryLitres(String value);

  /// Hint of the field that adds the user's own item to the grocery list.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get groceryAddHint;

  /// Hint of the optional amount field next to a new grocery item (e.g. '5 kg').
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get groceryAmountHint;

  /// Tooltip of the button that adds the typed item to the grocery list.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get groceryAdd;

  /// Tooltip of the button that removes one of the user's own grocery items.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String groceryRemove(String name);

  /// Grocery list when the chosen week has no planned meals.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this week yet.'**
  String get groceryEmpty;

  /// Quiet note under the grocery list of the current week. sunday is the weekday name of the week's last day.
  ///
  /// In en, this message translates to:
  /// **'From your meal plan, today to {sunday}. Amounts are rounded up.'**
  String groceryNoteToday(String sunday);

  /// Quiet note under the grocery list of a later week. monday and sunday are weekday names.
  ///
  /// In en, this message translates to:
  /// **'From your meal plan, {monday} to {sunday}. Amounts are rounded up.'**
  String groceryNoteWeek(String monday, String sunday);

  /// Button: copy the grocery list as plain text.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get groceryCopy;

  /// Snack bar after copying the grocery list.
  ///
  /// In en, this message translates to:
  /// **'Grocery list copied'**
  String get groceryCopied;

  /// Screen-reader label of the spinner while the grocery list is built.
  ///
  /// In en, this message translates to:
  /// **'Getting your list ready'**
  String get groceryLoading;

  /// Section of the health settings: which library foods to show (everything, eggetarian or vegetarian).
  ///
  /// In en, this message translates to:
  /// **'Diet'**
  String get healthDietTitle;

  /// Diet choice: show every food (non-vegetarian included).
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get healthDietEverything;

  /// Diet choice: vegetarian foods plus eggs.
  ///
  /// In en, this message translates to:
  /// **'Eggetarian'**
  String get healthDietEgg;

  /// Diet choice: vegetarian foods only (no egg, meat or fish).
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get healthDietVeg;

  /// One line under the diet choice in the health settings.
  ///
  /// In en, this message translates to:
  /// **'Hides library foods that don\'t fit. You can still show all while searching.'**
  String get healthDietNote;

  /// Small note next to a health settings section that is saved as soon as it changes (unlike the daily targets, saved with the button).
  ///
  /// In en, this message translates to:
  /// **'Applies right away'**
  String get healthDietAppliesNow;

  /// Section of the health settings: reminders at meal times for planned meals.
  ///
  /// In en, this message translates to:
  /// **'Meal reminders'**
  String get healthReminderTitle;

  /// Switch that turns meal reminders on (asks for notification permission first).
  ///
  /// In en, this message translates to:
  /// **'Remind me at meal times'**
  String get healthReminderSwitch;

  /// Note under the meal reminder switch.
  ///
  /// In en, this message translates to:
  /// **'Only when that meal is planned and not logged yet.'**
  String get healthReminderNote;

  /// A meal's reminder is switched off (shown instead of its time).
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get healthReminderOff;

  /// Screen-reader label of the button that changes a meal's reminder time.
  ///
  /// In en, this message translates to:
  /// **'{meal} reminder time'**
  String healthReminderTimeFor(String meal);

  /// Screen-reader label of the switch that turns one meal's reminder on or off.
  ///
  /// In en, this message translates to:
  /// **'{meal} reminder'**
  String healthReminderFor(String meal);

  /// Title of the Health settings screen (daily targets, diet preference, meal reminders) and tooltip of the button that opens it.
  ///
  /// In en, this message translates to:
  /// **'Health settings'**
  String get healthSettingsTitle;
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
