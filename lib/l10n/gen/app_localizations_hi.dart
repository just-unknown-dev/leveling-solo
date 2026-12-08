// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonDelete => 'हटाएँ';

  @override
  String get commonSave => 'सेव करें';

  @override
  String get commonEdit => 'एडिट करें';

  @override
  String get commonAdd => 'जोड़ें';

  @override
  String get commonClose => 'बंद करें';

  @override
  String get commonNotNow => 'अभी नहीं';

  @override
  String get commonAllow => 'अनुमति दें';

  @override
  String get commonToday => 'आज';

  @override
  String get commonYesterday => 'कल';

  @override
  String commonLevel(int level) {
    return 'लेवल $level';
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
    return '$count मिनट';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते',
      one: '$count हफ़्ता',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong =>
      'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।';

  @override
  String get financeKindIncome => 'आय';

  @override
  String get financeKindExpense => 'खर्च';

  @override
  String get financeKindTransfer => 'बचत';

  @override
  String get financeCategorySalary => 'सैलरी';

  @override
  String get financeCategoryBusiness => 'बिज़नेस';

  @override
  String get financeCategoryInvestment => 'निवेश';

  @override
  String get financeCategoryGift => 'तोहफ़ा';

  @override
  String get financeCategoryFood => 'खाना';

  @override
  String get financeCategoryHousing => 'घर';

  @override
  String get financeCategoryTransport => 'ट्रांसपोर्ट';

  @override
  String get financeCategoryBills => 'बिल';

  @override
  String get financeCategoryShopping => 'शॉपिंग';

  @override
  String get financeCategoryHealth => 'सेहत';

  @override
  String get financeCategoryFun => 'मनोरंजन';

  @override
  String get financeCategoryEducation => 'शिक्षा';

  @override
  String get financeCategoryOther => 'अन्य';

  @override
  String get financeCategorySavings => 'बचत और निवेश';

  @override
  String get financeSettingsTitle => 'बजट और करेंसी';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category अपनी सीमा से ऊपर है ($spent / $cap)।';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category अपनी सीमा के करीब है ($spent / $cap)।';
  }

  @override
  String get financeAlertSpendingAboveIncome =>
      'इस महीने आपने कमाई से ज़्यादा खर्च किया है।';

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'महीने में $days+ दिन पैसों का हिसाब दर्ज करें',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return 'आय का $percent%+ हिस्सा बिना खर्च किए रखें';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return 'हर महीने कम से कम $amount बचाएँ';
  }

  @override
  String get financeCriteriaCaps => 'हर कैटेगरी की सीमा में रहें';

  @override
  String get financeCriteriaTransfer => 'पैसे बचत या निवेश में डालें';

  @override
  String get financeCriteriaPassiveIncome =>
      'निवेश की आय से एक महीने का ज़रूरी खर्च निकल जाए';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'लेवल $level पाने के लिए: लगातार $months महीने तक',
      one: 'लेवल $level पाने के लिए: लगातार $months महीने तक',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return 'आपका पहला पूरा महीना गिना जाएगा — $month शुरू होने पर इसकी जाँच होगी।';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'लगातार $count/$total योग्य महीने (पिछली जाँच: $date)।',
      one: 'लगातार $count/$total योग्य महीना (पिछली जाँच: $date)।',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'पैसों का लेवल अप! अब आप लेवल $level पर हैं।';
  }

  @override
  String financeClaimLevel(int level) {
    return 'लेवल $level पाएँ';
  }

  @override
  String get financeBreakdownTitle => 'पैसा कहाँ जाता है';

  @override
  String get financeAllTags => 'सभी टैग';

  @override
  String get financeNoSpendingThisMonth =>
      'इस महीने अभी तक कोई खर्च दर्ज नहीं।';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent%)';
  }

  @override
  String get financeTopSpendingTags => 'सबसे ज़्यादा खर्च वाले टैग';

  @override
  String get financeIncomeVsSpending => 'आय बनाम खर्च';

  @override
  String get financePreviousMonth => 'पिछला महीना';

  @override
  String get financeNextMonth => 'अगला महीना';

  @override
  String get financeStatIncome => 'आय';

  @override
  String get financeStatSpent => 'खर्च';

  @override
  String get financeStatSaved => 'बचत / निवेश';

  @override
  String get financeSpendingBudget => 'खर्च बजट';

  @override
  String get financeSavingsGoal => 'बचत लक्ष्य';

  @override
  String get financeBackToThisMonth => 'इस महीने पर लौटें';

  @override
  String get financeNoTransactions => 'अभी तक कोई लेन-देन दर्ज नहीं।';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'टैग \"$tag\" के लिए कोई लेन-देन नहीं मिला।';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'इस डिवाइस के क्षेत्र के लिए करेंसी का पता नहीं चल सका। नीचे से एक चुनें।';

  @override
  String financeCurrencySetFromRegion(String code) {
    return 'आपके डिवाइस के क्षेत्र के आधार पर करेंसी $code सेट की गई।';
  }

  @override
  String get financeMonthlySpendingBudget => 'मासिक खर्च बजट';

  @override
  String get financeMonthlySavingsGoal => 'मासिक बचत लक्ष्य';

  @override
  String get financeSavingsAboveBudgetWarning =>
      'आपका बचत लक्ष्य आपके खर्च बजट से ज़्यादा है — दोनों एक बार फिर जाँच लें।';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return 'करेंसी · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      'इसे बदलने से सिर्फ़ लक्ष्यों का लेबल बदलता है — पुराने लेन-देन उसी करेंसी में रहते हैं जिसमें वे दर्ज किए गए थे।';

  @override
  String get financeUseDeviceRegion => 'डिवाइस का क्षेत्र इस्तेमाल करें';

  @override
  String get financeAddTransactionTitle => 'लेन-देन जोड़ें';

  @override
  String get financeTransferExplainer =>
      'बचत, डिपॉज़िट या निवेश में डाला गया पैसा। यह खर्च नहीं है — यह आपकी बचत में गिना जाता है।';

  @override
  String get financeAmountLabel => 'राशि';

  @override
  String get financeAmountWholeError => 'बिना दशमलव के पूरी राशि डालें';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: 'दशमलव के बाद ज़्यादा से ज़्यादा $digits अंकों वाली राशि डालें',
      one: 'दशमलव के बाद ज़्यादा से ज़्यादा $digits अंक वाली राशि डालें',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => 'शून्य से ज़्यादा राशि डालें';

  @override
  String get financeCategoryLabel => 'कैटेगरी';

  @override
  String get financeSubcategoryLabel => 'सब-कैटेगरी';

  @override
  String get financePopularTags => 'लोकप्रिय टैग';

  @override
  String get financeCustomTagLabel => 'अपना टैग';

  @override
  String get financeCustomTagHint => 'जैसे टीम लंच';

  @override
  String get financeNoteLabel => 'नोट (वैकल्पिक)';

  @override
  String get financeNoteHint => 'जैसे टीम के साथ लंच';

  @override
  String get financeAddIncome => 'आय जोड़ें';

  @override
  String get financeAddExpense => 'खर्च जोड़ें';

  @override
  String get financeAddSavings => 'बचत जोड़ें';

  @override
  String get financeCapReachedTitle => 'मासिक सीमा पूरी';

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return 'लेवल $level पर $category की मासिक सीमा $cap है, और यह एंट्री उससे ऊपर जाती है। सीमाओं में रहना अगला लेवल पाने का हिस्सा है।';
  }

  @override
  String get financeCapReview => 'दोबारा देखें';

  @override
  String get financeCapLogAnyway => 'फिर भी दर्ज करें';

  @override
  String get financeEnterValidAmount => 'सही राशि डालें';

  @override
  String get financeOnboardingHeadline =>
      '60 सेकंड में अपनी शुरुआती स्थिति तय करें';

  @override
  String get financeOnboardingIntro =>
      'आपका शुरुआती लेवल आपकी मासिक आय (60%) और बैंक बैलेंस (40%) से तय होता है, और इसे आपके इलाके में पैसे की असली कीमत के हिसाब से एडजस्ट किया जाता है। यह सिर्फ़ आपकी शुरुआत तय करता है — उसके बाद हर लेवल आपके दर्ज किए महीनों से कमाया जाता है।';

  @override
  String get financeOnboardingCurrencyChanged =>
      'करेंसी बदल गई। सुझाया गया शुरुआती लेवल अपडेट करने के लिए आय और बैलेंस फिर से डालें।';

  @override
  String get financeChooseCurrency => 'अपनी करेंसी चुनें';

  @override
  String get financeMonthlyIncome => 'मासिक आय';

  @override
  String get financeMonthlyIncomeHint => 'जैसे 50,000';

  @override
  String get financeBankBalance => 'मौजूदा बैंक बैलेंस';

  @override
  String get financeBankBalanceHint => 'जैसे 1,20,000';

  @override
  String get financeOnboardingStart => 'मेरा फ़ाइनेंस सफ़र शुरू करें';

  @override
  String get financeOnboardingSkip => 'अभी छोड़ें (लेवल 1 से शुरू करें)';

  @override
  String get financeOnboardingNextLevelsNote =>
      'अगले लेवल आपके दर्ज किए महीनों से कमाए जाते हैं: हिसाब रखना, बचत दर और सीमाओं में रहना।';

  @override
  String get habitsScreenTitle => 'आदतें';

  @override
  String get habitsNewHabitButton => 'नई आदत';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'आज की $total में से $done आदतें पूरी',
      one: 'आज की $total में से $done आदत पूरी',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle =>
      'ऐसी आसान आदत से शुरू करें जिसमें चूकना मुश्किल हो';

  @override
  String get habitsEmptyBody =>
      'इसे 2 मिनट से कम का रखें। ज़ोर से ज़्यादा ज़रूरी है रोज़ करना।';

  @override
  String get habitsDetailTitle => 'आदत';

  @override
  String get habitsNotFound => 'आदत नहीं मिली';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'लेवल $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'मौजूदा स्ट्रीक (हफ़्ते)',
      'other': 'मौजूदा स्ट्रीक (दिन)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'सबसे लंबी स्ट्रीक (हफ़्ते)',
      'other': 'सबसे लंबी स्ट्रीक (दिन)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'लेवल प्रगति';

  @override
  String get habitsMaxLevelNote => 'सबसे ऊँचा लेवल — अपनी स्ट्रीक बचाए रखें।';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते',
      one: '$count हफ़्ता',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack => 'लेवल अप! नई चुनौती अनलॉक हुई।';

  @override
  String habitsLevelUpButton(int level) {
    return 'Lv$level पर लेवल अप करें';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return 'दो बार चूके — Lv$level पर लौटें';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Lv$level पर लौटें';
  }

  @override
  String get habitsIfThenTitle => 'अगर-तो बैकअप प्लान';

  @override
  String get habitsCompleteForToday => 'आज पूरा करें';

  @override
  String get habitsCompletedToday => 'आज पूरा हुआ';

  @override
  String get habitsArchiveHabit => 'आदत आर्काइव करें';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'लेवल $level पर लौटें?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      'जो छोटी आदत आप निभाते हैं, वह उस बड़ी आदत से बेहतर है जिसे आप छोड़ देते हैं। लेवल प्रगति फिर से शुरू होगी; कमाया हुआ XP बना रहेगा।';

  @override
  String get habitsDropLevelConfirm => 'एक लेवल नीचे जाएँ';

  @override
  String get habitsLevelPathTitle => 'लेवल का रास्ता';

  @override
  String get habitsEditorTitleNew => 'नई आदत';

  @override
  String get habitsEditorTitleEdit => 'आदत एडिट करें';

  @override
  String get habitsNameLabel => 'आदत का नाम';

  @override
  String get habitsNameHint => 'जैसे उठने के बाद 1 पुश-अप';

  @override
  String get habitsNameRequired => 'इसे एक नाम दें';

  @override
  String get habitsCategoryLabel => 'कैटेगरी';

  @override
  String get habitsScheduleLabel => 'शेड्यूल';

  @override
  String get habitsScheduleDaily => 'रोज़';

  @override
  String get habitsSchedulePerWeek => 'हर हफ़्ते';

  @override
  String get habitsScheduleWeekdays => 'चुने दिन';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'हफ़्ते में $times बार',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne =>
      'हर आदत लेवल 1 से शुरू होती है — इसे निभाते रहें और लेवल अप करें।';

  @override
  String get habitsTargetMinutesLabel => 'लक्ष्य मिनट';

  @override
  String get habitsAnchorLabel => 'एंकर (मौजूदा आदत से जोड़ें)';

  @override
  String get habitsAnchorHint => 'सुबह की चाय बनाने के बाद…';

  @override
  String get habitsIfThenLabel => 'अगर-तो बैकअप प्लान';

  @override
  String get habitsIfThenHint =>
      'अगर मैं सफ़र में हूँ, तो 10 स्क्वैट्स करने हैं।';

  @override
  String get habitsAddReminder => 'रिमाइंडर जोड़ें';

  @override
  String habitsReminderAt(String time) {
    return '$time पर रिमाइंडर';
  }

  @override
  String get habitsSaveChanges => 'बदलाव सेव करें';

  @override
  String get habitsCreateHabit => 'आदत बनाएँ';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'लेवल $level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन की स्ट्रीक',
      one: '$count दिन की स्ट्रीक',
      zero: 'अभी कोई स्ट्रीक नहीं',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते की स्ट्रीक',
      one: '$count हफ़्ते की स्ट्रीक',
      zero: 'अभी कोई स्ट्रीक नहीं',
    );
    return '$_temp0';
  }

  @override
  String get habitsReadyToLevelUp => 'लेवल अप के लिए तैयार';

  @override
  String get habitsNudgeMissedTwice =>
      'दो बार चूके — छोड़ने के बजाय एक लेवल नीचे जाएँ।';

  @override
  String get habitsNudgeMissedOnce => 'एक बार चूके — अब दोबारा नहीं।';

  @override
  String get habitsHistoryTitle => 'इतिहास';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: 'पिछले $weeks हफ़्तों में $done बार पूरी',
      one: 'पिछले $weeks हफ़्तों में $done बार पूरी',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => 'पूरा';

  @override
  String get habitsLegendNotDone => 'अधूरा';

  @override
  String get habitsLegendRestDay => 'आराम का दिन';

  @override
  String get habitsScheduleEveryDay => 'हर दिन';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'लगातार $periods हफ़्ते, हर हफ़्ते $times बार करें। एक चूक माफ़ है; लगातार दो चूक पर प्रगति रीसेट हो जाती है।',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'लगातार $periods तय दिनों पर पूरा करें। एक चूक माफ़ है; लगातार दो चूक पर प्रगति रीसेट हो जाती है।',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          'इसे लगातार $periods दिन पूरा करें। एक चूक माफ़ है; लगातार दो चूक पर प्रगति रीसेट हो जाती है।',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'फ़िटनेस';

  @override
  String get habitsCategoryLearning => 'फ़ोकस और सीखना';

  @override
  String get habitsCategoryMindfulness => 'माइंडफ़ुलनेस';

  @override
  String get habitsCategoryOrganization => 'व्यवस्था';

  @override
  String get habitsLevel1Title => 'माइक्रो-आदतें';

  @override
  String get habitsLevel1Goal =>
      'इच्छाशक्ति पर निर्भर हुए बिना अपनी पहचान बनाएँ। 2 मिनट से कम।';

  @override
  String get habitsLevel1Activity =>
      'आदत को सबसे छोटे रूप में करें — 1 पुश-अप, 1 पन्ना, 3 साँसें, 1 चीज़ समेटें।';

  @override
  String get habitsLevel2Title => 'एंकर और स्टैक';

  @override
  String get habitsLevel2Goal =>
      '5-10 मिनट की आदत को अपनी किसी रोज़ की पक्की दिनचर्या से जोड़ें।';

  @override
  String get habitsLevel2Activity =>
      'हैबिट स्टैकिंग अपनाएँ: \"[एंकर] के बाद, मैं [नई आदत] करूँगा/करूँगी।\" 5-10 मिनट।';

  @override
  String get habitsLevel3Title => 'डीप फ़ोकस ब्लॉक';

  @override
  String get habitsLevel3Goal =>
      'इसे 20-30 मिनट के सार्थक, बिना रुकावट वाले समय तक बढ़ाएँ।';

  @override
  String get habitsLevel3Activity =>
      'टाइमर शुरू करने से पहले नोटिफ़िकेशन बंद करें और 20-30 मिनट का समय पूरी तरह इसी के लिए रखें।';

  @override
  String get habitsLevel4Title => 'बॉस फ़ाइट';

  @override
  String get habitsLevel4Goal =>
      'ट्रैकिंग और अगर-तो बैकअप प्लान के साथ इसे पूरी क्षमता तक ले जाएँ।';

  @override
  String get habitsLevel4Activity =>
      'पूरा 45-60 मिनट का सेशन करें। \"अगर-तो\" प्लान जोड़ें ताकि आदत हर हाल में बनी रहे।';

  @override
  String get habitsReminderTitle => 'अपनी स्ट्रीक ज़िंदा रखें 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'रिमाइंडर हटाएँ';

  @override
  String get healthTitle => 'सेहत';

  @override
  String get healthTodaysNutrition => 'आज का पोषण';

  @override
  String get healthCalories => 'कैलोरी';

  @override
  String get healthProtein => 'प्रोटीन';

  @override
  String get healthCarbs => 'कार्ब्स';

  @override
  String get healthFat => 'फ़ैट';

  @override
  String get healthAddFood => 'खाना जोड़ें';

  @override
  String get healthNoFoodToday => 'आज अभी तक कोई खाना दर्ज नहीं किया।';

  @override
  String healthActivityCardTitle(int level) {
    return 'एक्टिविटी · लेवल $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस हफ़्ते $count',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target योग्य दिन · $rule',
      one: '$progress / $target योग्य दिन · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return 'एक्टिविटी लेवल अप! अब आप लेवल $level पर हैं।';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'लेवल $level पर लेवल अप करें';
  }

  @override
  String get healthLogActivity => 'एक्टिविटी दर्ज करें';

  @override
  String get healthNoActivity => 'अभी तक कोई एक्टिविटी सेशन दर्ज नहीं।';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes मिनट · $intensity · $dateString';
  }

  @override
  String get healthFoodName => 'खाने का नाम';

  @override
  String get healthFoodNameHint => 'जैसे राजमा-चावल';

  @override
  String get healthFoodNameRequired => 'इसे एक नाम दें';

  @override
  String get healthProteinGrams => 'प्रोटीन (g)';

  @override
  String get healthCarbsGrams => 'कार्ब्स (g)';

  @override
  String get healthFatGrams => 'फ़ैट (g)';

  @override
  String get healthActivity => 'एक्टिविटी';

  @override
  String get healthActivityLabelOptional => 'नाम (वैकल्पिक)';

  @override
  String get healthActivityLabelHint => 'जैसे सुबह पार्क का चक्कर';

  @override
  String get healthDuration => 'अवधि';

  @override
  String get healthSessionQualifies =>
      'यह आपकी एक्टिविटी लेवल प्रगति में गिना जाएगा।';

  @override
  String healthSessionTip(int minutes) {
    return 'टिप: $minutes+ मिनट लेवल प्रगति में गिने जाते हैं।';
  }

  @override
  String get healthIntensity => 'तीव्रता';

  @override
  String get healthNotesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get healthLogSession => 'सेशन दर्ज करें';

  @override
  String get healthDailyCalories => 'रोज़ की कैलोरी';

  @override
  String get healthDailyProtein => 'रोज़ का प्रोटीन';

  @override
  String get healthSaveTargets => 'लक्ष्य सेव करें';

  @override
  String get healthMealBreakfast => 'नाश्ता';

  @override
  String get healthMealLunch => 'दोपहर का खाना';

  @override
  String get healthMealDinner => 'रात का खाना';

  @override
  String get healthMealSnack => 'स्नैक';

  @override
  String get healthActivityTypeWalking => 'पैदल चलना';

  @override
  String get healthActivityTypeRunning => 'दौड़ना';

  @override
  String get healthActivityTypeCycling => 'साइकिलिंग';

  @override
  String get healthActivityTypeSwimming => 'तैराकी';

  @override
  String get healthActivityTypeStrength => 'स्ट्रेंथ';

  @override
  String get healthActivityTypeMobility => 'मोबिलिटी';

  @override
  String get healthActivityTypeSports => 'खेल';

  @override
  String get healthActivityTypeOther => 'अन्य';

  @override
  String get healthIntensityLight => 'हल्की';

  @override
  String get healthIntensityModerate => 'मध्यम';

  @override
  String get healthIntensityVigorous => 'तेज़';

  @override
  String get healthActivityLevel1Title => 'नींव और आदत बनाना';

  @override
  String get healthActivityLevel1Focus =>
      'लंबे समय तक बैठे रहने की आदत तोड़ें: रोज़ 10-15 मिनट की सैर, दिन भर छोटे-छोटे एक्टिविटी ब्रेक, और दिनचर्या में चलना-फिरना।';

  @override
  String get healthActivityLevel1Rule =>
      '7 योग्य दिनों तक एक्टिव रहें, फिर लेवल अप करें।';

  @override
  String get healthActivityLevel2Title => 'एरोबिक बेस बनाना';

  @override
  String get healthActivityLevel2Focus =>
      '20-30 मिनट तेज़ चाल से सैर, हफ़्ते में 4-5 दिन; साथ में हल्की तैराकी या साइकिलिंग जोड़ें।';

  @override
  String get healthActivityLevel2Rule =>
      '14 योग्य दिनों तक एरोबिक बेस बनाए रखें।';

  @override
  String get healthActivityLevel3Title => 'फ़ंक्शनल स्ट्रेंथ';

  @override
  String get healthActivityLevel3Focus =>
      'हफ़्ते में 2-3 दिन बॉडीवेट सर्किट: स्क्वैट्स, इनक्लाइन पुश-अप्स, ग्लूट ब्रिज, प्लैंक।';

  @override
  String get healthActivityLevel3Rule =>
      '20 योग्य दिनों तक कार्डियो + स्ट्रेंथ का मेल बनाए रखें।';

  @override
  String get healthActivityLevel4Title => 'हेल्थ ऑप्टिमाइज़ेशन ज़ोन';

  @override
  String get healthActivityLevel4Focus =>
      'हफ़्ते में 150 मिनट मध्यम कार्डियो + 2 फ़ुल-बॉडी स्ट्रेंथ सेशन।';

  @override
  String get healthActivityLevel4Rule =>
      'बेहतरी का सफ़र जारी रहता है — अपनी दिनचर्या बनाए रखें।';

  @override
  String get appDataResetNotice =>
      'इस डिवाइस का डेटा पढ़ा नहीं जा सका, इसलिए उसे रीसेट कर दिया गया। अगर आप अकाउंट इस्तेमाल करते हैं, तो आपकी प्रगति बैकअप से वापस लाई जा रही है।';

  @override
  String get appSaveFailedNotice =>
      'आपके हाल के बदलाव इस डिवाइस पर सेव नहीं हो सके। खाली स्टोरेज जाँचें।';

  @override
  String get appStartingUp => 'शुरू हो रहा है...';

  @override
  String get appStartupFailed => 'ऐप शुरू नहीं हो सका';

  @override
  String get appUnknownError => 'अज्ञात गड़बड़ी';

  @override
  String get appHabitNotFound => 'आदत नहीं मिली।';

  @override
  String get appQuestNotFound => 'क्वेस्ट नहीं मिली।';

  @override
  String get categoryFinances => 'पैसा';

  @override
  String get categoryHealth => 'सेहत';

  @override
  String get categoryHabits => 'आदतें';

  @override
  String get categoryCustom => 'क्वेस्ट';

  @override
  String get categoryFinancesTagline => 'स्थिरता से समृद्धि तक';

  @override
  String get categoryHealthTagline => 'खाना और शारीरिक एक्टिविटी';

  @override
  String get categoryHabitsTagline => 'पहचान बनाएँ, आलस को हराएँ';

  @override
  String get categoryCustomTagline => 'आपकी अपनी क्वेस्ट';

  @override
  String get rankAwakened => 'जागृत';

  @override
  String get rankSeeker => 'खोजी';

  @override
  String get rankAdept => 'माहिर';

  @override
  String get rankVeteran => 'अनुभवी';

  @override
  String get rankElite => 'एलीट';

  @override
  String get rankSovereign => 'सम्राट';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letter-रैंक · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return 'लेवल $level पर $letter-रैंक';
  }

  @override
  String get sharedNotFoundTitle => 'नहीं मिला';

  @override
  String get sharedPageNotFound => 'यह पेज मौजूद नहीं है।';

  @override
  String get sharedLevelRingLabel => 'लेवल';

  @override
  String sharedXpProgress(int current, int total) {
    return '$current/$total XP';
  }

  @override
  String sharedValueOfTarget(String value, String target) {
    return '$value / $target';
  }

  @override
  String get notifyAllowRemindersTitle => 'रिमाइंडर की अनुमति दें?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName सिर्फ़ वही रिमाइंडर भेजता है जो आप सेट करते हैं, आपके चुने हुए समय पर। और कुछ नहीं।';
  }

  @override
  String get notifyPermissionDenied =>
      'नोटिफ़िकेशन बंद हैं। आप इन्हें सिस्टम सेटिंग में चालू कर सकते हैं।';

  @override
  String get notifyChannelHabitsName => 'आदत रिमाइंडर';

  @override
  String get notifyChannelHabitsDescription =>
      'आपकी स्ट्रीक बनाए रखने के लिए छोटे रिमाइंडर';

  @override
  String get authNeedsConnection =>
      'अकाउंट के लिए इंटरनेट कनेक्शन चाहिए। बाद में फिर कोशिश करें।';

  @override
  String get authGoogleFailed =>
      'Google साइन-इन नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get authInvalidEmail => 'यह ईमेल पता सही नहीं लगता।';

  @override
  String get authWrongCredentials => 'ईमेल या पासवर्ड गलत है।';

  @override
  String get authEmailInUse => 'इस ईमेल से पहले से एक अकाउंट बना हुआ है।';

  @override
  String get authWeakPassword => 'कम से कम 6 अक्षरों वाला पासवर्ड रखें।';

  @override
  String get authRecentLogin => 'जारी रखने के लिए कृपया फिर से साइन इन करें।';

  @override
  String get authNetworkFailed =>
      'कनेक्शन नहीं है। ऑनलाइन होने पर फिर कोशिश करें।';

  @override
  String get authTooManyRequests =>
      'बहुत ज़्यादा कोशिशें हो गईं। थोड़ा रुककर फिर कोशिश करें।';

  @override
  String get authFailed => 'साइन इन नहीं हो सका।';

  @override
  String get authLocalHero => 'लोकल हीरो';

  @override
  String get authGuestHero => 'गेस्ट हीरो';

  @override
  String get authIntro =>
      'अपनी प्रगति का बैकअप लेने और उसे अपने सभी डिवाइस पर इस्तेमाल करने के लिए साइन इन करें। गेस्ट के तौर पर आपने जो कुछ दर्ज किया है, वह बना रहेगा।';

  @override
  String get authContinueWithGoogle => 'Google से जारी रखें';

  @override
  String get authEmailLabel => 'ईमेल';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authPleaseWait => 'कृपया इंतज़ार करें…';

  @override
  String get authCreateAccount => 'अकाउंट बनाएँ';

  @override
  String get authSignIn => 'साइन इन करें';

  @override
  String get authHaveAccount => 'मेरा पहले से अकाउंट है';

  @override
  String get authCreateNewAccount => 'नया अकाउंट बनाएँ';

  @override
  String get authAccountsUnavailable =>
      'अकाउंट अभी उपलब्ध नहीं हैं। आप ऐप इस्तेमाल करते रह सकते हैं — प्रगति इस डिवाइस पर सेव है।';

  @override
  String get authContinueAsGuest => 'गेस्ट के तौर पर जारी रखें';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get profileDefaultName => 'हीरो';

  @override
  String get profileAccountSubtitleSignedIn => 'बैकअप, साइन आउट, अकाउंट हटाएँ';

  @override
  String get profileAccountSubtitleGuest =>
      'अपनी प्रगति का बैकअप लेने के लिए साइन इन करें';

  @override
  String get accountTitle => 'अकाउंट और सिंक';

  @override
  String get accountDeleteTitle => 'अकाउंट हटाएँ';

  @override
  String get accountSignInOrCreate => 'साइन इन करें या अकाउंट बनाएँ';

  @override
  String get accountSignOut => 'साइन आउट करें';

  @override
  String get accountSignOutConfirmTitle => 'साइन आउट करें?';

  @override
  String get accountSignOutConfirmBody =>
      'आपकी प्रगति आपके अकाउंट में सुरक्षित रहेगी। यह डिवाइस साफ़ हो जाएगा और एक नया गेस्ट सेशन शुरू होगा।';

  @override
  String get accountSignedOut => 'साइन आउट हो गया।';

  @override
  String get accountSignedIn => 'साइन इन है';

  @override
  String get accountBackedUpToAccount =>
      'आपकी प्रगति का आपके अकाउंट में बैकअप है।';

  @override
  String get accountGuest => 'गेस्ट';

  @override
  String get accountGuestCloudBody =>
      'प्रगति का इस गेस्ट सेशन में बैकअप है। ऐप दोबारा इंस्टॉल करने या डिवाइस बदलने पर भी इसे बनाए रखने के लिए साइन इन करें।';

  @override
  String get accountGuestLocalTitle => 'गेस्ट (सिर्फ़ यह डिवाइस)';

  @override
  String get accountGuestLocalBody => 'प्रगति इस डिवाइस पर सेव है।';

  @override
  String get accountSyncOff => 'सिंक बंद है — प्रगति इस डिवाइस पर सेव है।';

  @override
  String get accountSyncOffline =>
      'ऑफ़लाइन — दोबारा कनेक्ट होने पर बदलाव अपलोड हो जाएँगे।';

  @override
  String get accountSyncing => 'सिंक हो रहा है…';

  @override
  String get accountUpToDate => 'सब अप-टू-डेट है।';

  @override
  String accountUpToDateAt(String time) {
    return 'अप-टू-डेट · $time';
  }

  @override
  String get accountSyncError =>
      'कुछ बदलाव अभी अपलोड नहीं हुए — अपने-आप फिर से कोशिश हो रही है।';

  @override
  String get accountSyncNow => 'अभी सिंक करें';

  @override
  String get accountDeleteConfirmTitle => 'अकाउंट और डेटा हटाएँ?';

  @override
  String get accountDeleteConfirmBody =>
      'इससे आपका अकाउंट और आपका दर्ज किया सब कुछ — आदतें, सेहत, फ़ाइनेंस, क्वेस्ट और XP — क्लाउड और इस डिवाइस से हमेशा के लिए हट जाएगा। इसे वापस नहीं लाया जा सकता।';

  @override
  String get accountDeleteGoogleReauth =>
      'पुष्टि के लिए आपसे फिर से Google से साइन इन करने को कहा जाएगा।';

  @override
  String get accountConfirmPassword => 'अपना पासवर्ड कन्फ़र्म करें';

  @override
  String get accountDeleteForever => 'हमेशा के लिए हटाएँ';

  @override
  String get accountDeleted => 'आपका अकाउंट और डेटा हटा दिया गया।';

  @override
  String get accountDeleteFailed =>
      'हटाया नहीं जा सका। कृपया फिर से कोशिश करें।';

  @override
  String get accountDeleteDescription =>
      'आपका अकाउंट और आपका दर्ज किया सारा डेटा क्लाउड और इस डिवाइस से हटा देता है।';

  @override
  String get accountDeleteButton => 'अकाउंट और डेटा हटाएँ';

  @override
  String get privacyTitle => 'गोपनीयता नीति';

  @override
  String get questsScreenTitle => 'क्वेस्ट';

  @override
  String get questsArchivedHeader => 'आर्काइव';

  @override
  String get questsNewQuestButton => 'नई क्वेस्ट';

  @override
  String get questsDetailTitle => 'क्वेस्ट की जानकारी';

  @override
  String get questsNotFound => 'क्वेस्ट नहीं मिली';

  @override
  String get questsDeleteDialogTitle => 'क्वेस्ट हटाएँ?';

  @override
  String questsDeleteDialogBody(String title) {
    return 'इससे \"$title\", उसके सभी माइलस्टोन और उनसे मिला XP हट जाएगा।';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'क्वेस्ट लेवल अप! लेवल $level — इसके माइलस्टोन जोड़ें।';
  }

  @override
  String get questsCompleteToast => 'क्वेस्ट पूरी! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'लेवल $level के माइलस्टोन';
  }

  @override
  String get questsAddMilestoneLabel => 'माइलस्टोन जोड़ें';

  @override
  String get questsEarlierLevelsHeader => 'पिछले लेवल';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'क्वेस्ट $dateString को पूरी हुई।';
  }

  @override
  String get questsFinalLevelRequirement =>
      'आखिरी लेवल: क्वेस्ट पूरी करने के लिए हर माइलस्टोन पूरा करें।';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'लेवल $nextLevel तक पहुँचने के लिए लेवल $level के सभी माइलस्टोन पूरे करें।';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'लेवल $level / $maxLevel';
  }

  @override
  String get questsCompletedButton => 'पूरी हुई';

  @override
  String get questsCompleteQuestButton => 'क्वेस्ट पूरी करें';

  @override
  String get questsLevelUpButton => 'लेवल अप करें';

  @override
  String get questsArchiveQuestButton => 'क्वेस्ट आर्काइव करें';

  @override
  String get questsDeleteQuestButton => 'क्वेस्ट हटाएँ';

  @override
  String get questsRenameMilestoneTitle => 'माइलस्टोन का नाम बदलें';

  @override
  String get questsMilestoneTitleLabel => 'माइलस्टोन का नाम';

  @override
  String get questsEditorEditTitle => 'क्वेस्ट एडिट करें';

  @override
  String get questsEditorNewTitle => 'नई क्वेस्ट';

  @override
  String get questsTitleLabel => 'क्वेस्ट का नाम';

  @override
  String get questsTitleHint => 'जैसे गिटार सोलो सीखना';

  @override
  String get questsTitleRequired => 'क्वेस्ट को एक नाम दें';

  @override
  String get questsDescriptionLabel => 'विवरण';

  @override
  String get questsDescriptionHint => 'सफलता कैसी दिखेगी?';

  @override
  String get questsEditorMilestonesHelp =>
      'लेवल 2 तक पहुँचने के लिए ये सभी पूरे करें। अगले लेवल के माइलस्टोन आप वहाँ पहुँचकर जोड़ेंगे।';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'माइलस्टोन $number';
  }

  @override
  String get questsSaveChangesButton => 'बदलाव सेव करें';

  @override
  String get questsCreateQuestButton => 'क्वेस्ट बनाएँ';

  @override
  String get navToday => 'आज';

  @override
  String get navHabits => 'आदतें';

  @override
  String get navHealth => 'सेहत';

  @override
  String get navMoney => 'पैसा';

  @override
  String get navQuests => 'क्वेस्ट';

  @override
  String get undoAction => 'वापस लें';

  @override
  String appRankGemLabel(String letter) {
    return '$letter-रैंक';
  }

  @override
  String get appBackToToday => 'आज पर लौटें';

  @override
  String get habitsDisciplineLabel => 'अनुशासन';

  @override
  String habitsTodayDone(int done, int total) {
    return '$total में से $done पूरी';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return 'पूरा करें: $name';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, आज पूरा हुआ';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस हफ़्ते $count बार पूरी',
      two: 'इस हफ़्ते $count बार पूरी',
      one: 'इस हफ़्ते $count बार पूरी',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '$name आज के लिए पूरी हुई';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '$name आर्काइव की गई';
  }

  @override
  String get habitsMoreOptions => 'और विकल्प';

  @override
  String get habitsFewerTimesPerWeek => 'हफ़्ते में कम बार';

  @override
  String get habitsMoreTimesPerWeek => 'हफ़्ते में ज़्यादा बार';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsSubtitle => 'थीम, आवाज़ और साथी';

  @override
  String get settingsAppearance => 'रूप-रंग';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsThemeSystem => 'सिस्टम';

  @override
  String get settingsThemeNight => 'रात';

  @override
  String get settingsThemeDay => 'दिन';

  @override
  String get settingsThemeHint =>
      'सिस्टम चुनने पर थीम आपके डिवाइस की लाइट या डार्क सेटिंग के हिसाब से चलती है।';

  @override
  String get settingsFeedback => 'आवाज़ और वाइब्रेशन';

  @override
  String get settingsSound => 'साउंड इफ़ेक्ट';

  @override
  String get settingsSoundHint => 'कुछ पूरा करने पर हल्की-सी आवाज़।';

  @override
  String get settingsSoundWebNote => 'वेब पर अभी आवाज़ उपलब्ध नहीं है';

  @override
  String get settingsHaptics => 'वाइब्रेशन';

  @override
  String get settingsHapticsHint => 'टैप और इनाम पर हल्का-सा वाइब्रेशन।';

  @override
  String get settingsCompanion => 'साथी';

  @override
  String settingsCompanionShow(String name) {
    return '$name को दिखाएँ';
  }

  @override
  String settingsCompanionHint(String name) {
    return 'कुछ स्क्रीन पर $name की ओर से एक छोटी, प्यारी-सी बात।';
  }

  @override
  String get settingsPipName => 'साथी का नाम';

  @override
  String get settingsPipNameHelper => 'टाइप करना पूरा होते ही सेव हो जाता है।';

  @override
  String settingsPipNameSaved(String name) {
    return 'ठीक है, अब से $name।';
  }

  @override
  String get settingsAccountSection => 'अकाउंट और गोपनीयता';

  @override
  String get profileStatus => 'स्टेटस';

  @override
  String get profileLevelLabel => 'लेवल';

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

    return 'लेवल $level तक $xpString XP और';
  }

  @override
  String get profileXpByArea => 'हर क्षेत्र का XP';

  @override
  String get profileBadges => 'बैज';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$total में से $earned';
  }

  @override
  String get profileBadgesSeeAll => 'सभी देखें';

  @override
  String get profileBadgesEmpty =>
      'आपका पहला बैज बस एक छोटे कदम की दूरी पर है।';

  @override
  String get profileShop => 'दुकान';

  @override
  String get profileShopSubtitle => 'अपने साथी के तोहफ़ों पर चमकियाँ खर्च करें';

  @override
  String get achTitle => 'उपलब्धियाँ';

  @override
  String achEarnedCount(int earned, int total) {
    return '$total में से $earned हासिल';
  }

  @override
  String get achTitleHint =>
      'कुछ बैज के साथ ख़िताब भी मिलता है। उसे अपनाने के लिए हासिल किए बैज पर टैप करें।';

  @override
  String achCurrentTitle(String title) {
    return 'आपका ख़िताब: $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString को मिला';
  }

  @override
  String get achLocked => 'लॉक है';

  @override
  String achUnlocksTitle(String title) {
    return 'ख़िताब: $title';
  }

  @override
  String get achWearing => 'आपका ख़िताब';

  @override
  String get achUseTitle => 'ख़िताब अपनाएँ';

  @override
  String get achRemoveTitle => 'ख़िताब हटाएँ';

  @override
  String achTitleSet(String title) {
    return 'अब आप $title हैं।';
  }

  @override
  String get achTitleCleared => 'ख़िताब हटा दिया गया।';

  @override
  String get achTierBronze => 'ब्रॉन्ज़';

  @override
  String get achTierSilver => 'सिल्वर';

  @override
  String get achTierGold => 'गोल्ड';

  @override
  String get achTierPlatinum => 'प्लैटिनम';

  @override
  String get achFirstHabitName => 'पहला कदम';

  @override
  String get achStreak7Name => 'स्थिर चाल';

  @override
  String get achStreak30Name => 'अटूट लय';

  @override
  String get achMeals50Name => 'भरपेट';

  @override
  String get achMoves25Name => 'चुस्त-दुरुस्त';

  @override
  String get achSpends100Name => 'मुनीम';

  @override
  String get achMilestones10Name => 'माइलस्टोन उस्ताद';

  @override
  String get achQuestCompleteName => 'क्वेस्ट पूरी';

  @override
  String achRankName(String letter) {
    return '$letter-रैंक';
  }

  @override
  String get achFirstBossName => 'बॉस ढेर';

  @override
  String get achBossHunterName => 'बॉस शिकारी';

  @override
  String get achFirstPlayName => 'खेल का समय';

  @override
  String get achFirstPurchaseName => 'पहला ख़ज़ाना';

  @override
  String get achFullyGrownName => 'पूरा विकास';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आदतें पूरी करें।',
      one: 'पहली बार कोई आदत पूरी करें।',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'किसी भी आदत पर $count की स्ट्रीक बनाएँ।';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार खाना दर्ज करें।',
      one: 'कोई भी खाना दर्ज करें।',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'XP दिलाने वाली $count एक्टिविटी दर्ज करें।',
      one: 'XP दिलाने वाली कोई एक्टिविटी दर्ज करें।',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लेन-देन दर्ज करें।',
      one: 'कोई लेन-देन दर्ज करें।',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'क्वेस्ट के $count माइलस्टोन पूरे करें।',
      one: 'क्वेस्ट का कोई माइलस्टोन पूरा करें।',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्वेस्ट पूरी करें।',
      one: 'कोई क्वेस्ट पूरी करें।',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'लेवल $level तक पहुँचें।';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हफ़्ते के $count बॉस हराएँ।',
      one: 'हफ़्ते के किसी बॉस को हराएँ।',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बगिया में इनाम वाले $count खेल पूरे करें।',
      one: 'बगिया में इनाम वाला कोई खेल पूरा करें।',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दुकान से $count चीज़ें ख़रीदें।',
      one: 'दुकान से कुछ ख़रीदें।',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return 'अपने साथी को पूरा बढ़ने में मदद करें: लेवल $level तक पहुँचें।';
  }

  @override
  String get achTitleSteady => 'अडिग';

  @override
  String get achTitleUnbroken => 'अटूट';

  @override
  String get achTitlePathfinder => 'पथप्रदर्शक';

  @override
  String get achTitleBossbreaker => 'बॉस-विजेता';

  @override
  String get achTitleBossHunter => 'बॉस शिकारी';

  @override
  String get achTitleGroveKeeper => 'बगिया रक्षक';

  @override
  String get authOr => 'या';

  @override
  String get authShowPassword => 'पासवर्ड दिखाएँ';

  @override
  String get authHidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get authGuestNote =>
      'आप कभी भी अपनी प्रोफ़ाइल से साइन इन कर सकते हैं।';

  @override
  String get accountStatus => 'अकाउंट';

  @override
  String get accountSync => 'सिंक';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal बाकी';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal ज़्यादा';
  }

  @override
  String get healthMealsToday => 'आज का खाना';

  @override
  String get healthRecentSessions => 'हाल के सेशन';

  @override
  String healthDeleteTooltip(String name) {
    return '$name हटाएँ';
  }

  @override
  String healthEntryRemoved(String name) {
    return '$name हटाया गया';
  }

  @override
  String get healthRecentFoods => 'हाल के';

  @override
  String healthStepDown(String amount) {
    return '$amount कम करें';
  }

  @override
  String healthStepUp(String amount) {
    return '$amount बढ़ाएँ';
  }

  @override
  String get questsHudLabel => 'क्वेस्टलाइन';

  @override
  String get questsPipIntro =>
      'क्वेस्ट यानी बड़े लक्ष्य, छोटे-छोटे कदमों में बँटे हुए। शुरुआत के लिए एक चुनें, या अपनी खुद की बनाएँ।';

  @override
  String get questsStartWithHeader => 'इनसे शुरू करें';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps कदमों से',
      one: '$steps कदम से',
    );
    return '$levels लेवल · शुरुआत $_temp0';
  }

  @override
  String get questsTemplateRunTitle => '10 किमी दौड़ें';

  @override
  String get questsTemplateRunStep1 => 'बिना रुके 2 किमी दौड़ें';

  @override
  String get questsTemplateRunStep2 => 'एक हफ़्ते में तीन बार दौड़ें';

  @override
  String get questsTemplateRunStep3 => 'अपनी 10 किमी दौड़ की तारीख़ तय करें';

  @override
  String get questsTemplateReadTitle => 'इस साल 12 किताबें पढ़ें';

  @override
  String get questsTemplateReadStep1 => 'अपनी पहली किताब चुनें';

  @override
  String get questsTemplateReadStep2 => 'एक हफ़्ते तक रोज़ 20 पन्ने पढ़ें';

  @override
  String get questsTemplateReadStep3 => 'अपनी पहली किताब पूरी करें';

  @override
  String get questsTemplateFundTitle => '3 महीने का इमरजेंसी फ़ंड बनाएँ';

  @override
  String get questsTemplateFundStep1 =>
      'एक महीने के ज़रूरी खर्चों का हिसाब लगाएँ';

  @override
  String get questsTemplateFundStep2 => 'एक अलग बचत खाता खोलें';

  @override
  String get questsTemplateFundStep3 =>
      'हर महीने अपने-आप होने वाला ट्रांसफ़र सेट करें';

  @override
  String get questsCreateOwnButton => 'अपनी क्वेस्ट बनाएँ';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'लेवल $level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done/$total माइलस्टोन',
      one: '$done/$total माइलस्टोन',
      zero: 'अभी कोई माइलस्टोन नहीं',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => 'पूरी हुई';

  @override
  String get questsCardReadyToLevelUp => 'लेवल अप के लिए तैयार';

  @override
  String get questsCardReadyToComplete => 'पूरी करने के लिए तैयार';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total में से $done माइलस्टोन पूरे',
      one: '$total में से $done माइलस्टोन पूरा',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'लेवल';

  @override
  String get questsQuestMenuTooltip => 'क्वेस्ट के विकल्प';

  @override
  String get questsMilestoneMenuTooltip => 'माइलस्टोन के विकल्प';

  @override
  String get questsUnarchiveQuestButton => 'आर्काइव से निकालें';

  @override
  String get questsArchivedToast => 'क्वेस्ट आर्काइव की गई';

  @override
  String get questsDeletedToast => 'क्वेस्ट हटाई गई';

  @override
  String get questsMilestoneDeletedToast => 'माइलस्टोन हटाया गया';

  @override
  String get questsArchivedNote =>
      'यह क्वेस्ट आर्काइव में है। आगे बढ़ने के लिए इसे आर्काइव से निकालें।';

  @override
  String get questsNoMilestonesYet => 'इस लेवल के लिए अभी कोई माइलस्टोन नहीं।';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'हर लेवल में ज़्यादा से ज़्यादा $max माइलस्टोन।';
  }

  @override
  String get questsRenameMilestoneAction => 'नाम बदलें';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'माइलस्टोन $number हटाएँ';
  }

  @override
  String get questsMilestoneRequired => 'कम से कम एक माइलस्टोन जोड़ें';

  @override
  String get financeMoneyPathLabel => 'पैसों की राह';

  @override
  String get financeTipsLabel => 'टिप्स';

  @override
  String get financeLevelGuideTitle => 'कार्ड, लोन और रोज़ का खर्च';

  @override
  String financeCardsLoansStatus(String status) {
    return 'कार्ड और लोन · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return 'रोज़ का खर्च · $status';
  }

  @override
  String get financeNotSpentLabel => 'बचा हुआ';

  @override
  String get financeTransactionsTitle => 'लेन-देन';

  @override
  String financeTransactionDeleted(String label) {
    return '$label हटाया गया';
  }

  @override
  String get financeDateLabel => 'तारीख़';

  @override
  String get financeDateEarlier => 'पहले';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन पहले तक दर्ज करें',
      one: '$days दिन पहले तक दर्ज करें',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'टैग और नोट';

  @override
  String get financeBaselineTitle => 'अपनी शुरुआती स्थिति तय करें';

  @override
  String get financeBaselineBody =>
      'अपना शुरुआती लेवल जानने के लिए अपनी मासिक आय और बैंक बैलेंस डालें। बस एक मिनट लगेगा।';

  @override
  String get financeBaselineAction => 'शुरुआत तय करें';

  @override
  String get financeOnboardingPrivacy =>
      'आपके आँकड़े सिर्फ़ आपके डिवाइस और आपके निजी बैकअप में रहते हैं।';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return 'शुरुआती लक्ष्य: महीने में $budget तक खर्च करें और $savings बचाएँ। आप इन्हें कभी भी बदल सकते हैं।';
  }

  @override
  String get bossNameSnoozeSlime => 'झपकी चिपकू';

  @override
  String get bossNameDoomscrollWisp => 'स्क्रॉल छलावा';

  @override
  String get bossNameClutterGolem => 'कबाड़ पुतला';

  @override
  String get bossNameImpulseImp => 'झटपट शैतान';

  @override
  String get bossFlavourSnoozeSlime => 'इसे स्नूज़ बटन कुछ ज़्यादा ही पसंद है।';

  @override
  String get bossFlavourDoomscrollWisp =>
      'हर “बस एक और स्क्रॉल” के साथ यह और तेज़ चमकता है।';

  @override
  String get bossFlavourClutterGolem =>
      'उन चीज़ों का दोस्ताना ढेर, जो कभी अपनी जगह नहीं रखी गईं।';

  @override
  String get bossFlavourImpulseImp =>
      'यह उन चीज़ों के लिए सिक्के झपट लेता है, जिनकी आपको ज़रूरत नहीं थी।';

  @override
  String get bossSpriteSnoozeSlime =>
      'झपकी चिपकू, रात की टोपी पहने एक ऊँघता-सा चिपचिपा जीव';

  @override
  String get bossSpriteDoomscrollWisp =>
      'स्क्रॉल छलावा, फ़ोन की रोशनी में जगमगाती एक नन्ही भूतिया लौ';

  @override
  String get bossSpriteClutterGolem =>
      'कबाड़ पुतला, डिब्बों और किताबों का एक दोस्ताना ढेर';

  @override
  String get bossSpriteImpulseImp =>
      'झटपट शैतान, सिक्के को गले लगाए एक नन्हा शैतान';

  @override
  String get bossScreenLabel => 'हफ़्ते का बॉस';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: 'आख़िरी दिन',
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
    return 'बॉस का HP: $max में से $hp';
  }

  @override
  String bossRule(int cap) {
    return 'इस हफ़्ते दर्ज की गई आदतें, खाना, वर्कआउट और पैसों का हिसाब — सब बॉस पर वार करते हैं, और पूरी हुई क्वेस्ट और लेवल अप सबसे ज़ोरदार वार करते हैं। एक दिन में बॉस को ज़्यादा से ज़्यादा $cap डैमेज लग सकता है।';
  }

  @override
  String get bossLastHits => 'हाल के वार';

  @override
  String get bossNoHits =>
      'अभी तक कोई वार नहीं। पहला वार करने के लिए कोई आदत पूरी करें या खाना दर्ज करें।';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, $damage डैमेज';
  }

  @override
  String get bossHitHabit => 'आदत पूरी';

  @override
  String get bossHitMeal => 'खाना दर्ज';

  @override
  String get bossHitActivity => 'एक्टिविटी';

  @override
  String get bossHitMoney => 'लेन-देन दर्ज';

  @override
  String get bossHitMilestone => 'माइलस्टोन';

  @override
  String get bossHitLevelUp => 'लेवल अप';

  @override
  String get bossHitQuest => 'क्वेस्ट पूरी';

  @override
  String get bossHitOther => 'प्रगति';

  @override
  String get bossRewardTitle => 'रविवार तक इसे हराएँ';

  @override
  String bossRewardBody(int motes) {
    return '$motes चमकियाँ। पहला और चौथा बॉस हराने पर ख़िताब भी मिलता है।';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString को हराया';
  }

  @override
  String bossDefeatedBody(int motes) {
    return 'Pip की बगिया के लिए +$motes चमकियाँ। सोमवार को नया बॉस आएगा।';
  }

  @override
  String get bossDefeatedBadge => 'हार गया';

  @override
  String get bossLastWeekLabel => 'पिछला हफ़्ता';

  @override
  String bossLastWeekBeaten(String name) {
    return 'आपने $name को हरा दिया।';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return '$name $hp HP के साथ बच निकला। यह हफ़्ता एक नई शुरुआत है।';
  }

  @override
  String get shopScreenLabel => 'दुकान';

  @override
  String get shopTitle => 'Pip के लिए तोहफ़े';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चमकियाँ',
      one: '$count चमकी',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'एक्सेसरीज़';

  @override
  String get shopTabDecorations => 'सजावट';

  @override
  String get shopHint =>
      'चमकियाँ Pip की बगिया में इनाम वाले खेलों, उपलब्धियों और हफ़्ते के बॉस से मिलती हैं। इनसे आपका XP कभी नहीं बदलता।';

  @override
  String get shopUnfundedTitle => 'एक ख़रीद चमकियों का इंतज़ार कर रही है';

  @override
  String shopUnfundedBody(String items) {
    return '$items दूसरे डिवाइस पर तब ख़रीदा गया, जब चमकियाँ कम पड़ गई थीं। काफ़ी चमकियाँ होते ही यह अपने-आप अनलॉक हो जाएगा।';
  }

  @override
  String get shopStateWearing => 'पहना है';

  @override
  String get shopStateOwned => 'आपका है';

  @override
  String get shopStateInGrove => 'बगिया में';

  @override
  String get shopStateHidden => 'छिपा है';

  @override
  String shopStateLocked(String letter) {
    return '$letter-रैंक पर अनलॉक';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चमकियाँ कम',
      one: '$count चमकी कम',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'चमकियों का इंतज़ार';

  @override
  String get shopItemBandana => 'बंदाना';

  @override
  String get shopItemBell => 'घंटी';

  @override
  String get shopItemCape => 'केप';

  @override
  String get shopItemLeafWings => 'पत्तों के पंख';

  @override
  String get shopItemLantern => 'लालटेन';

  @override
  String get shopItemBook => 'किताब';

  @override
  String get shopItemLanternPost => 'लालटेन खंभा';

  @override
  String get shopItemFlowerBed => 'फूलों की क्यारी';

  @override
  String get shopItemBench => 'बेंच';

  @override
  String get shopItemStonePath => 'पत्थर की पगडंडी';

  @override
  String get shopItemStarMobile => 'तारों की लटकन';

  @override
  String get shopItemKoi => 'सुनहरी मछली';

  @override
  String get shopDescBandana => 'छोटे-छोटे रोमांच के लिए एक मुलायम स्कार्फ़।';

  @override
  String get shopDescBell =>
      'एक नन्ही घंटी, जो Pip के फुदकने पर रुनझुन बजती है।';

  @override
  String get shopDescCape => 'हिम्मत भरे दिनों के लिए एक छोटा-सा केप।';

  @override
  String get shopDescLeafWings => 'दो पत्ते, जो पंखों की तरह फड़फड़ाते हैं।';

  @override
  String get shopDescLantern => 'देर शाम की सैर के लिए एक नन्ही लालटेन।';

  @override
  String get shopDescBook => 'सुकून के पलों के लिए एक छोटी-सी किताब।';

  @override
  String get shopDescLanternPost => 'पगडंडी के किनारे एक गुनगुनी रोशनी।';

  @override
  String get shopDescFlowerBed => 'सुकून भरे फूलों की एक छोटी क्यारी।';

  @override
  String get shopDescBench => 'कुछ देर बैठकर सुस्ताने की जगह।';

  @override
  String get shopDescStonePath => 'घास के बीच से गुज़रते पत्थर।';

  @override
  String get shopDescStarMobile => 'हवा में धीरे-धीरे घूमते नन्हे तारे।';

  @override
  String get shopDescKoi => 'तालाब के लिए एक धीमी, खुशमिज़ाज मछली।';

  @override
  String get shopSlotNeck => 'गले में पहनने के लिए';

  @override
  String get shopSlotBack => 'पीठ पर पहनने के लिए';

  @override
  String get shopSlotHeld => 'Pip के हाथ में';

  @override
  String get shopDecorationNote => 'Pip की बगिया में रखा जाएगा';

  @override
  String shopPreviewAccessory(String item) {
    return '$item पहने हुए Pip';
  }

  @override
  String shopBuyButton(int price) {
    return '$price चमकियों में ख़रीदें';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return '$item ख़रीदें?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return 'इसकी क़ीमत $price चमकियाँ है। इसके बाद आपके पास $left बचेंगी।';
  }

  @override
  String get shopBuyConfirm => 'ख़रीदें';

  @override
  String shopResultOk(String item) {
    return '$item अब आपके पास है!';
  }

  @override
  String get shopResultNotEnough => 'अभी चमकियाँ काफ़ी नहीं हैं।';

  @override
  String shopResultRankLocked(String letter) {
    return 'यह $letter-रैंक पर अनलॉक होगा।';
  }

  @override
  String get shopResultAlreadyOwned => 'यह पहले से आपके पास है।';

  @override
  String get shopResultUnknown => 'यह चीज़ अब दुकान में नहीं है।';

  @override
  String shopNotEnoughHint(int balance) {
    return 'आपके पास $balance चमकियाँ हैं। बगिया में इनाम वाले खेलों और हफ़्ते के बॉस से और चमकियाँ मिलती हैं।';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return 'इसे ख़रीदने के लिए $letter-रैंक (लेवल $level) तक पहुँचें।';
  }

  @override
  String shopWaitingHint(int price) {
    return 'दूसरे डिवाइस पर ख़रीदा गया। $price चमकियाँ होते ही यह अनलॉक हो जाएगा।';
  }

  @override
  String get shopLockedButton => 'लॉक है';

  @override
  String get shopWear => 'पहनाएँ';

  @override
  String get shopTakeOff => 'उतारें';

  @override
  String shopWearReplaces(String item) {
    return 'इसे पहनने के लिए Pip को $item उतारना होगा।';
  }

  @override
  String get shopShowInGrove => 'बगिया में रखें';

  @override
  String get shopHideFromGrove => 'बगिया से हटाएँ';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, $form रूप';
  }

  @override
  String get pipMoodNeutral => 'शांत';

  @override
  String get pipMoodHappy => 'खुश';

  @override
  String get pipMoodCheer => 'जोश में';

  @override
  String get pipMoodThinking => 'सोच में';

  @override
  String get pipMoodSleepy => 'नींद में';

  @override
  String get pipFormSprout => 'अंकुर';

  @override
  String get pipFormTwoLeaves => 'दो पत्तियाँ';

  @override
  String get pipFormBud => 'कली';

  @override
  String get pipFormBloom => 'फूल';

  @override
  String get pipFormLeafCrown => 'पत्तों का ताज';

  @override
  String get pipFormCrown => 'ताज';

  @override
  String pipNoticeHint(String name) {
    return '$name की बगिया खोलें';
  }

  @override
  String get pipLineAllDone => 'आज का सब पूरा हो गया। बहुत बढ़िया।';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज बस $count आदतें और, फिर उनकी स्ट्रीक बनी रहेंगी।',
      one: 'आज बस एक आदत और, फिर उसकी स्ट्रीक बनी रहेगी।',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight =>
      'काफ़ी देर हो गई है। जो बचा है, वह कल तक रुक सकता है।';

  @override
  String get pipLineMissedYesterday =>
      'कल छूट गया? एक बार चूकना चलता है। बस लगातार दो बार नहीं।';

  @override
  String get pipLineMealNotLogged =>
      'आज अभी तक कोई खाना दर्ज नहीं हुआ। एक जोड़ें?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'लेवल $level तक बस $xpString XP। आप करीब हैं।';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मेरे अगले रूप तक बस $count लेवल और।',
      one: 'मेरे अगले रूप तक बस एक लेवल और।',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay => 'आज कोई आदत तय नहीं है। आराम भी मायने रखता है।';

  @override
  String get pipLineNewUser =>
      'किसी एक छोटी चीज़ से शुरू करें। हिसाब रखना मेरा काम।';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'रोज़ की $count क्वेस्ट बाकी हैं। छोटे कदम भी गिने जाते हैं।',
      one: 'रोज़ की $count क्वेस्ट बाकी है। छोटे कदम भी गिने जाते हैं।',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$weekday · $date';
  }

  @override
  String todayGreetingMorning(String name) {
    return 'सुप्रभात, $name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String todayGreetingEvening(String name) {
    return 'शुभ संध्या, $name';
  }

  @override
  String get todayGreetingMorningPlain => 'सुप्रभात';

  @override
  String get todayGreetingAfternoonPlain => 'नमस्ते';

  @override
  String get todayGreetingEveningPlain => 'शुभ संध्या';

  @override
  String get todayProfileTooltip => 'प्रोफ़ाइल';

  @override
  String get todayStatusLabel => 'स्टेटस';

  @override
  String get todayLevelLabel => 'लेवल';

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

    return 'लेवल $level तक $xpString XP और';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'लेवल $level की ओर XP';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return 'आदतें: आज $total में से $done पूरी';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return 'सेहत: आज $kcalString kcal दर्ज';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'पैसा: इस महीने नेट $amount';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'क्वेस्ट: $count चालू',
      one: 'क्वेस्ट: $count चालू',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area: अभी कुछ नहीं';
  }

  @override
  String get todayDailyQuests => 'रोज़ की क्वेस्ट';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$total में से $done पूरी';
  }

  @override
  String get todayQuestsEmpty => 'आज की सूची खाली है। इस सुकून का मज़ा लें।';

  @override
  String get todayQuestMeal => 'खाना दर्ज करें';

  @override
  String todayQuestMove(int minutes) {
    return '$minutes मिनट एक्टिव रहें';
  }

  @override
  String get todayQuestSpend => 'आज का खर्च दर्ज करें';

  @override
  String get todayQuestSetupHabit => 'अपनी पहली आदत शुरू करें';

  @override
  String get todayQuestSetupHabitSubtitle => 'कुछ छोटा, जो आप रोज़ कर सकें';

  @override
  String get todayQuestSetupQuest => 'एक क्वेस्ट शुरू करें';

  @override
  String get todayQuestSetupQuestSubtitle =>
      'एक बड़ा लक्ष्य, छोटे कदमों में बँटा';

  @override
  String get todayQuestSetupMoney => 'पैसों का हिसाब सेट करें';

  @override
  String get todayQuestSetupMoneySubtitle => 'लगभग एक मिनट लगता है';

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
    return 'पूरा करें: $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, पूरा हुआ';
  }

  @override
  String todayUndoAction(String title) {
    return 'अधूरा मार्क करें: $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '$title पूरा हुआ';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$title पूरा हुआ · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return '$total में से चरण $step';
  }

  @override
  String get onboardingSkip => 'छोड़ें';

  @override
  String get onboardingBack => 'पीछे';

  @override
  String get onboardingContinue => 'आगे बढ़ें';

  @override
  String onboardingMeetPip(String name) {
    return 'नमस्ते, मैं $name हूँ! आपकी प्रगति पर मेरी नज़र रहेगी, और समय-समय पर प्यार भरी याद भी।';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rank-रैंक · $form';
  }

  @override
  String get onboardingNameQuestion => 'मैं आपको क्या कहकर बुलाऊँ?';

  @override
  String get onboardingNameHint => 'आपका नाम';

  @override
  String get onboardingNameNote => 'आप इसे बाद में प्रोफ़ाइल में बदल सकते हैं।';

  @override
  String onboardingFocusGreeting(String name) {
    return 'आपसे मिलकर अच्छा लगा, $name।';
  }

  @override
  String get onboardingFocusQuestion => 'आप किस पर काम करना चाहेंगे?';

  @override
  String get onboardingFocusNote =>
      'जितने चाहें चुनें। आपकी रोज़ की क्वेस्ट इन्हीं पर आधारित होंगी; कुछ न चुनें तो सभी शामिल होंगे।';

  @override
  String get onboardingHabitQuestion => 'पहली आदत चुनें';

  @override
  String get onboardingHabitNote =>
      'छोटा रखना ही असली बात है। आप इसे कभी भी बदल सकते हैं।';

  @override
  String get onboardingHabitStart => 'इस आदत से शुरू करें';

  @override
  String get onboardingFinish => 'चलिए शुरू करें';

  @override
  String get onboardingHabitRead => '10 पन्ने पढ़ें';

  @override
  String get onboardingHabitWater => 'एक गिलास पानी पिएँ';

  @override
  String get onboardingHabitWalk => '10 मिनट टहलें';

  @override
  String get onboardingHabitStretch => '5 मिनट स्ट्रेच करें';

  @override
  String get onboardingHabitMeditate => '5 मिनट ध्यान करें';

  @override
  String get onboardingHabitPlan => 'कल की योजना बनाएँ';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · रोज़ $minutes मिनट';
  }

  @override
  String get onboardingHabitCreateError =>
      'आदत नहीं जुड़ सकी। आप इसे बाद में आदतें टैब से जोड़ सकते हैं।';

  @override
  String get groveHud => 'Pip की बगिया';

  @override
  String get groveTitle => 'थोड़ा सुस्ता लें';

  @override
  String get groveSceneLabel =>
      'Pip की बगिया: एक तालाब, एक चमकता पेड़ और हफ़्ते का नोटिस बोर्ड';

  @override
  String get groveHop => 'Pip की छलाँग';

  @override
  String get groveHopHint => 'तालाब पर छलाँग वाला खेल खेलें';

  @override
  String get groveBreathe => 'साँस लें';

  @override
  String get groveBreatheHint => 'Pip के साथ धीरे-धीरे साँस लें';

  @override
  String get groveBoss => 'हफ़्ते का बॉस';

  @override
  String get groveBossHint => 'इस हफ़्ते का बॉस देखें';

  @override
  String get groveShop => 'दुकान';

  @override
  String get groveGames => 'खेल';

  @override
  String get groveShopHint => 'सजावट और एक्सेसरीज़ पर चमकियाँ खर्च करें';

  @override
  String get grovePlaysTitle => 'आज के इनाम वाले खेल';

  @override
  String grovePlaysCount(int left, int max) {
    return '$max में से $left';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return 'आज बचे इनाम वाले खेल: $max में से $left। आज खेले गए: $used।';
  }

  @override
  String get grovePlaysBody =>
      'रोज़ की हर पूरी क्वेस्ट पर एक खेल मिलता है। खेलों से Pip की बगिया के लिए चमकियाँ मिलती हैं, XP कभी नहीं।';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चमकियाँ',
      one: '$count चमकी',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'चमकियाँ',
      one: 'चमकी',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'आपका खेल सेव हो रहा है…';

  @override
  String groveRewardEarned(int motes) {
    return 'Pip की बगिया के लिए +$motes चमकियाँ';
  }

  @override
  String get groveRewardPractice =>
      'प्रैक्टिस राउंड। इनाम वाला खेल पाने के लिए रोज़ की एक क्वेस्ट पूरी करें।';

  @override
  String groveRewardAllUsed(int max) {
    return 'प्रैक्टिस राउंड। आज के सभी $max इनाम वाले खेल हो चुके हैं।';
  }

  @override
  String get groveBackToGrove => 'बगिया में लौटें';

  @override
  String get grovePause => 'रोकें';

  @override
  String get grovePaused => 'रुका हुआ';

  @override
  String get groveResume => 'जारी रखें';

  @override
  String get groveStartOver => 'फिर से शुरू करें';

  @override
  String get hopHint => 'फुदकने के लिए टैप करें · ऊँची छलाँग के लिए दबाए रखें';

  @override
  String get hopGameLabel =>
      'Pip की छलाँग। फुदकने के लिए टैप करें, ऊँची छलाँग के लिए दबाए रखें।';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds सेकंड बाकी',
      one: '$seconds सेकंड बाकी',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return '$total में से $left दिल बाकी';
  }

  @override
  String get hopTimeUp => 'समय पूरा!';

  @override
  String get hopOutOfHearts => 'दिल ख़त्म';

  @override
  String get hopScore => 'स्कोर';

  @override
  String get hopMotes => 'चमकियाँ';

  @override
  String get hopPads => 'पत्ते';

  @override
  String get hopBest => 'रिकॉर्ड';

  @override
  String get hopNewBest => 'नया रिकॉर्ड!';

  @override
  String get hopPlayAgain => 'फिर से खेलें';

  @override
  String get breatheHud => 'Pip के साथ साँस लें';

  @override
  String get breathePattern => 'बॉक्स · 4-4-4-4';

  @override
  String get breathePatternLabel =>
      'बॉक्स ब्रीदिंग: साँस लें, रोकें, छोड़ें और फिर रोकें, हर बार 4 सेकंड';

  @override
  String get breatheGetReady => 'तैयार हो जाइए';

  @override
  String get breatheIn => 'साँस लें';

  @override
  String get breatheHold => 'रोकें';

  @override
  String get breatheOut => 'साँस छोड़ें';

  @override
  String breatheCycle(int current, int total) {
    return 'साँस $current/$total';
  }

  @override
  String get breatheHint =>
      'साँस लेते समय स्क्रीन पर कहीं भी दबाए रखें।\nसाँस छोड़ते समय उँगली हटा लें।';

  @override
  String breatheCountsToward(String habit) {
    return 'पूरा करने पर यह $habit में गिना जाएगा';
  }

  @override
  String get breatheFinishedTitle => 'बहुत बढ़िया';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pip के साथ $count धीमी साँसें।',
      one: 'Pip के साथ $count धीमी साँस।',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return '$habit पूरा मार्क करें';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '$habit आज के लिए पूरा हुआ';
  }

  @override
  String get breatheAgain => 'फिर से साँस लें';

  @override
  String get celebrateLevelUp => 'लेवल अप';

  @override
  String get celebrateLevel => 'लेवल';

  @override
  String celebrateLevelShort(int level) {
    return 'लेवल $level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name: लेवल $from से लेवल $to तक';
  }

  @override
  String get celebrateMarkSpot => 'बिंदी';

  @override
  String get celebrateMarkSash => 'पटका';

  @override
  String get celebrateMarkSpark => 'चिंगारी';

  @override
  String get celebrateMarkArms => 'नन्हे हाथ';

  @override
  String get celebrateMarkTassel => 'फुँदना';

  @override
  String get celebrateMarkEyeGlint => 'आँखों की चमक';

  @override
  String get celebrateMarkBlush => 'गालों की लाली';

  @override
  String get celebrateMarkRankPin => 'रैंक पिन';

  @override
  String get celebrateMarkAura => 'आभा';

  @override
  String get celebrateMarkGoldRim => 'सुनहरा किनारा';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name को एक नई बिंदी मिली';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name को एक पटका मिला';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name को एक चिंगारी मिली';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name के नन्हे हाथ निकल आए';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name को एक फुँदना मिला';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$name की आँखों में चमक आ गई';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name के गालों पर हल्की लाली आ गई';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name ने रैंक पिन कमाया';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name को एक हल्की-सी आभा मिली';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name ने सुनहरा किनारा कमाया';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name को $count नए निशान मिले',
      one: '$name को $count नया निशान मिला',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name का विकास पूरा हुआ, और उसे आप पर गर्व है';
  }

  @override
  String get celebrateMarkPerLevel => 'हर लेवल पर एक नया निशान।';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$letter-रैंक पर $name की दो पत्तियाँ निकलने में $count लेवल बाकी।',
      one:
          '$letter-रैंक पर $name की दो पत्तियाँ निकलने में बस $count लेवल बाकी।',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$letter-रैंक पर $name की कली निकलने में $count लेवल बाकी।',
      one: '$letter-रैंक पर $name की कली निकलने में बस $count लेवल बाकी।',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$letter-रैंक पर $name के खिलने में $count लेवल बाकी।',
      one: '$letter-रैंक पर $name के खिलने में बस $count लेवल बाकी।',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$letter-रैंक पर $name को पत्तों का ताज मिलने में $count लेवल बाकी।',
      one:
          '$letter-रैंक पर $name को पत्तों का ताज मिलने में बस $count लेवल बाकी।',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$letter-रैंक पर $name को ताज मिलने में $count लेवल बाकी।',
      one: '$letter-रैंक पर $name को ताज मिलने में बस $count लेवल बाकी।',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name अपने आख़िरी रूप में है। फिर भी हर लेवल एक नया निशान जोड़ता है।';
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
    return 'लेवल $level तक';
  }

  @override
  String get celebrateNice => 'बढ़िया';

  @override
  String get celebrateSystemNotice => 'सिस्टम सूचना';

  @override
  String get celebrateRankUp => 'रैंक अप';

  @override
  String celebrateRankReached(int level) {
    return 'आपने लेवल $level पा लिया। आपकी दर्ज की हर आदत, हर खाना, हर खर्च और हर माइलस्टोन आपको यहाँ तक लाया है।';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name की दो पत्तियाँ निकल आईं';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name की कली निकल आई';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name पर फूल खिल गया';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name को पत्तों का ताज मिला';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name को ताज मिला';
  }

  @override
  String get celebrateGrowthRule => 'हर रैंक पर नया रूप, हर लेवल पर नया निशान।';

  @override
  String get celebrateTotalXp => 'कुल XP';

  @override
  String get celebrateNextRank => 'अगली रैंक';

  @override
  String get celebrateTopRank => 'सबसे ऊँची रैंक मिल गई';

  @override
  String get celebrateContinue => 'आगे बढ़ें';

  @override
  String get celebrateSkip => 'छोड़ें';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'लेवल अप! आपने लेवल $level पा लिया।';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'रैंक अप! अब आप $rank हैं।';
  }

  @override
  String get todayQuestMealHint => 'कोई भी खाना या नाश्ता';

  @override
  String get todayQuestMoveHint => 'टहलना भी गिना जाता है';

  @override
  String get todayQuestSpendHint => 'जो भी खर्च किया या कमाया';

  @override
  String get todayAttrSetUp => 'सेट करें';

  @override
  String get todayAttrStartOne => 'शुरू करें';

  @override
  String get fireflyTitle => 'जुगनू पकड़';

  @override
  String get fireflyHotspotHint => 'घास के मैदान में जुगनुओं को जार में पकड़ें';

  @override
  String get fireflyGameLabel =>
      'जुगनू पकड़। Pip को चलाने के लिए खींचें और जुगनुओं को जार में पकड़ें।';

  @override
  String get fireflyHint => 'Pip को चलाने के लिए खींचें · जुगनू पकड़ें';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'जार में $count जुगनू',
      one: 'जार में $count जुगनू',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'चमक';

  @override
  String fireflyGlowAt(int count) {
    return '$count पर ×2';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'चमक का सिलसिला: $total में से $count';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'चमकता जार: अगले $count जुगनू दोगुने गिने जाएँगे',
      one: 'चमकता जार: अगला जुगनू दोगुना गिना जाएगा',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'जुगनू';

  @override
  String get fireflyGolden => 'सुनहरी';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'समय पूरा! आपने $score अंक बनाए।',
      one: 'समय पूरा! आपने $score अंक बनाया।',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'पत्ते की उड़ान';

  @override
  String get glideHotspotHint =>
      'गिरते पत्ते पर बैठकर डालियों के बीच से निकलें';

  @override
  String get glideGameLabel =>
      'पत्ते की उड़ान। ऊपर उठने के लिए टैप करें और डालियों के बीच की जगह से निकलें।';

  @override
  String get glideHint => 'ऊपर उठने के लिए टैप करें · डालियों के बीच से निकलें';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'स्कोर: $count अंक',
      one: 'स्कोर: $count अंक',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'रास्ते';

  @override
  String get glideDew => 'ओस';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'दिल ख़त्म। आपने $score अंक बनाए।',
      one: 'दिल ख़त्म। आपने $score अंक बनाया।',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'लालटेन की गूँज';

  @override
  String get lanternHotspotHint =>
      'लालटेनों को जलते देखें, फिर उसी क्रम में दोहराएँ';

  @override
  String get lanternGameLabel =>
      'लालटेन की गूँज। लालटेनों को जलते देखें, फिर उन्हें उसी क्रम में टैप करें।';

  @override
  String get lanternHint => 'लालटेनों को देखें · फिर उसी क्रम में टैप करें';

  @override
  String get lanternRound => 'राउंड';

  @override
  String lanternRoundLabel(int round) {
    return 'राउंड $round';
  }

  @override
  String get lanternWatch => 'देखें';

  @override
  String get lanternYourTurn => 'आपकी बारी';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return 'देखें: $total में से कदम $step';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'आपकी बारी: $total में से कदम $step';
  }

  @override
  String get lanternLeaf => 'पत्ता';

  @override
  String get lanternMoon => 'चाँद';

  @override
  String get lanternStar => 'तारा';

  @override
  String get lanternDrop => 'बूँद';

  @override
  String lanternButton(String name) {
    return '$name लालटेन';
  }

  @override
  String lanternButtonLit(String name) {
    return '$name लालटेन, जल रही है';
  }

  @override
  String get lanternMistakeAnnounce => 'यह नहीं। फिर से देखें।';

  @override
  String get lanternLanterns => 'लालटेन';

  @override
  String get lanternPerfect => 'बेहतरीन गूँज!';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'दिल ख़त्म। आपने $score राउंड दोहराए।',
      one: 'दिल ख़त्म। आपने $score राउंड दोहराया।',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'बेहतरीन गूँज! आपने सभी $score राउंड दोहराए।',
      one: 'बेहतरीन गूँज! आपने $score राउंड दोहराया।',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning => 'सुप्रभात! तालाब अभी-अभी जाग रहा है।';

  @override
  String get grovePipGreetAfternoon => 'नमस्ते। आज घास गुनगुनी है।';

  @override
  String get grovePipGreetEvening => 'शुभ संध्या। बगिया अब कितनी शांत है।';

  @override
  String grovePipGreetName(String name) {
    return 'नमस्ते, $name। अच्छा लगा कि आप आए।';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इनाम वाले खेल बाकी हैं। $game?',
      one: '$count इनाम वाला खेल बाकी है। $game?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अब तक $count चमकियाँ जमा हुईं। धीरे-धीरे बढ़ती हैं।',
      one: 'अब तक $count चमकी जमा हुई। धीरे-धीरे बढ़ती है।',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone =>
      'अभी कोई चमकी नहीं। इनाम वाले खेलों से कुछ मिलेंगी।';

  @override
  String get grovePipIdleFireflies => 'आज रात जुगनू निकले हैं।';

  @override
  String get grovePipIdlePollen => 'देखो, पराग नाच रहा है।';

  @override
  String get grovePipIdleHere => 'मुझे यहाँ अच्छा लगता है।';

  @override
  String get grovePipIdlePond => 'तालाब कितना शांत है। अच्छा है न?';

  @override
  String get grovePipIdleTree => 'हवा चलने पर पुराना पेड़ गुनगुनाता है।';

  @override
  String get grovePipTickles => 'गुदगुदी होती है!';

  @override
  String get grovePipWake => 'ओह! बस ज़रा आँखें आराम कर रही थीं।';

  @override
  String grovePipLabel(String name) {
    return '$name। बात करने के लिए टैप करें, $name का कार्ड देखने के लिए देर तक दबाएँ';
  }

  @override
  String grovePipPetAction(String name) {
    return '$name को सहलाएँ';
  }

  @override
  String grovePipCardForm(String form) {
    return 'रूप: $form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '$total में से $count बढ़त के निशान';
  }

  @override
  String get grovePipCardWearingNone =>
      'अभी कुछ नहीं। दुकान में कुछ चीज़ें हैं।';

  @override
  String grovePipRenameTitle(String name) {
    return '$name का नाम बदलें';
  }

  @override
  String get foodCategoryBreakfast => 'नाश्ता';

  @override
  String get foodCategoryBreadsRice => 'रोटी और चावल';

  @override
  String get foodCategoryDals => 'दालें';

  @override
  String get foodCategoryCurries => 'सब्ज़ी और करी';

  @override
  String get foodCategorySouthIndian => 'साउथ इंडियन';

  @override
  String get foodCategorySnacks => 'स्नैक्स';

  @override
  String get foodCategorySweets => 'मिठाई';

  @override
  String get foodCategoryDrinks => 'ड्रिंक्स';

  @override
  String get foodCategoryFruitsVeg => 'फल और सब्ज़ियाँ';

  @override
  String get foodCategoryProtein => 'दूध-दही, अंडे और मेवे';

  @override
  String get foodCategoryGlobal => 'रोज़मर्रा और विदेशी';

  @override
  String get foodCategoryMine => 'मेरा खाना';

  @override
  String get foodFilterAll => 'सभी';

  @override
  String get foodFilterMine => 'मेरे खाने';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'छोटे',
      one: 'छोटा',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मध्यम',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बड़े',
      one: 'बड़ा',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पीस',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कटोरी',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बाउल',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'प्लेट',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कप',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'गिलास',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बड़े चम्मच',
      one: 'बड़ा चम्मच',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'छोटे चम्मच',
      one: 'छोटा चम्मच',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'स्लाइस',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'स्कूप',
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
    return '$value g प्रोटीन';
  }

  @override
  String foodFibreAmount(String value) {
    return '$value g फ़ाइबर';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · $protein g प्रोटीन · $fibre g फ़ाइबर';
  }

  @override
  String foodPer100g(String values) {
    return 'प्रति 100 g: $values';
  }

  @override
  String foodPer100ml(String values) {
    return 'प्रति 100 ml: $values';
  }

  @override
  String get foodFibre => 'फ़ाइबर';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · आज';
  }

  @override
  String get foodChangeMeal => 'खाने का समय बदलें';

  @override
  String get foodQuickAdd => 'झटपट जोड़ें';

  @override
  String get foodSearchHint => 'खाना खोजें: पोहा, दाल, चावल…';

  @override
  String get foodSearchClear => 'खोज साफ़ करें';

  @override
  String get foodMyMeals => 'सेव की गई प्लेटें';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चीज़ें · $kcal kcal',
      one: '1 चीज़ · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'सब जोड़ें';

  @override
  String foodAddAllOf(String name) {
    return 'प्लेट में सब जोड़ें: $name';
  }

  @override
  String foodOptionsFor(String name) {
    return 'विकल्प: $name';
  }

  @override
  String get foodDeleteSavedMeal => 'सेव की गई प्लेट हटाएँ';

  @override
  String foodDeleted(String name) {
    return '$name हटाया गया';
  }

  @override
  String get foodSavePlateTitle => 'प्लेट सेव करें';

  @override
  String get foodSavePlateBody => 'एक टैप में दोबारा दर्ज करें';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'खाने की सूची · $countString',
      one: 'खाने की सूची · 1',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नतीजे',
      one: '1 नतीजा',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return '$name जोड़ें';
  }

  @override
  String foodAdded(String name) {
    return '$name जोड़ा गया';
  }

  @override
  String get foodYours => 'आपका';

  @override
  String get foodCantFind => 'नहीं मिला?';

  @override
  String get foodCreateFood => 'अपना खाना जोड़ें';

  @override
  String foodNoMatches(String query) {
    return '“$query” के लिए कुछ नहीं मिला';
  }

  @override
  String get foodNoMatchesBody =>
      'एक बार जोड़ लें, अगली बार यह यहीं मिलेगा। या आँकड़े डालकर झटपट जोड़ें।';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'प्लेट · $count चीज़ें',
      one: 'प्लेट · 1 चीज़',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => 'देखें';

  @override
  String get foodDiscardTitle => 'प्लेट खाली करें?';

  @override
  String get foodDiscardBody => 'इस पर रखा खाना दर्ज नहीं होगा।';

  @override
  String get foodDiscard => 'खाली करें';

  @override
  String get foodLoading => 'खाने की सूची लोड हो रही है';

  @override
  String get foodSize => 'साइज़';

  @override
  String get foodMeasure => 'माप';

  @override
  String get foodGramsChip => 'ग्राम';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => 'कुल वज़न';

  @override
  String get foodAddToPlate => 'प्लेट में जोड़ें';

  @override
  String get foodLogJustThis => 'सिर्फ़ यही दर्ज करें';

  @override
  String get foodUpdate => 'अपडेट करें';

  @override
  String get foodRemove => 'प्लेट से हटाएँ';

  @override
  String get foodEditFood => 'खाना एडिट करें';

  @override
  String get foodYourPlate => 'आपकी प्लेट';

  @override
  String get foodBackToSearch => 'खोज पर लौटें';

  @override
  String foodChangeAmountOf(String name) {
    return 'मात्रा बदलें: $name';
  }

  @override
  String foodRemoveItem(String name) {
    return '$name हटाएँ';
  }

  @override
  String get foodAddMore => 'और खाना जोड़ें';

  @override
  String get foodPlateEmpty => 'आपकी प्लेट खाली है।';

  @override
  String get foodOnThisPlate => 'kcal इस प्लेट में';

  @override
  String get foodAfterThisMeal => 'इस खाने के बाद';

  @override
  String get foodEstimates => 'आँकड़े अनुमानित हैं';

  @override
  String get foodSaveAsMeal => 'यह प्लेट सेव करें';

  @override
  String get foodSaveAsMealBody => 'एक टैप में यह प्लेट दोबारा दर्ज करें';

  @override
  String get foodMealName => 'प्लेट का नाम';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'मेरा नाश्ता',
      'lunch': 'मेरा दोपहर का खाना',
      'dinner': 'मेरा रात का खाना',
      'other': 'मेरा स्नैक',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return 'खाना दर्ज करें · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal दर्ज हुआ · $kcal kcal';
  }

  @override
  String foodMealSaved(String name) {
    return '“$name” नाम से सेव किया गया';
  }

  @override
  String get foodQuickAddBody => 'पैकेट के लेबल या मेन्यू से आँकड़े भरें।';

  @override
  String get foodKcalLabel => 'कैलोरी (kcal)';

  @override
  String get foodKcalRequired => 'कैलोरी डालें';

  @override
  String get foodFibreGrams => 'फ़ाइबर (g)';

  @override
  String foodValueTooHigh(String max) {
    return 'ज़्यादा से ज़्यादा $max';
  }

  @override
  String get foodEditorPer100 => 'प्रति 100 g के आँकड़े';

  @override
  String get foodEditorPer100Hint =>
      'इन्हें पैकेट या रेसिपी से लें। आप इन्हें बाद में बदल सकते हैं।';

  @override
  String get foodPieceWeight => 'एक पीस का वज़न (वैकल्पिक)';

  @override
  String get foodPieceWeightHelp =>
      'इससे आप इसे पीस के हिसाब से दर्ज कर पाएँगे।';

  @override
  String get foodSaveFood => 'खाना सेव करें';

  @override
  String get foodNotFound => 'यह खाना अब मौजूद नहीं है।';

  @override
  String foodEditItem(String name) {
    return '$name एडिट करें';
  }

  @override
  String foodMoveTo(String meal) {
    return 'ले जाएँ: $meal';
  }

  @override
  String get foodDeleteMeal => 'खाना हटाएँ';

  @override
  String get healthDailyFibre => 'रोज़ का फ़ाइबर';

  @override
  String get foodEnterNumber => 'कोई संख्या डालें';

  @override
  String get notifyChannelMealsName => 'खाने के रिमाइंडर';

  @override
  String get notifyChannelMealsDescription =>
      'खाने के समय हल्का-सा रिमाइंडर, जब प्लान किया खाना अभी दर्ज न हुआ हो';

  @override
  String get mealReminderTitleBreakfast => 'नाश्ते का समय';

  @override
  String get mealReminderTitleLunch => 'दोपहर के खाने का समय';

  @override
  String get mealReminderTitleDinner => 'रात के खाने का समय';

  @override
  String get mealReminderTitleSnack => 'स्नैक का समय';

  @override
  String mealReminderBody(String foods) {
    return 'प्लान में: $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal दर्ज हुआ · $kcal kcal';
  }

  @override
  String get dietVeg => 'शाकाहारी';

  @override
  String get dietEgg => 'इसमें अंडा है';

  @override
  String get dietNonVeg => 'मांसाहारी';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपके खान-पान के हिसाब से $countString छिपे हैं',
      one: 'आपके खान-पान के हिसाब से 1 छिपा है',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'सब दिखाएँ';

  @override
  String get dietShowingAll => 'सारे खाने दिख रहे हैं';

  @override
  String get dietHideAgain => 'फिर छिपाएँ';

  @override
  String get dietNoMatchesTitle => 'यहाँ कुछ भी आपके खान-पान से मेल नहीं खाता';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '“$query” के लिए $countString खाने मिले, पर वे आपके खान-पान में नहीं आते।',
      one: '“$query” के लिए 1 खाना मिला, पर वह आपके खान-पान में नहीं आता।',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'नाश्ता प्लान करें',
      'lunch': 'दोपहर का खाना प्लान करें',
      'dinner': 'रात का खाना प्लान करें',
      'other': 'स्नैक प्लान करें',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'पूरे दिन का प्लान';

  @override
  String get foodPlanRepeat => 'कब के लिए प्लान करें';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return 'हर $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return 'सिर्फ़ $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return 'प्लान में सेव करें · $kcal kcal';
  }

  @override
  String get foodPlanTooBig =>
      'प्लान करने के लिए यह प्लेट बहुत बड़ी है। कुछ चीज़ें हटा दें।';

  @override
  String get foodPlanPastDay => 'बीते दिन बदले नहीं जा सकते।';

  @override
  String get foodPlanDiscardTitle => 'ये बदलाव छोड़ दें?';

  @override
  String get foodPlanDiscardBody => 'प्लान पहले जैसा ही रहेगा।';

  @override
  String get planTitle => 'खाने का प्लान';

  @override
  String planWeekLabel(int week, String range) {
    return 'हफ़्ता $week · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => 'पिछला हफ़्ता';

  @override
  String get planNextWeek => 'अगला हफ़्ता';

  @override
  String get planMoreOptions => 'और विकल्प';

  @override
  String get planCopyDay => 'दिन कॉपी करें';

  @override
  String get planTemplates => 'टेम्पलेट';

  @override
  String get planClearDay => 'दिन खाली करें';

  @override
  String get planUseWeekly => 'हफ़्ते के प्लान पर लौटें';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget kcal · $fibre / $fibreTarget g फ़ाइबर';
  }

  @override
  String get planChangedToday => 'आज के लिए बदला';

  @override
  String get planChangedThisDay => 'इस दिन के लिए बदला';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'नाश्ता प्लान करें',
      'lunch': 'दोपहर का खाना प्लान करें',
      'dinner': 'रात का खाना प्लान करें',
      'other': 'स्नैक प्लान करें',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => 'कोई प्लान नहीं';

  @override
  String get planCopyToDays => 'दूसरे दिनों में कॉपी करें';

  @override
  String get planClearThisDay => 'सिर्फ़ इस दिन से हटाएँ';

  @override
  String planClearEveryWeek(String weekday) {
    return 'हर $weekday से हटाएँ';
  }

  @override
  String planMealCleared(String meal) {
    return '$meal हटाया गया';
  }

  @override
  String planDayCleared(String day) {
    return '$day का प्लान खाली किया गया';
  }

  @override
  String planBackToWeekly(String day) {
    return '$day फिर से हफ़्ते के प्लान पर लौट आया';
  }

  @override
  String get planRepeatsNote =>
      'आपका प्लान हर हफ़्ते दोहराया जाता है। बदलने के लिए किसी खाने पर टैप करें।';

  @override
  String planItemCounted(String qty, String food) {
    return '$qty $food';
  }

  @override
  String get planEmptyTitle => 'अपना खाना एक बार प्लान करें';

  @override
  String get planEmptyBody =>
      'प्लान हर हफ़्ते दोहराया जाता है, और किसी भी दिन को अलग से बदला जा सकता है।';

  @override
  String get planEmptyStart => 'आज का खाना प्लान करें';

  @override
  String get planEmptyTemplate => 'किसी टेम्पलेट से शुरू करें';

  @override
  String get planEmptyMyMeals =>
      'प्लान करते समय आप अपनी सेव की गई प्लेटें भी चुन सकते हैं।';

  @override
  String planClearDayTitle(String day) {
    return '$day का प्लान खाली करें?';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'सिर्फ़ यह तारीख़ खाली करें, या हफ़्ते के प्लान में हर $weekday?';
  }

  @override
  String get planClearOnlyThisDate => 'सिर्फ़ यह तारीख़';

  @override
  String planCopyDayTitle(String day) {
    return '$day का प्लान कॉपी करें';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '$day का नाश्ता कॉपी करें',
      'lunch': '$day का दोपहर का खाना कॉपी करें',
      'dinner': '$day का रात का खाना कॉपी करें',
      'other': '$day का स्नैक कॉपी करें',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'किन दिनों में';

  @override
  String get planCopyRepeat => 'दोहराएँ';

  @override
  String get planCopyEveryWeek => 'हर हफ़्ते';

  @override
  String get planCopyOnlyDates => 'सिर्फ़ इन तारीख़ों पर';

  @override
  String get planCopyReplaces => 'इससे उन दिनों का मौजूदा प्लान बदल जाएगा।';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों में कॉपी करें',
      one: '1 दिन में कॉपी करें',
      zero: 'कॉपी करें',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों में कॉपी हो गया',
      one: '1 दिन में कॉपी हो गया',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'इस दिन अभी कुछ प्लान नहीं है।';

  @override
  String planDayPast(String day) {
    return '$day, बीत चुका';
  }

  @override
  String get planTemplatesEmpty =>
      'पसंद का हफ़्ता सेव करें, फिर कभी भी दोबारा लागू करें।';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खाने',
      one: '1 खाना',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => 'लागू करें';

  @override
  String get planTemplateRename => 'नाम बदलें';

  @override
  String get planTemplateSaveWeek => 'इस हफ़्ते को टेम्पलेट बनाएँ';

  @override
  String planTemplateDefaultName(String date) {
    return '$date का हफ़्ता';
  }

  @override
  String get planTemplateName => 'टेम्पलेट का नाम';

  @override
  String get planTemplateNameRequired => 'इसे एक नाम दें';

  @override
  String planTemplateLimit(int count) {
    return 'आप ज़्यादा से ज़्यादा $count टेम्पलेट रख सकते हैं। नया सेव करने के लिए कोई एक हटा दें।';
  }

  @override
  String get planTemplateEmptyWeek =>
      'सेव करने के लिए इस हफ़्ते कुछ खाना प्लान करें।';

  @override
  String planTemplateApplyTitle(String name) {
    return '“$name” लागू करें?';
  }

  @override
  String get planTemplateApplyBody =>
      'यह आपके हफ़्ते के प्लान की जगह ले लेगा। बीते दिन पहले जैसे ही रहेंगे।';

  @override
  String get planTemplateResetChanged => 'बदले हुए दिन भी रीसेट करें';

  @override
  String planTemplateApplied(String name) {
    return '“$name” लागू किया गया';
  }

  @override
  String planTemplateDeleted(String name) {
    return '“$name” हटाया गया';
  }

  @override
  String get planPlannedTag => 'प्लान में';

  @override
  String get planAteThis => 'यही खाया';

  @override
  String get planChange => 'बदलें';

  @override
  String planLogMeal(String meal) {
    return 'प्लान के हिसाब से दर्ज करें: $meal';
  }

  @override
  String get planInvite => 'एक बार खाना प्लान करें, हर हफ़्ते वही चलेगा';

  @override
  String get planInviteAction => 'खाने का प्लान खोलें';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return 'प्लान के हिसाब से खाएँ · $total में से $done';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return 'अगला $meal: $foods';
  }

  @override
  String get todayQuestPlanDone => 'प्लान किया सारा खाना दर्ज हो गया';

  @override
  String todayQuestPlanLog(String meal) {
    return 'प्लान के हिसाब से दर्ज करें: $meal';
  }

  @override
  String get groceryTitle => 'राशन की लिस्ट';

  @override
  String get groceryThisWeek => 'इस हफ़्ते';

  @override
  String get groceryNextWeek => 'अगले हफ़्ते';

  @override
  String get groceryToBuy => 'खरीदना है';

  @override
  String get groceryToCook => 'पकाना है';

  @override
  String get groceryMine => 'मेरी चीज़ें';

  @override
  String groceryTicked(int done, int total) {
    return '$total में से $done पर टिक';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार',
      one: '1 बार',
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
  String get groceryAddHint => 'कोई चीज़ जोड़ें';

  @override
  String get groceryAmountHint => 'मात्रा';

  @override
  String get groceryAdd => 'लिस्ट में जोड़ें';

  @override
  String groceryRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String get groceryEmpty => 'इस हफ़्ते के लिए अभी कुछ प्लान नहीं है।';

  @override
  String groceryNoteToday(String sunday) {
    return 'आपके खाने के प्लान से, आज से $sunday तक। मात्रा थोड़ी बढ़ाकर लिखी गई है।';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return 'आपके खाने के प्लान से, $monday से $sunday तक। मात्रा थोड़ी बढ़ाकर लिखी गई है।';
  }

  @override
  String get groceryCopy => 'कॉपी करें';

  @override
  String get groceryCopied => 'राशन की लिस्ट कॉपी हो गई';

  @override
  String get groceryLoading => 'आपकी लिस्ट तैयार हो रही है';

  @override
  String get healthDietTitle => 'खान-पान';

  @override
  String get healthDietEverything => 'सब कुछ';

  @override
  String get healthDietEgg => 'शाकाहारी + अंडा';

  @override
  String get healthDietVeg => 'शाकाहारी';

  @override
  String get healthDietNote =>
      'जो खाने आपके खान-पान से मेल नहीं खाते, वे खाने की सूची में नहीं दिखते। खोजते समय आप फिर भी सब दिखा सकते हैं।';

  @override
  String get healthDietAppliesNow => 'तुरंत लागू होता है';

  @override
  String get healthReminderTitle => 'खाने के रिमाइंडर';

  @override
  String get healthReminderSwitch => 'खाने के समय याद दिलाएँ';

  @override
  String get healthReminderNote =>
      'सिर्फ़ तब, जब वह खाना प्लान में हो और अभी दर्ज न हुआ हो।';

  @override
  String get healthReminderOff => 'बंद';

  @override
  String healthReminderTimeFor(String meal) {
    return 'रिमाइंडर का समय: $meal';
  }

  @override
  String healthReminderFor(String meal) {
    return 'रिमाइंडर: $meal';
  }

  @override
  String get healthSettingsTitle => 'सेहत की सेटिंग्स';
}
