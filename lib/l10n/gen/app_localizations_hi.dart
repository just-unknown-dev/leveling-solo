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
  String get commonDone => 'हो गया';

  @override
  String get commonClose => 'बंद करें';

  @override
  String get commonRetry => 'फिर से कोशिश करें';

  @override
  String get commonConfirm => 'कन्फ़र्म करें';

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
  String get dashboardFocusLanesTitle => 'फ़ोकस क्षेत्र';

  @override
  String get dashboardFocusLanesSubtitle =>
      'वह क्षेत्र चुनें जिस पर आज ध्यान देना है, और बाकी को भी साथ-साथ आगे बढ़ाते रहें।';

  @override
  String dashboardWelcomeBack(String name) {
    return 'फिर से स्वागत है, $name';
  }

  @override
  String get dashboardDefaultName => 'हीरो';

  @override
  String get dashboardHeaderTagline =>
      'हर क्षेत्र में रफ़्तार पकड़ने के लिए एक सरल वर्कस्पेस।';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name, आप लेवल $nextLevel से बस $xpLeft XP दूर हैं। किसी भी क्षेत्र में एक अच्छी कोशिश आपको अभी वहाँ पहुँचा देगी।';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return 'सभी क्षेत्र हरे निशान पर हैं, $name। लेवल $level पूरी तरह चालू — अगले माइलस्टोन तक $xpLeft XP बाकी। इस बढ़त से और गहराई में उतरें।';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return 'आदतें पूरी, $name। $kcalLeft kcal और दर्ज करते ही सेहत क्षेत्र पूरा — लेवल $level पर अभी $xpLeft XP आपका इंतज़ार कर रहे हैं।';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return 'आदतें पक्की, $name। फ़ाइनेंस क्षेत्र को प्लस में लाएँ और XP आपका — लेवल $nextLevel तक $xpLeft XP बाकी।';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return 'आदतें पूरी, $name। चौथे क्षेत्र को आगे बढ़ाने के लिए एक कस्टम क्वेस्ट शुरू करें और $xpLeft XP की चढ़ाई तेज़ करें।';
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
      other: '$remaining आदतें बाकी',
      one: '$remaining आदत बाकी',
    );
    return '$_temp0, $name। लेवल $level से अगले लेवल तक $xpLeft XP — बची आदतें पूरी करें और इसी रफ़्तार से बाकी क्षेत्रों को भी आगे बढ़ने दें।';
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
      other: '$remaining आदतें अभी बाकी हैं',
      one: '$remaining आदत अभी बाकी है',
    );
    return '$name, आज $_temp0। लेवल $level पर हर नियमित कोशिश XP काउंटर बढ़ाती है — $xpLeft XP और।';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return '$name, इस महीने को फिर से पटरी पर लाएँ — अभी सबसे साफ़ जीत फ़ाइनेंस का घाटा पाटने में है। लेवल $nextLevel तक $xpLeft XP, और ट्रेंड प्लस में आते ही इस क्षेत्र के आँकड़े तेज़ी से बढ़ेंगे।';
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
      other: '$count माइलस्टोन पूरे',
      one: '$count माइलस्टोन पूरा',
    );
    return '$_temp0, $name। आदतों के साथ-साथ क्वेस्ट की कड़ी भी आगे बढ़ाते रहें — लेवल $level पर $xpLeft XP बाकी।';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name, आप लेवल $level पर हैं। अगले लेवल तक $xpLeft XP — आज हर क्षेत्र में सधे हुए काम का दिन है। एक-एक करके आगे बढ़ें।';
  }

  @override
  String get dashboardSnapshotTitle => 'झलक';

  @override
  String get dashboardSnapshotSubtitle =>
      'अभी आगे बढ़ रहे क्षेत्रों पर एक नज़र।';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return 'आज $completed/$total पूरी';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal दर्ज';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return 'इस महीने नेट $amount';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests सक्रिय क्वेस्ट',
      one: '$quests सक्रिय क्वेस्ट',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '$milestones माइलस्टोन पूरे',
      one: '$milestones माइलस्टोन पूरा',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return 'नेट $amount';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्वेस्ट सक्रिय',
      one: '$count क्वेस्ट सक्रिय',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => 'सभी आदतें पूरी';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return 'पूरा करें: $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return 'आज $completed/$total पूरी';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count आदतें बाकी',
      one: 'आज $count आदत बाकी',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => 'कल की आदतों की योजना बनाएँ';

  @override
  String get dashboardTaskCompleteRemainingHabits => 'बाकी सभी आदतें पूरी करें';

  @override
  String get dashboardTaskCalorieTargetReached => 'कैलोरी लक्ष्य पूरा';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'लगभग $kcal kcal और दर्ज करें';
  }

  @override
  String get dashboardTaskNoFoodYet => 'आज अभी तक कोई खाना दर्ज नहीं';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज खाने की $count एंट्री',
      one: 'आज खाने की $count एंट्री',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity => 'आज की पहली एक्टिविटी दर्ज करें';

  @override
  String dashboardTaskActivityStreak(int count) {
    return 'एक्टिविटी स्ट्रीक: आज $count दर्ज';
  }

  @override
  String get dashboardTaskMovementSubtitle =>
      'एक्टिविटी दर्ज करते रहने से सेहत का XP बढ़ता रहता है';

  @override
  String get dashboardTaskLogFirstTransaction => 'आज का पहला लेन-देन दर्ज करें';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज: $count लेन-देन दर्ज',
      one: 'आज: $count लेन-देन दर्ज',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle =>
      'रोज़ दर्ज करने से आपका बजट सटीक रहता है';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get dashboardTaskStayInSurplus => 'इस महीने प्लस में बने रहें';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return 'बराबरी पर आने के लिए $amount की भरपाई करें';
  }

  @override
  String get dashboardTaskCreateQuest => 'आज के लिए एक क्वेस्ट बनाएँ';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return 'आगे बढ़ाएँ: $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय क्वेस्ट',
      one: '$count सक्रिय क्वेस्ट',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone =>
      'एक बाकी माइलस्टोन पूरा करें';

  @override
  String get dashboardTaskAllMilestonesComplete => 'सभी माइलस्टोन पूरे';

  @override
  String get dashboardTaskAddMilestones => 'अपनी क्वेस्ट में माइलस्टोन जोड़ें';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कुल $count माइलस्टोन पूरे',
      one: 'कुल $count माइलस्टोन पूरा',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total टास्क पूरे',
      one: '$completed/$total टास्क पूरा',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'क्षेत्र खोलें';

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
  String get financeTitle => 'फ़ाइनेंस';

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
  String financeAlertLockedCategory(String category, int level) {
    return '$category का खर्च लेवल $level का हिस्सा है — इससे इस लेवल के लक्ष्य धीमे पड़ सकते हैं।';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'पैसों का सफ़र · लेवल $level';
  }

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
  String financeCreditStatus(String status) {
    return 'क्रेडिट — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return 'डेबिट — $status';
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
  String financeSummaryTitle(String month) {
    return '$month · बचा हुआ';
  }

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
  String get financeDeleteTransactionTitle => 'लेन-देन हटाएँ?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount। इससे मिला XP भी हट जाएगा।';
  }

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
  String financeCategoryLockedTooltip(int level) {
    return 'लेवल $level का हिस्सा';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category लेवल $level की कैटेगरी है';
  }

  @override
  String get financeCapReachedTitle => 'मासिक सीमा पूरी';

  @override
  String financeLockedCategoryBody(int level) {
    return 'लेवल $level पर ध्यान ज़रूरी खर्चों पर है। इसे दर्ज करना ठीक है — बस यह इस लेवल के लक्ष्यों के ख़िलाफ़ गिना जाएगा।';
  }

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
  String get financeOnboardingLabel => 'फ़ाइनेंस सेटअप';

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
  String get habitsTodaysMomentum => 'आज की रफ़्तार';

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
  String get habitsCompleteForToday => 'आज के लिए पूरा करें';

  @override
  String get habitsCompletedToday => 'आज पूरा हुआ ✓';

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
    return 'Lv$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन की स्ट्रीक',
      one: '$count दिन की स्ट्रीक',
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
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · आराम का दिन';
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
  String get healthDailyTargets => 'रोज़ के लक्ष्य';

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
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · ${protein}g प्रोटीन';
  }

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
  String get healthFoodFromLibrary => 'लाइब्रेरी से';

  @override
  String get healthFoodManual => 'मैन्युअल';

  @override
  String get healthMeal => 'भोजन';

  @override
  String get healthAddToLog => 'लॉग में जोड़ें';

  @override
  String get healthSearchFoods => 'खाना खोजें';

  @override
  String get healthRegionAll => 'सभी';

  @override
  String get healthFoodNoMatches =>
      'कुछ नहीं मिला। अपना आइटम जोड़ने के लिए मैन्युअल पर जाएँ।';

  @override
  String get healthFoodPickRequired => 'कोई खाना चुनें या मैन्युअल एंट्री करें';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · ${protein}g प्रोटीन · $serving';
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
  String get healthRegionGlobal => 'ग्लोबल';

  @override
  String get healthRegionSouthAsian => 'दक्षिण एशियाई';

  @override
  String get healthRegionEastAsian => 'पूर्वी एशियाई';

  @override
  String get healthRegionMediterranean => 'मेडिटेरेनियन';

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
  String get categoryFinances => 'फ़ाइनेंस';

  @override
  String get categoryHealth => 'सेहत';

  @override
  String get categoryHabits => 'आदतें';

  @override
  String get categoryCustom => 'कस्टम';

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
  String get sharedBackToDashboard => 'डैशबोर्ड पर लौटें';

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
  String sharedLevelUpBanner(int level) {
    return 'लेवल अप! आप लेवल $level पर पहुँच गए।';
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
  String get profileGuest => 'गेस्ट';

  @override
  String get profileXpByCategory => 'कैटेगरी के हिसाब से XP';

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
  String get questsScreenTitle => 'कस्टम';

  @override
  String get questsEmptyHint =>
      'अभी तक कोई कस्टम क्वेस्ट नहीं। XP कमाना शुरू करने के लिए एक बनाएँ।';

  @override
  String get questsArchivedHeader => 'आर्काइव';

  @override
  String get questsNewQuestButton => 'नई क्वेस्ट';

  @override
  String get questsSummaryTitle => 'अपनी क्वेस्टलाइन खुद बनाएँ';

  @override
  String get questsSummaryBody =>
      'एक निजी लक्ष्य बनाएँ, हर लेवल को माइलस्टोन में बाँटें, और उन्हें पूरा करके लेवल अप करें। पाँच लेवल पूरे होने पर क्वेस्ट पूरी होती है।';

  @override
  String get questsActiveQuestsStat => 'सक्रिय क्वेस्ट';

  @override
  String get questsCompletedMilestonesStat => 'पूरे माइलस्टोन';

  @override
  String questsCardStatusCompleted(int level) {
    return 'पूरी · लेवल $level';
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
      other: '$completed/$total माइलस्टोन',
      one: '$completed/$total माइलस्टोन',
    );
    return 'लेवल $level/$maxLevel · $_temp0';
  }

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
  String get questsNoMilestonesHint =>
      'इस लेवल के लिए अभी कोई माइलस्टोन नहीं। ऊपर एक जोड़ें।';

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
  String get questsRestoreQuestButton => 'क्वेस्ट वापस लाएँ';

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
  String get questsOptionalHint => 'वैकल्पिक';

  @override
  String get questsSaveChangesButton => 'बदलाव सेव करें';

  @override
  String get questsCreateQuestButton => 'क्वेस्ट बनाएँ';
}
