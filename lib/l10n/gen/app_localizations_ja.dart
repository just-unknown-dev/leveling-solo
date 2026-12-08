// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonDelete => '削除';

  @override
  String get commonSave => '保存';

  @override
  String get commonEdit => '編集';

  @override
  String get commonAdd => '追加';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonNotNow => '後で';

  @override
  String get commonAllow => '許可';

  @override
  String get commonToday => '今日';

  @override
  String get commonYesterday => '昨日';

  @override
  String commonLevel(int level) {
    return 'レベル$level';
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
    return '$count分';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => '問題が発生しました。もう一度お試しください。';

  @override
  String get financeKindIncome => '収入';

  @override
  String get financeKindExpense => '支出';

  @override
  String get financeKindTransfer => '貯蓄';

  @override
  String get financeCategorySalary => '給与';

  @override
  String get financeCategoryBusiness => '事業';

  @override
  String get financeCategoryInvestment => '投資';

  @override
  String get financeCategoryGift => 'ギフト';

  @override
  String get financeCategoryFood => '食費';

  @override
  String get financeCategoryHousing => '住居';

  @override
  String get financeCategoryTransport => '交通';

  @override
  String get financeCategoryBills => '光熱・通信費';

  @override
  String get financeCategoryShopping => '買い物';

  @override
  String get financeCategoryHealth => '医療';

  @override
  String get financeCategoryFun => '娯楽';

  @override
  String get financeCategoryEducation => '教育';

  @override
  String get financeCategoryOther => 'その他';

  @override
  String get financeCategorySavings => '貯蓄・投資';

  @override
  String get financeSettingsTitle => '予算と通貨';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$categoryが上限を超えています（$spent / $cap）。';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$categoryが上限に近づいています（$spent / $cap）。';
  }

  @override
  String get financeAlertSpendingAboveIncome => '今月は収入より支出が多くなっています。';

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '月$days日以上お金を記録する',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return '収入の$percent%以上を使わずに残す';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return '毎月$amount以上を貯める';
  }

  @override
  String get financeCriteriaCaps => 'すべてのカテゴリの上限内に収める';

  @override
  String get financeCriteriaTransfer => '貯蓄や投資にお金を回す';

  @override
  String get financeCriteriaPassiveIncome => '投資収入で生活必需費の1か月分をまかなう';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'レベル$levelの条件：$monthsか月連続で以下を達成',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return '最初の1か月まるごとが対象です — $monthになると判定されます。';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count/$totalか月連続で条件を達成（最終判定：$date）。',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return 'マネーレベルアップ！レベル$levelになりました。';
  }

  @override
  String financeClaimLevel(int level) {
    return 'レベル$levelを獲得';
  }

  @override
  String get financeBreakdownTitle => 'お金の使い道';

  @override
  String get financeAllTags => 'すべてのタグ';

  @override
  String get financeNoSpendingThisMonth => '今月の支出はまだ記録されていません。';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount（$percent%）';
  }

  @override
  String get financeTopSpendingTags => '支出の多いタグ';

  @override
  String get financeIncomeVsSpending => '収入と支出';

  @override
  String get financePreviousMonth => '前の月';

  @override
  String get financeNextMonth => '次の月';

  @override
  String get financeStatIncome => '収入';

  @override
  String get financeStatSpent => '支出';

  @override
  String get financeStatSaved => '貯蓄・投資';

  @override
  String get financeSpendingBudget => '支出予算';

  @override
  String get financeSavingsGoal => '貯蓄目標';

  @override
  String get financeBackToThisMonth => '今月に戻る';

  @override
  String get financeNoTransactions => '取引はまだ記録されていません。';

  @override
  String financeNoTransactionsForTag(String tag) {
    return 'タグ「$tag」の取引は見つかりませんでした。';
  }

  @override
  String get financeCurrencyDetectFailed =>
      'この端末の地域から通貨を判定できませんでした。以下から選んでください。';

  @override
  String financeCurrencySetFromRegion(String code) {
    return '端末の地域に基づいて、通貨を$codeに設定しました。';
  }

  @override
  String get financeMonthlySpendingBudget => '毎月の支出予算';

  @override
  String get financeMonthlySavingsGoal => '毎月の貯蓄目標';

  @override
  String get financeSavingsAboveBudgetWarning =>
      '貯蓄目標が支出予算を上回っています — 両方を見直してください。';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return '通貨 · $code（$symbol）';
  }

  @override
  String get financeCurrencyChangeNote =>
      '変わるのは目標の通貨表示だけです — 過去の取引は記録したときの通貨のままです。';

  @override
  String get financeUseDeviceRegion => '端末の地域を使う';

  @override
  String get financeAddTransactionTitle => '取引を追加';

  @override
  String get financeTransferExplainer =>
      '貯金・預金・投資に回したお金です。支出ではなく、手元に残したお金としてカウントされます。';

  @override
  String get financeAmountLabel => '金額';

  @override
  String get financeAmountWholeError => '整数で入力してください';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: '小数点以下$digits桁までで入力してください',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => '0より大きい金額を入力してください';

  @override
  String get financeCategoryLabel => 'カテゴリ';

  @override
  String get financeSubcategoryLabel => 'サブカテゴリ';

  @override
  String get financePopularTags => 'よく使うタグ';

  @override
  String get financeCustomTagLabel => 'カスタムタグ';

  @override
  String get financeCustomTagHint => '例：チームランチ';

  @override
  String get financeNoteLabel => 'メモ（任意）';

  @override
  String get financeNoteHint => '例：チームでランチ';

  @override
  String get financeAddIncome => '収入を追加';

  @override
  String get financeAddExpense => '支出を追加';

  @override
  String get financeAddSavings => '貯蓄を追加';

  @override
  String get financeCapReachedTitle => '月の上限に達しました';

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return 'レベル$levelでの$categoryの月の上限は$capで、この記録で上限を超えます。上限内に収めることは、次のレベルを獲得する条件のひとつです。';
  }

  @override
  String get financeCapReview => '見直す';

  @override
  String get financeCapLogAnyway => 'このまま記録';

  @override
  String get financeEnterValidAmount => '有効な金額を入力してください';

  @override
  String get financeOnboardingHeadline => '60秒で基準を設定しましょう';

  @override
  String get financeOnboardingIntro =>
      '開始レベルは、月収（60%）と銀行残高（40%）をもとに、お住まいの地域の物価を考慮して決まります。決まるのはスタート地点だけ — その後のレベルはすべて、記録した月の実績で獲得します。';

  @override
  String get financeOnboardingCurrencyChanged =>
      '通貨が変更されました。おすすめの開始レベルを更新するため、収入と残高をもう一度入力してください。';

  @override
  String get financeChooseCurrency => '通貨を選択';

  @override
  String get financeMonthlyIncome => '月収';

  @override
  String get financeMonthlyIncomeHint => '例：300,000';

  @override
  String get financeBankBalance => '現在の銀行残高';

  @override
  String get financeBankBalanceHint => '例：1,200,000';

  @override
  String get financeOnboardingStart => 'マネーの旅を始める';

  @override
  String get financeOnboardingSkip => '今はスキップ（レベル1から開始）';

  @override
  String get financeOnboardingNextLevelsNote =>
      '次のレベルは、記録した月の実績で獲得します：記録の継続、貯蓄率、上限内での支出。';

  @override
  String get habitsScreenTitle => '習慣';

  @override
  String get habitsNewHabitButton => '新しい習慣';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '今日予定の習慣$total個中$done個を完了',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle => '失敗しようがないほど簡単な習慣をひとつ始めましょう';

  @override
  String get habitsEmptyBody => '2分未満でできる大きさにしましょう。強度より継続が大切です。';

  @override
  String get habitsDetailTitle => '習慣';

  @override
  String get habitsNotFound => '習慣が見つかりません';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return 'レベル$level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': '現在の連続記録（週）',
      'other': '現在の連続記録（日）',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': '最長連続記録（週）',
      'other': '最長連続記録（日）',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => 'レベルの進捗';

  @override
  String get habitsMaxLevelNote => '最高レベル — 連続記録を守りましょう。';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack => 'レベルアップ！新しいチャレンジが解放されました。';

  @override
  String habitsLevelUpButton(int level) {
    return 'Lv$levelにレベルアップ';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return '2回未達 — Lv$levelに下げる';
  }

  @override
  String habitsDropLevelButton(int level) {
    return 'Lv$levelに下げる';
  }

  @override
  String get habitsIfThenTitle => 'If-Then代替プラン';

  @override
  String get habitsCompleteForToday => '今日の分を完了';

  @override
  String get habitsCompletedToday => '今日は完了';

  @override
  String get habitsArchiveHabit => '習慣をアーカイブ';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return 'レベル$levelに下げますか？';
  }

  @override
  String get habitsDropLevelDialogBody =>
      '続けられる小さな習慣は、サボりがちな大きな習慣に勝ります。レベルの進捗はリセットされますが、獲得したXPはそのまま残ります。';

  @override
  String get habitsDropLevelConfirm => 'レベルを下げる';

  @override
  String get habitsLevelPathTitle => 'レベルの道のり';

  @override
  String get habitsEditorTitleNew => '新しい習慣';

  @override
  String get habitsEditorTitleEdit => '習慣を編集';

  @override
  String get habitsNameLabel => '習慣の名前';

  @override
  String get habitsNameHint => '例：起きたら腕立て伏せ1回';

  @override
  String get habitsNameRequired => '名前を入力してください';

  @override
  String get habitsCategoryLabel => 'カテゴリ';

  @override
  String get habitsScheduleLabel => 'スケジュール';

  @override
  String get habitsScheduleDaily => '毎日';

  @override
  String get habitsSchedulePerWeek => '週○回';

  @override
  String get habitsScheduleWeekdays => '曜日指定';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '週$times回',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne => 'すべての習慣はレベル1から始まります — 続けることでレベルアップします。';

  @override
  String get habitsTargetMinutesLabel => '目標時間（分）';

  @override
  String get habitsAnchorLabel => 'きっかけ（習慣の積み重ね）';

  @override
  String get habitsAnchorHint => '朝のコーヒーを注いだら…';

  @override
  String get habitsIfThenLabel => 'If-Then代替プラン';

  @override
  String get habitsIfThenHint => 'もし出張中なら、エアスクワットを10回やる。';

  @override
  String get habitsAddReminder => 'リマインダーを追加';

  @override
  String habitsReminderAt(String time) {
    return '$timeにリマインド';
  }

  @override
  String get habitsSaveChanges => '変更を保存';

  @override
  String get habitsCreateHabit => '習慣を作成';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Lv$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日連続',
      zero: 'まだ連続記録なし',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週連続',
      zero: 'まだ連続記録なし',
    );
    return '$_temp0';
  }

  @override
  String get habitsReadyToLevelUp => 'レベルアップ可能';

  @override
  String get habitsNudgeMissedTwice => '2回連続で未達 — やめるより、レベルを下げましょう。';

  @override
  String get habitsNudgeMissedOnce => '1回未達 — 2回続けて逃さないように。';

  @override
  String get habitsHistoryTitle => '履歴';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '過去$weeks週間で$done回達成',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => '完了';

  @override
  String get habitsLegendNotDone => '未完了';

  @override
  String get habitsLegendRestDay => '休息日';

  @override
  String get habitsScheduleEveryDay => '毎日';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '週$times回を$periods週連続で達成しましょう。1回の未達は許容されますが、2回続くと進捗がリセットされます。',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '予定日を$periods日連続で完了しましょう。1回の未達は許容されますが、2回続くと進捗がリセットされます。',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '$periods日連続で完了しましょう。1回の未達は許容されますが、2回続くと進捗がリセットされます。',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => 'フィットネス';

  @override
  String get habitsCategoryLearning => '集中と学習';

  @override
  String get habitsCategoryMindfulness => 'マインドフルネス';

  @override
  String get habitsCategoryOrganization => '整理整頓';

  @override
  String get habitsLevel1Title => 'マイクロ習慣';

  @override
  String get habitsLevel1Goal => '意志の力に頼らず、なりたい自分を形づくります。2分未満で。';

  @override
  String get habitsLevel1Activity =>
      '習慣を最小限まで小さくします — 腕立て伏せ1回、1ページ、3回の呼吸、物をひとつ片づける。';

  @override
  String get habitsLevel2Title => 'きっかけ＆積み重ね';

  @override
  String get habitsLevel2Goal => '5〜10分の習慣を、すでに自然にできている日課に結びつけます。';

  @override
  String get habitsLevel2Activity =>
      '習慣の積み重ねを使いましょう：「［きっかけ］をしたら、［新しい習慣］をする。」5〜10分。';

  @override
  String get habitsLevel3Title => 'ディープフォーカス';

  @override
  String get habitsLevel3Goal => '邪魔の入らない、意味のある20〜30分のブロックに広げます。';

  @override
  String get habitsLevel3Activity => 'タイマーを始める前に通知をオフにして、20〜30分のブロックを守ります。';

  @override
  String get habitsLevel4Title => 'ボス戦';

  @override
  String get habitsLevel4Goal => '記録とIf-Then代替プランを備えて、本来の規模まで引き上げます。';

  @override
  String get habitsLevel4Activity =>
      '45〜60分のフルセッションを行います。「If-Then」プランを用意して、どんなに慌ただしい日でも習慣を守りましょう。';

  @override
  String get habitsReminderTitle => '連続記録をつなげよう 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => 'リマインダーを削除';

  @override
  String get healthTitle => '健康';

  @override
  String get healthTodaysNutrition => '今日の栄養';

  @override
  String get healthCalories => 'カロリー';

  @override
  String get healthProtein => 'タンパク質';

  @override
  String get healthCarbs => '炭水化物';

  @override
  String get healthFat => '脂質';

  @override
  String get healthAddFood => '食事を追加';

  @override
  String get healthNoFoodToday => '今日の食事はまだ記録されていません。';

  @override
  String healthActivityCardTitle(int level) {
    return '運動 · レベル$level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今週$count回',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '達成日 $progress/$target日 · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return '運動レベルアップ！レベル$levelになりました。';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return 'レベル$levelにレベルアップ';
  }

  @override
  String get healthLogActivity => '運動を記録';

  @override
  String get healthNoActivity => '運動の記録はまだありません。';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes分 · $intensity · $dateString';
  }

  @override
  String get healthFoodName => '食品名';

  @override
  String get healthFoodNameHint => '例：グリルチキンボウル';

  @override
  String get healthFoodNameRequired => '名前を入力してください';

  @override
  String get healthProteinGrams => 'タンパク質（g）';

  @override
  String get healthCarbsGrams => '炭水化物（g）';

  @override
  String get healthFatGrams => '脂質（g）';

  @override
  String get healthActivity => '運動の種類';

  @override
  String get healthActivityLabelOptional => 'ラベル（任意）';

  @override
  String get healthActivityLabelHint => '例：朝の公園ウォーキング';

  @override
  String get healthDuration => '時間';

  @override
  String get healthSessionQualifies => '運動レベルの進捗にカウントされます。';

  @override
  String healthSessionTip(int minutes) {
    return 'ヒント：$minutes分以上でレベルの進捗にカウントされます。';
  }

  @override
  String get healthIntensity => '強度';

  @override
  String get healthNotesOptional => 'メモ（任意）';

  @override
  String get healthLogSession => '記録する';

  @override
  String get healthDailyCalories => '1日のカロリー';

  @override
  String get healthDailyProtein => '1日のタンパク質';

  @override
  String get healthSaveTargets => '目標を保存';

  @override
  String get healthMealBreakfast => '朝食';

  @override
  String get healthMealLunch => '昼食';

  @override
  String get healthMealDinner => '夕食';

  @override
  String get healthMealSnack => '間食';

  @override
  String get healthActivityTypeWalking => 'ウォーキング';

  @override
  String get healthActivityTypeRunning => 'ランニング';

  @override
  String get healthActivityTypeCycling => 'サイクリング';

  @override
  String get healthActivityTypeSwimming => '水泳';

  @override
  String get healthActivityTypeStrength => '筋トレ';

  @override
  String get healthActivityTypeMobility => 'ストレッチ';

  @override
  String get healthActivityTypeSports => 'スポーツ';

  @override
  String get healthActivityTypeOther => 'その他';

  @override
  String get healthIntensityLight => '低強度';

  @override
  String get healthIntensityModerate => '中強度';

  @override
  String get healthIntensityVigorous => '高強度';

  @override
  String get healthActivityLevel1Title => '基礎づくりと習慣化';

  @override
  String get healthActivityLevel1Focus =>
      '座りっぱなしを断ち切る：毎日10〜15分の散歩、スキマ時間のちょこっと運動、自然と体を動かす工夫。';

  @override
  String get healthActivityLevel1Rule => '達成日を7日積んだらレベルアップ。';

  @override
  String get healthActivityLevel2Title => '有酸素ベースづくり';

  @override
  String get healthActivityLevel2Focus =>
      '週4〜5日、20〜30分の早歩き。低負荷の水泳やサイクリングも取り入れましょう。';

  @override
  String get healthActivityLevel2Rule => '有酸素ベースを達成日14日分キープしましょう。';

  @override
  String get healthActivityLevel3Title => '機能的な筋力';

  @override
  String get healthActivityLevel3Focus =>
      '週2〜3日の自重サーキット：スクワット、インクライン腕立て伏せ、グルートブリッジ、プランク。';

  @override
  String get healthActivityLevel3Rule => '有酸素＋筋トレの組み合わせを達成日20日分キープしましょう。';

  @override
  String get healthActivityLevel4Title => '健康最適化ゾーン';

  @override
  String get healthActivityLevel4Focus => '週150分の中強度の有酸素運動＋全身の筋トレを2回。';

  @override
  String get healthActivityLevel4Rule => '最適化に終わりはありません — このルーティンを守りましょう。';

  @override
  String get appDataResetNotice =>
      'この端末のデータを読み込めなかったため、リセットしました。アカウントを使用している場合は、バックアップから進捗を復元しています。';

  @override
  String get appSaveFailedNotice => '最新の変更をこの端末に保存できませんでした。空き容量を確認してください。';

  @override
  String get appStartingUp => '起動中…';

  @override
  String get appStartupFailed => '起動に失敗しました';

  @override
  String get appUnknownError => '不明なエラー';

  @override
  String get appHabitNotFound => '習慣が見つかりません。';

  @override
  String get appQuestNotFound => 'クエストが見つかりません。';

  @override
  String get categoryFinances => 'マネー';

  @override
  String get categoryHealth => '健康';

  @override
  String get categoryHabits => '習慣';

  @override
  String get categoryCustom => 'クエスト';

  @override
  String get categoryFinancesTagline => '安定から豊かさへ';

  @override
  String get categoryHealthTagline => '食事と運動';

  @override
  String get categoryHabitsTagline => '自分をつくり、抵抗に打ち勝つ';

  @override
  String get categoryCustomTagline => 'あなただけのクエスト';

  @override
  String get rankAwakened => '覚醒者';

  @override
  String get rankSeeker => '探求者';

  @override
  String get rankAdept => '熟練者';

  @override
  String get rankVeteran => '歴戦者';

  @override
  String get rankElite => '精鋭';

  @override
  String get rankSovereign => '君主';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letterランク · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return 'レベル$levelで$letterランク';
  }

  @override
  String get sharedNotFoundTitle => '見つかりません';

  @override
  String get sharedPageNotFound => 'このページは存在しません。';

  @override
  String get sharedLevelRingLabel => 'LV';

  @override
  String sharedXpProgress(int current, int total) {
    return '$current/$total XP';
  }

  @override
  String sharedValueOfTarget(String value, String target) {
    return '$value / $target';
  }

  @override
  String get notifyAllowRemindersTitle => 'リマインダーを許可しますか？';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appNameが送るのは、あなたが設定したリマインダーだけ。選んだ時刻にお届けします。それ以外は送りません。';
  }

  @override
  String get notifyPermissionDenied => '通知がオフになっています。システム設定からオンにできます。';

  @override
  String get notifyChannelHabitsName => '習慣のリマインダー';

  @override
  String get notifyChannelHabitsDescription => '連続記録を途切れさせないためのお知らせ';

  @override
  String get authNeedsConnection => 'アカウントの利用にはインターネット接続が必要です。後でもう一度お試しください。';

  @override
  String get authGoogleFailed => 'Googleでのログインに失敗しました。もう一度お試しください。';

  @override
  String get authInvalidEmail => 'メールアドレスが正しくないようです。';

  @override
  String get authWrongCredentials => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get authEmailInUse => 'このメールアドレスはすでに使用されています。';

  @override
  String get authWeakPassword => '6文字以上のパスワードを使用してください。';

  @override
  String get authRecentLogin => '続行するには、もう一度ログインしてください。';

  @override
  String get authNetworkFailed => '接続できません。オンラインになってから再試行してください。';

  @override
  String get authTooManyRequests => '試行回数が多すぎます。しばらく待ってから再試行してください。';

  @override
  String get authFailed => '認証に失敗しました。';

  @override
  String get authLocalHero => 'ローカル勇者';

  @override
  String get authGuestHero => 'ゲスト勇者';

  @override
  String get authIntro =>
      'ログインすると進捗をバックアップでき、すべての端末で使えます。ゲストとして記録した内容はそのまま引き継がれます。';

  @override
  String get authContinueWithGoogle => 'Googleで続行';

  @override
  String get authEmailLabel => 'メールアドレス';

  @override
  String get authPasswordLabel => 'パスワード';

  @override
  String get authPleaseWait => 'お待ちください…';

  @override
  String get authCreateAccount => 'アカウントを作成';

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authHaveAccount => 'すでにアカウントをお持ちの方';

  @override
  String get authCreateNewAccount => '新しいアカウントを作成';

  @override
  String get authAccountsUnavailable =>
      '現在アカウント機能は利用できません。アプリはこのまま使えます — 進捗はこの端末に保存されます。';

  @override
  String get authContinueAsGuest => 'ゲストとして続行';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String get profileDefaultName => '勇者';

  @override
  String get profileAccountSubtitleSignedIn => 'バックアップ、ログアウト、アカウント削除';

  @override
  String get profileAccountSubtitleGuest => 'ログインして進捗をバックアップ';

  @override
  String get accountTitle => 'アカウントと同期';

  @override
  String get accountDeleteTitle => 'アカウントを削除';

  @override
  String get accountSignInOrCreate => 'ログインまたはアカウント作成';

  @override
  String get accountSignOut => 'ログアウト';

  @override
  String get accountSignOutConfirmTitle => 'ログアウトしますか？';

  @override
  String get accountSignOutConfirmBody =>
      '進捗はアカウントに残ります。この端末のデータは消去され、新しいゲストセッションが始まります。';

  @override
  String get accountSignedOut => 'ログアウトしました。';

  @override
  String get accountSignedIn => 'ログイン中';

  @override
  String get accountBackedUpToAccount => '進捗はアカウントにバックアップされています。';

  @override
  String get accountGuest => 'ゲスト';

  @override
  String get accountGuestCloudBody =>
      '進捗はこのゲストセッションにバックアップされています。再インストールや機種変更後も引き継ぐには、ログインしてください。';

  @override
  String get accountGuestLocalTitle => 'ゲスト（この端末のみ）';

  @override
  String get accountGuestLocalBody => '進捗はこの端末に保存されています。';

  @override
  String get accountSyncOff => '同期はオフです — 進捗はこの端末に保存されています。';

  @override
  String get accountSyncOffline => 'オフライン — 再接続すると変更がアップロードされます。';

  @override
  String get accountSyncing => '同期中…';

  @override
  String get accountUpToDate => '最新の状態です。';

  @override
  String accountUpToDateAt(String time) {
    return '最新の状態 · $time';
  }

  @override
  String get accountSyncError => '一部の変更がまだアップロードされていません — 自動的に再試行しています。';

  @override
  String get accountSyncNow => '今すぐ同期';

  @override
  String get accountDeleteConfirmTitle => 'アカウントとデータを削除しますか？';

  @override
  String get accountDeleteConfirmBody =>
      'アカウントと、記録したすべてのデータ（習慣、健康、マネー、クエスト、XP）がクラウドとこの端末から完全に削除されます。この操作は取り消せません。';

  @override
  String get accountDeleteGoogleReauth => '確認のため、もう一度Googleでのログインを求められます。';

  @override
  String get accountConfirmPassword => '確認のためパスワードを入力';

  @override
  String get accountDeleteForever => '完全に削除';

  @override
  String get accountDeleted => 'アカウントとデータを削除しました。';

  @override
  String get accountDeleteFailed => '削除に失敗しました。もう一度お試しください。';

  @override
  String get accountDeleteDescription => 'アカウントと記録したすべてのデータを、クラウドとこの端末から削除します。';

  @override
  String get accountDeleteButton => 'アカウントとデータを削除';

  @override
  String get privacyTitle => 'プライバシーポリシー';

  @override
  String get questsScreenTitle => 'クエスト';

  @override
  String get questsArchivedHeader => 'アーカイブ済み';

  @override
  String get questsNewQuestButton => '新しいクエスト';

  @override
  String get questsDetailTitle => 'クエストの詳細';

  @override
  String get questsNotFound => 'クエストが見つかりません';

  @override
  String get questsDeleteDialogTitle => 'クエストを削除しますか？';

  @override
  String questsDeleteDialogBody(String title) {
    return '「$title」と、そのすべてのマイルストーン、獲得したXPが削除されます。';
  }

  @override
  String questsLevelUpToast(int level) {
    return 'クエストがレベルアップ！レベル$level — マイルストーンを追加しましょう。';
  }

  @override
  String get questsCompleteToast => 'クエスト達成！🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return 'レベル$levelのマイルストーン';
  }

  @override
  String get questsAddMilestoneLabel => 'マイルストーンを追加';

  @override
  String get questsEarlierLevelsHeader => 'これまでのレベル';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateStringにクエスト達成。';
  }

  @override
  String get questsFinalLevelRequirement => '最終レベル：すべてのマイルストーンを達成するとクエスト完了です。';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return 'レベル$levelのマイルストーンをすべて達成すると、レベル$nextLevelに上がります。';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return 'レベル$level / $maxLevel';
  }

  @override
  String get questsCompletedButton => '完了済み';

  @override
  String get questsCompleteQuestButton => 'クエストを完了';

  @override
  String get questsLevelUpButton => 'レベルアップ';

  @override
  String get questsArchiveQuestButton => 'クエストをアーカイブ';

  @override
  String get questsDeleteQuestButton => 'クエストを削除';

  @override
  String get questsRenameMilestoneTitle => 'マイルストーン名を変更';

  @override
  String get questsMilestoneTitleLabel => 'マイルストーン名';

  @override
  String get questsEditorEditTitle => 'クエストを編集';

  @override
  String get questsEditorNewTitle => '新しいクエスト';

  @override
  String get questsTitleLabel => 'クエスト名';

  @override
  String get questsTitleHint => '例：ギターソロを弾けるようになる';

  @override
  String get questsTitleRequired => 'クエスト名を入力してください';

  @override
  String get questsDescriptionLabel => '説明';

  @override
  String get questsDescriptionHint => '達成したら、どんな自分になっていますか？';

  @override
  String get questsEditorMilestonesHelp =>
      'すべて達成するとレベル2に上がります。次のレベルのマイルストーンは、そのレベルに到達したときに追加します。';

  @override
  String questsMilestoneNumberLabel(int number) {
    return 'マイルストーン$number';
  }

  @override
  String get questsSaveChangesButton => '変更を保存';

  @override
  String get questsCreateQuestButton => 'クエストを作成';

  @override
  String get navToday => '今日';

  @override
  String get navHabits => '習慣';

  @override
  String get navHealth => '健康';

  @override
  String get navMoney => 'マネー';

  @override
  String get navQuests => 'クエスト';

  @override
  String get undoAction => '元に戻す';

  @override
  String appRankGemLabel(String letter) {
    return '$letterランク';
  }

  @override
  String get appBackToToday => '「今日」に戻る';

  @override
  String get habitsDisciplineLabel => '自律';

  @override
  String habitsTodayDone(int done, int total) {
    return '$total個中$done個完了';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return '$nameを完了';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name、今日は完了';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今週$count回達成',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '今日の「$name」を完了しました';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '「$name」をアーカイブしました';
  }

  @override
  String get habitsMoreOptions => 'その他のオプション';

  @override
  String get habitsFewerTimesPerWeek => '週の回数を減らす';

  @override
  String get habitsMoreTimesPerWeek => '週の回数を増やす';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSubtitle => 'テーマ、サウンド、相棒';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsThemeSystem => '自動';

  @override
  String get settingsThemeNight => '夜';

  @override
  String get settingsThemeDay => '昼';

  @override
  String get settingsThemeHint => '「自動」は端末のライト／ダーク設定に合わせます。';

  @override
  String get settingsFeedback => 'サウンドと振動';

  @override
  String get settingsSound => '効果音';

  @override
  String get settingsSoundHint => '何かを終えたときに、やさしい音が鳴ります。';

  @override
  String get settingsSoundWebNote => 'ウェブ版では、サウンドはまだ利用できません';

  @override
  String get settingsHaptics => '振動';

  @override
  String get settingsHapticsHint => 'タップやごほうびのときに、やさしく振動します。';

  @override
  String get settingsCompanion => '相棒';

  @override
  String settingsCompanionShow(String name) {
    return '$nameを表示';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$nameが、ところどころの画面でやさしいひとことを添えます。';
  }

  @override
  String get settingsPipName => '相棒の名前';

  @override
  String get settingsPipNameHelper => '入力を終えると保存されます。';

  @override
  String settingsPipNameSaved(String name) {
    return '名前は$nameに決まりました。';
  }

  @override
  String get settingsAccountSection => 'アカウントとプライバシー';

  @override
  String get profileStatus => 'ステータス';

  @override
  String get profileLevelLabel => 'レベル';

  @override
  String profileXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString/$totalString XP';
  }

  @override
  String profileXpToNext(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'レベル$levelまであと$xpString XP';
  }

  @override
  String get profileXpByArea => '分野別XP';

  @override
  String get profileBadges => 'バッジ';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned/$total';
  }

  @override
  String get profileBadgesSeeAll => 'すべて見る';

  @override
  String get profileBadgesEmpty => '最初のバッジまで、あと小さな一歩です。';

  @override
  String get profileShop => 'ショップ';

  @override
  String get profileShopSubtitle => 'ひかりつぶで相棒にごほうびを';

  @override
  String get achTitle => '実績';

  @override
  String achEarnedCount(int earned, int total) {
    return '$total個中$earned個を獲得';
  }

  @override
  String get achTitleHint => '称号がもらえるバッジもあります。獲得したバッジをタップすると、その称号を身につけられます。';

  @override
  String achCurrentTitle(String title) {
    return 'あなたの称号：$title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateStringに獲得';
  }

  @override
  String get achLocked => '未獲得';

  @override
  String achUnlocksTitle(String title) {
    return '称号：$title';
  }

  @override
  String get achWearing => '使用中の称号';

  @override
  String get achUseTitle => '称号にする';

  @override
  String get achRemoveTitle => '称号を外す';

  @override
  String achTitleSet(String title) {
    return '称号が「$title」になりました。';
  }

  @override
  String get achTitleCleared => '称号を外しました。';

  @override
  String get achTierBronze => 'ブロンズ';

  @override
  String get achTierSilver => 'シルバー';

  @override
  String get achTierGold => 'ゴールド';

  @override
  String get achTierPlatinum => 'プラチナ';

  @override
  String get achFirstHabitName => 'はじめの一歩';

  @override
  String get achStreak7Name => 'コツコツ';

  @override
  String get achStreak30Name => '継続は力なり';

  @override
  String get achMeals50Name => 'しっかりごはん';

  @override
  String get achMoves25Name => '軽やかな足どり';

  @override
  String get achSpends100Name => '家計簿の達人';

  @override
  String get achMilestones10Name => 'マイルストーン職人';

  @override
  String get achQuestCompleteName => 'クエスト達成';

  @override
  String achRankName(String letter) {
    return '$letterランク';
  }

  @override
  String get achFirstBossName => 'ボス撃破';

  @override
  String get achBossHunterName => 'ボスハンター';

  @override
  String get achFirstPlayName => 'あそびの時間';

  @override
  String get achFirstPurchaseName => 'はじめての宝物';

  @override
  String get achFullyGrownName => 'りっぱに成長';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '習慣を$count回完了する。',
      one: 'はじめて習慣を完了する。',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return 'いずれかの習慣で$count回連続を達成する。';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '食事を$count回記録する。',
      one: '食事を記録する。',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'XPを獲得できる運動を$count回記録する。',
      one: 'XPを獲得できる運動を記録する。',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '取引を$count件記録する。',
      one: '取引を記録する。',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クエストのマイルストーンを$count個達成する。',
      one: 'クエストのマイルストーンを達成する。',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クエストを$count個完了する。',
      one: 'クエストを完了する。',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return 'レベル$levelに到達する。';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '週替わりボスを$count体倒す。',
      one: '週替わりボスを倒す。',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '森でごほうびプレイを$count回終える。',
      one: '森でごほうびプレイを終える。',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ショップで$count回買い物をする。',
      one: 'ショップで買い物をする。',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return '相棒を最後まで育てる：レベル$levelに到達する。';
  }

  @override
  String get achTitleSteady => '着実なる者';

  @override
  String get achTitleUnbroken => '途切れぬ者';

  @override
  String get achTitlePathfinder => '開拓者';

  @override
  String get achTitleBossbreaker => 'ボスブレイカー';

  @override
  String get achTitleBossHunter => 'ボスハンター';

  @override
  String get achTitleGroveKeeper => '森の守り人';

  @override
  String get authOr => 'または';

  @override
  String get authShowPassword => 'パスワードを表示';

  @override
  String get authHidePassword => 'パスワードを隠す';

  @override
  String get authGuestNote => 'プロフィールからいつでもログインできます。';

  @override
  String get accountStatus => 'アカウント';

  @override
  String get accountSync => '同期';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '残り$valueString kcal';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '$valueString kcal超過';
  }

  @override
  String get healthMealsToday => '今日の食事';

  @override
  String get healthRecentSessions => '最近の運動';

  @override
  String healthDeleteTooltip(String name) {
    return '$nameを削除';
  }

  @override
  String healthEntryRemoved(String name) {
    return '$nameを削除しました';
  }

  @override
  String get healthRecentFoods => '最近の食品';

  @override
  String healthStepDown(String amount) {
    return '$amount減らす';
  }

  @override
  String healthStepUp(String amount) {
    return '$amount増やす';
  }

  @override
  String get questsHudLabel => '冒険の道のり';

  @override
  String get questsPipIntro =>
      'クエストは、大きな目標を小さなステップに分けたものだよ。ひとつ選んで始めるか、自分で作ってみてね。';

  @override
  String get questsStartWithHeader => 'おすすめ';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$stepsステップ',
    );
    return '全$levelsレベル · $_temp0からスタート';
  }

  @override
  String get questsTemplateRunTitle => '10kmを走りきる';

  @override
  String get questsTemplateRunStep1 => '止まらずに2km走る';

  @override
  String get questsTemplateRunStep2 => '1週間に3回走る';

  @override
  String get questsTemplateRunStep3 => '10kmを走る日を決める';

  @override
  String get questsTemplateReadTitle => '今年、本を12冊読む';

  @override
  String get questsTemplateReadStep1 => '最初の1冊を選ぶ';

  @override
  String get questsTemplateReadStep2 => '1週間、毎日20ページ読む';

  @override
  String get questsTemplateReadStep3 => '最初の1冊を読み終える';

  @override
  String get questsTemplateFundTitle => '生活費3か月分の緊急資金をつくる';

  @override
  String get questsTemplateFundStep1 => '生活必需費の1か月分を計算する';

  @override
  String get questsTemplateFundStep2 => '専用の貯蓄口座を開く';

  @override
  String get questsTemplateFundStep3 => '毎月の自動積立を設定する';

  @override
  String get questsCreateOwnButton => '自分のクエストを作る';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Lv$level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'マイルストーン $done/$total',
      zero: 'マイルストーンはまだなし',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => '達成済み';

  @override
  String get questsCardReadyToLevelUp => 'レベルアップ可能';

  @override
  String get questsCardReadyToComplete => '完了可能';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'マイルストーン$total個中$done個達成',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => 'レベル';

  @override
  String get questsQuestMenuTooltip => 'クエストのオプション';

  @override
  String get questsMilestoneMenuTooltip => 'マイルストーンのオプション';

  @override
  String get questsUnarchiveQuestButton => 'アーカイブから戻す';

  @override
  String get questsArchivedToast => 'クエストをアーカイブしました';

  @override
  String get questsDeletedToast => 'クエストを削除しました';

  @override
  String get questsMilestoneDeletedToast => 'マイルストーンを削除しました';

  @override
  String get questsArchivedNote => 'このクエストはアーカイブ済みです。続けるには、アーカイブから戻してください。';

  @override
  String get questsNoMilestonesYet => 'このレベルのマイルストーンはまだありません。';

  @override
  String questsMilestoneLimitHint(int max) {
    return 'マイルストーンは1レベルにつき$max個までです。';
  }

  @override
  String get questsRenameMilestoneAction => '名前を変更';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return 'マイルストーン$numberを削除';
  }

  @override
  String get questsMilestoneRequired => 'マイルストーンを1つ以上追加してください';

  @override
  String get financeMoneyPathLabel => 'マネーの道のり';

  @override
  String get financeTipsLabel => 'ヒント';

  @override
  String get financeLevelGuideTitle => 'カード・ローンと日々の支出';

  @override
  String financeCardsLoansStatus(String status) {
    return 'カードとローン · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return '日々の支出 · $status';
  }

  @override
  String get financeNotSpentLabel => '残ったお金';

  @override
  String get financeTransactionsTitle => '取引';

  @override
  String financeTransactionDeleted(String label) {
    return '$labelを削除しました';
  }

  @override
  String get financeDateLabel => '日付';

  @override
  String get financeDateEarlier => 'それ以前';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日前まで記録できます',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => 'タグとメモ';

  @override
  String get financeBaselineTitle => '基準を設定しましょう';

  @override
  String get financeBaselineBody => '月収と銀行残高を入力して、開始レベルを確かめましょう。1分ほどで終わります。';

  @override
  String get financeBaselineAction => '基準を設定';

  @override
  String get financeOnboardingPrivacy => '入力した金額は、この端末とあなた専用のバックアップにだけ保存されます。';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return '最初の目標：毎月の支出は$budgetまで、貯蓄は$savings。いつでも変更できます。';
  }

  @override
  String get bossNameSnoozeSlime => 'ねぼすけスライム';

  @override
  String get bossNameDoomscrollWisp => 'だらだらウィスプ';

  @override
  String get bossNameClutterGolem => 'ちらかりゴーレム';

  @override
  String get bossNameImpulseImp => 'ついついインプ';

  @override
  String get bossFlavourSnoozeSlime => 'スヌーズボタンが、ちょっと好きすぎる。';

  @override
  String get bossFlavourDoomscrollWisp => '「あと1回だけ」とスクロールするたびに、明るく光る。';

  @override
  String get bossFlavourClutterGolem => '片づけられなかったモノたちの、人なつっこいかたまり。';

  @override
  String get bossFlavourImpulseImp => 'いらなかった物のために、コインをつかんでいく。';

  @override
  String get bossSpriteSnoozeSlime => 'ねぼすけスライム。ナイトキャップをかぶった眠そうなスライム';

  @override
  String get bossSpriteDoomscrollWisp => 'だらだらウィスプ。スマホの光に照らされた小さなウィスプ';

  @override
  String get bossSpriteClutterGolem => 'ちらかりゴーレム。箱や本が積み重なった、人なつっこい山';

  @override
  String get bossSpriteImpulseImp => 'ついついインプ。コインを抱えた小さなインプ';

  @override
  String get bossScreenLabel => '週替わりボス';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り$count日',
      one: '今日が最終日',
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
    return 'ボスのHP：$maxのうち$hp';
  }

  @override
  String bossRule(int cap) {
    return '今週記録した習慣・食事・運動・お金は、すべてボスへのダメージになります。クエスト達成とレベルアップは特に大ダメージ。ボスが受けるダメージは1日$capまでです。';
  }

  @override
  String get bossLastHits => '最近の攻撃';

  @override
  String get bossNoHits => 'まだ攻撃はありません。習慣を完了するか食事を記録して、最初の一撃を与えましょう。';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label、$damageダメージ';
  }

  @override
  String get bossHitHabit => '習慣を完了';

  @override
  String get bossHitMeal => '食事を記録';

  @override
  String get bossHitActivity => '運動';

  @override
  String get bossHitMoney => 'お金を記録';

  @override
  String get bossHitMilestone => 'マイルストーン';

  @override
  String get bossHitLevelUp => 'レベルアップ';

  @override
  String get bossHitQuest => 'クエスト達成';

  @override
  String get bossHitOther => '進捗';

  @override
  String get bossRewardTitle => '日曜日までに倒そう';

  @override
  String bossRewardBody(int motes) {
    return '報酬は$motesひかりつぶ。最初のボスと4体目のボスでは、称号ももらえます。';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateStringに撃破';
  }

  @override
  String bossDefeatedBody(int motes) {
    return 'Pipの森に+$motesひかりつぶ。月曜日に新しいボスがやってきます。';
  }

  @override
  String get bossDefeatedBadge => '撃破';

  @override
  String get bossLastWeekLabel => '先週';

  @override
  String bossLastWeekBeaten(String name) {
    return '$nameを倒しました。';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return '$nameはHPを$hp残して逃げていきました。今週はまた新しいスタートです。';
  }

  @override
  String get shopScreenLabel => 'ショップ';

  @override
  String get shopTitle => 'Pipへのごほうび';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countひかりつぶ',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => 'アクセサリー';

  @override
  String get shopTabDecorations => '飾り';

  @override
  String get shopHint =>
      'ひかりつぶは、Pipの森でのごほうびプレイ、実績、週替わりボスで手に入ります。XPが変わることはありません。';

  @override
  String get shopUnfundedTitle => 'ひかりつぶを待っている購入があります';

  @override
  String shopUnfundedBody(String items) {
    return '$itemsは、ひかりつぶが足りないときに別の端末で購入されました。十分にたまると、自動で解放されます。';
  }

  @override
  String get shopStateWearing => '装備中';

  @override
  String get shopStateOwned => '所持中';

  @override
  String get shopStateInGrove => '森に配置中';

  @override
  String get shopStateHidden => '非表示';

  @override
  String shopStateLocked(String letter) {
    return '$letterランクで解放';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countひかりつぶ',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => 'ひかりつぶ待ち';

  @override
  String get shopItemBandana => 'バンダナ';

  @override
  String get shopItemBell => '鈴';

  @override
  String get shopItemCape => 'マント';

  @override
  String get shopItemLeafWings => '葉っぱの羽';

  @override
  String get shopItemLantern => 'ランタン';

  @override
  String get shopItemBook => '本';

  @override
  String get shopItemLanternPost => '街灯';

  @override
  String get shopItemFlowerBed => '花壇';

  @override
  String get shopItemBench => 'ベンチ';

  @override
  String get shopItemStonePath => '飛び石';

  @override
  String get shopItemStarMobile => '星のモビール';

  @override
  String get shopItemKoi => '鯉';

  @override
  String get shopDescBandana => 'ちょっとした冒険のための、やわらかなスカーフ。';

  @override
  String get shopDescBell => 'Pipが跳ねるたびに、ちりんと鳴る小さな鈴。';

  @override
  String get shopDescCape => '勇気を出したい日のための、短いマント。';

  @override
  String get shopDescLeafWings => '羽のようにはためく、2枚の葉っぱ。';

  @override
  String get shopDescLantern => '夜のお散歩のための、小さなランタン。';

  @override
  String get shopDescBook => '静かなひとときのための、ポケットサイズの本。';

  @override
  String get shopDescLanternPost => '小道のそばに灯る、あたたかな明かり。';

  @override
  String get shopDescFlowerBed => 'おだやかな花が咲く、小さな花壇。';

  @override
  String get shopDescBench => '腰かけて、ひと休みできる場所。';

  @override
  String get shopDescStonePath => '草むらを渡っていく飛び石。';

  @override
  String get shopDescStarMobile => '風に揺れてくるくる回る、小さな星たち。';

  @override
  String get shopDescKoi => '池をのんびり泳ぐ、しあわせな鯉。';

  @override
  String get shopSlotNeck => '首につける';

  @override
  String get shopSlotBack => '背中につける';

  @override
  String get shopSlotHeld => 'Pipが手に持つ';

  @override
  String get shopDecorationNote => 'Pipの森に飾られます';

  @override
  String shopPreviewAccessory(String item) {
    return '$itemをつけたPip';
  }

  @override
  String shopBuyButton(int price) {
    return '$priceひかりつぶで購入';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return '$itemを購入しますか？';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return '$priceひかりつぶかかります。残りは$leftひかりつぶになります。';
  }

  @override
  String get shopBuyConfirm => '購入';

  @override
  String shopResultOk(String item) {
    return '$itemを手に入れました！';
  }

  @override
  String get shopResultNotEnough => 'ひかりつぶがまだ足りません。';

  @override
  String shopResultRankLocked(String letter) {
    return '$letterランクで解放されます。';
  }

  @override
  String get shopResultAlreadyOwned => 'すでに持っています。';

  @override
  String get shopResultUnknown => 'このアイテムは、もうショップにありません。';

  @override
  String shopNotEnoughHint(int balance) {
    return 'いまのひかりつぶは$balance。森でのごほうびプレイや週替わりボスで、もっと集められます。';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return '$letterランク（レベル$level）になると購入できます。';
  }

  @override
  String shopWaitingHint(int price) {
    return '別の端末で購入済みです。$priceひかりつぶたまると解放されます。';
  }

  @override
  String get shopLockedButton => 'ロック中';

  @override
  String get shopWear => '装備する';

  @override
  String get shopTakeOff => '外す';

  @override
  String shopWearReplaces(String item) {
    return 'これを装備すると、Pipは$itemを外します。';
  }

  @override
  String get shopShowInGrove => '森に飾る';

  @override
  String get shopHideFromGrove => '森から片づける';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name、$mood、$formの姿';
  }

  @override
  String get pipMoodNeutral => 'おだやか';

  @override
  String get pipMoodHappy => 'うれしそう';

  @override
  String get pipMoodCheer => '大よろこび';

  @override
  String get pipMoodThinking => '考え中';

  @override
  String get pipMoodSleepy => '眠そう';

  @override
  String get pipFormSprout => '新芽';

  @override
  String get pipFormTwoLeaves => 'ふたば';

  @override
  String get pipFormBud => 'つぼみ';

  @override
  String get pipFormBloom => '開花';

  @override
  String get pipFormLeafCrown => '葉のかんむり';

  @override
  String get pipFormCrown => '王冠';

  @override
  String pipNoticeHint(String name) {
    return '$nameの森を開きます';
  }

  @override
  String get pipLineAllDone => '今日はぜんぶ完了。おつかれさま！';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日あと$countつの習慣で、連続記録がつながるよ。',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight => 'もう遅い時間だね。残りは明日でだいじょうぶ。';

  @override
  String get pipLineMissedYesterday => '昨日はできなかった？1回なら大丈夫。2回続けないようにしようね。';

  @override
  String get pipLineMealNotLogged => '今日はまだ食事の記録がないよ。追加してみる？';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'レベル$levelまであと$xpString XP。もうすぐだよ。';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countレベルで、次の姿になれるよ。',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay => '今日の習慣はお休み。休むことも大切だよ。';

  @override
  String get pipLineNewUser => 'まずは小さなことをひとつ。記録はまかせてね。';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'デイリークエストはあと$countつ。小さな一歩も大事だよ。',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$date（$weekday）';
  }

  @override
  String todayGreetingMorning(String name) {
    return '$nameさん、おはようございます';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return '$nameさん、こんにちは';
  }

  @override
  String todayGreetingEvening(String name) {
    return '$nameさん、こんばんは';
  }

  @override
  String get todayGreetingMorningPlain => 'おはようございます';

  @override
  String get todayGreetingAfternoonPlain => 'こんにちは';

  @override
  String get todayGreetingEveningPlain => 'こんばんは';

  @override
  String get todayProfileTooltip => 'プロフィール';

  @override
  String get todayStatusLabel => 'ステータス';

  @override
  String get todayLevelLabel => 'レベル';

  @override
  String todayXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString/$totalString XP';
  }

  @override
  String todayXpToNext(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'レベル$levelまであと$xpString XP';
  }

  @override
  String todayXpBarLabel(int level) {
    return 'レベル$levelまでのXP';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return '習慣：今日は$total個中$done個完了';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '健康：今日は$kcalString kcalを記録';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return 'マネー：今月の収支 $amount';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クエスト：$count個進行中',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area：まだ記録なし';
  }

  @override
  String get todayDailyQuests => 'デイリークエスト';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$total個中$done個完了';
  }

  @override
  String get todayQuestsEmpty => '今日のリストには何もありません。のんびり過ごしましょう。';

  @override
  String get todayQuestMeal => '食事を記録する';

  @override
  String todayQuestMove(int minutes) {
    return '$minutes分体を動かす';
  }

  @override
  String get todayQuestSpend => '今日の支出を記録する';

  @override
  String get todayQuestSetupHabit => '最初の習慣を始める';

  @override
  String get todayQuestSetupHabitSubtitle => '毎日できる、小さなことをひとつ';

  @override
  String get todayQuestSetupQuest => 'クエストを始める';

  @override
  String get todayQuestSetupQuestSubtitle => '大きな目標を、小さなステップに分けて';

  @override
  String get todayQuestSetupMoney => 'お金の記録を設定する';

  @override
  String get todayQuestSetupMoneySubtitle => '1分ほどで終わります';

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
    return '完了：$title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title、完了';
  }

  @override
  String todayUndoAction(String title) {
    return '未完了に戻す：$title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '「$title」を完了しました';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '「$title」を完了 · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return '$totalステップ中$stepステップ目';
  }

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingContinue => '次へ';

  @override
  String onboardingMeetPip(String name) {
    return 'こんにちは、$nameだよ。これからの歩みを見守って、ときどきそっと声をかけるね。';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rankランク · $form';
  }

  @override
  String get onboardingNameQuestion => 'なんて呼べばいい？';

  @override
  String get onboardingNameHint => 'あなたの名前';

  @override
  String get onboardingNameNote => 'あとでプロフィールから変更できます。';

  @override
  String onboardingFocusGreeting(String name) {
    return 'よろしくね、$nameさん。';
  }

  @override
  String get onboardingFocusQuestion => 'どんなことに取り組みたい？';

  @override
  String get onboardingFocusNote =>
      'いくつでも選べます。デイリークエストは選んだ分野から出ます。選ばなければ、すべての分野から出ます。';

  @override
  String get onboardingHabitQuestion => '最初の習慣を選びましょう';

  @override
  String get onboardingHabitNote => '小さいことが大切です。いつでも変更できます。';

  @override
  String get onboardingHabitStart => 'この習慣で始める';

  @override
  String get onboardingFinish => 'さあ、はじめよう';

  @override
  String get onboardingHabitRead => '10ページ読む';

  @override
  String get onboardingHabitWater => '水を1杯飲む';

  @override
  String get onboardingHabitWalk => '10分歩く';

  @override
  String get onboardingHabitStretch => '5分ストレッチする';

  @override
  String get onboardingHabitMeditate => '5分瞑想する';

  @override
  String get onboardingHabitPlan => '明日の計画を立てる';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · 1日$minutes分';
  }

  @override
  String get onboardingHabitCreateError => '習慣を追加できませんでした。あとで「習慣」から追加できます。';

  @override
  String get groveHud => 'Pipの森';

  @override
  String get groveTitle => 'ひと休み';

  @override
  String get groveSceneLabel => 'Pipの森：池、光る木、週替わりの掲示板';

  @override
  String get groveHop => 'Pipホップ';

  @override
  String get groveHopHint => '池でぴょんぴょん跳ねるゲームを遊ぶ';

  @override
  String get groveBreathe => '深呼吸';

  @override
  String get groveBreatheHint => 'Pipといっしょにゆっくり呼吸する';

  @override
  String get groveBoss => '週替わりボス';

  @override
  String get groveBossHint => '今週のボスを見る';

  @override
  String get groveShop => 'ショップ';

  @override
  String get groveGames => 'ゲーム';

  @override
  String get groveShopHint => 'ひかりつぶで飾りやアクセサリーを買う';

  @override
  String get grovePlaysTitle => '今日のごほうびプレイ';

  @override
  String grovePlaysCount(int left, int max) {
    return '残り$left/$max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return '今日の残りのごほうびプレイ：$max回中$left回。今日の使用回数：$used回。';
  }

  @override
  String get grovePlaysBody =>
      'デイリークエストを終えるたびに、プレイが1回もらえます。ゲームで手に入るのはPipの森のひかりつぶだけで、XPは増えません。';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countひかりつぶ',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ひかりつぶ',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => 'プレイを記録しています…';

  @override
  String groveRewardEarned(int motes) {
    return 'Pipの森に+$motesひかりつぶ';
  }

  @override
  String get groveRewardPractice => '練習プレイでした。デイリークエストを終えると、ごほうびプレイがもらえます。';

  @override
  String groveRewardAllUsed(int max) {
    return '練習プレイでした。今日のごほうびプレイは$max回すべて使いました。';
  }

  @override
  String get groveBackToGrove => '森に戻る';

  @override
  String get grovePause => '一時停止';

  @override
  String get grovePaused => '一時停止中';

  @override
  String get groveResume => '再開';

  @override
  String get groveStartOver => '最初から';

  @override
  String get hopHint => 'タップでジャンプ · 長押しで高くジャンプ';

  @override
  String get hopGameLabel => 'Pipホップ。タップでジャンプ、長押しで高くジャンプ。';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '残り$seconds秒',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return 'ハートは残り$left個（全$total個）';
  }

  @override
  String get hopTimeUp => 'タイムアップ！';

  @override
  String get hopOutOfHearts => 'ハート切れ';

  @override
  String get hopScore => 'スコア';

  @override
  String get hopMotes => 'ひかりつぶ';

  @override
  String get hopPads => 'ハスの葉';

  @override
  String get hopBest => 'ベスト';

  @override
  String get hopNewBest => 'ベスト更新！';

  @override
  String get hopPlayAgain => 'もう一度遊ぶ';

  @override
  String get breatheHud => 'Pipと深呼吸';

  @override
  String get breathePattern => 'ボックス · 4-4-4-4';

  @override
  String get breathePatternLabel => 'ボックス呼吸：吸う、止める、吐く、止めるを各4秒ずつ';

  @override
  String get breatheGetReady => '準備はいい？';

  @override
  String get breatheIn => '吸って';

  @override
  String get breatheHold => '止めて';

  @override
  String get breatheOut => '吐いて';

  @override
  String breatheCycle(int current, int total) {
    return '$current回目 / 全$total回';
  }

  @override
  String get breatheHint => '吸うあいだは、画面のどこかを長押し。\n指を離して、息を吐きます。';

  @override
  String breatheCountsToward(String habit) {
    return '終えると「$habit」にカウント';
  }

  @override
  String get breatheFinishedTitle => 'おつかれさまでした';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pipといっしょに、$count回ゆっくり呼吸しました。',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return '「$habit」を完了にする';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '今日の「$habit」を完了しました';
  }

  @override
  String get breatheAgain => 'もう一度';

  @override
  String get celebrateLevelUp => 'レベルアップ';

  @override
  String get celebrateLevel => 'レベル';

  @override
  String celebrateLevelShort(int level) {
    return 'Lv$level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$nameがレベル$fromからレベル$toに成長しました';
  }

  @override
  String get celebrateMarkSpot => '水玉';

  @override
  String get celebrateMarkSash => 'たすき';

  @override
  String get celebrateMarkSpark => 'きらめき';

  @override
  String get celebrateMarkArms => 'うで';

  @override
  String get celebrateMarkTassel => 'ふさかざり';

  @override
  String get celebrateMarkEyeGlint => '瞳のひかり';

  @override
  String get celebrateMarkBlush => '赤いほっぺ';

  @override
  String get celebrateMarkRankPin => 'ランクピン';

  @override
  String get celebrateMarkAura => 'オーラ';

  @override
  String get celebrateMarkGoldRim => '金のふちどり';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$nameに新しい水玉ができました';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$nameがたすきを見つけました';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$nameがきらめきを見つけました';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$nameに小さなうでが生えました';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$nameがふさかざりを見つけました';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$nameの瞳にひかりが宿りました';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$nameのほっぺがほんのり色づきました';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$nameがランクピンを手に入れました';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$nameがやさしいオーラをまといました';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$nameが金のふちどりを手に入れました';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nameに新しいしるしが$count個増えました',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$nameはすっかり大きくなって、あなたを誇りに思っています';
  }

  @override
  String get celebrateMarkPerLevel => 'レベルごとに、成長のしるしがひとつ増えます。';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countレベルで$letterランク。$nameにふたばが生えます。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countレベルで$letterランク。$nameにつぼみがつきます。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countレベルで$letterランク。$nameの花が咲きます。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countレベルで$letterランク。$nameが葉のかんむりをかぶります。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countレベルで$letterランク。$nameが王冠を手にします。',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$nameは最後の姿にたどり着きました。これからも、レベルごとにしるしが増えていきます。';
  }

  @override
  String celebrateXpProgress(int current, int total) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$currentString/$totalString XP';
  }

  @override
  String celebrateToLevel(int level) {
    return 'レベル$levelまで';
  }

  @override
  String get celebrateNice => 'やったね';

  @override
  String get celebrateSystemNotice => 'システム通知';

  @override
  String get celebrateRankUp => 'ランクアップ';

  @override
  String celebrateRankReached(int level) {
    return 'レベル$levelに到達しました。記録してきた習慣、食事、支出、マイルストーンのひとつひとつが、ここまで導いてくれました。';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$nameにふたばが生えました';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$nameにつぼみがつきました';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$nameの花が咲きました';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$nameが葉のかんむりをかぶりました';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$nameが王冠を手にしました';
  }

  @override
  String get celebrateGrowthRule => 'ランクごとに新しい姿、レベルごとに新しいしるし。';

  @override
  String get celebrateTotalXp => '累計XP';

  @override
  String get celebrateNextRank => '次のランク';

  @override
  String get celebrateTopRank => '最高ランクに到達';

  @override
  String get celebrateContinue => '続ける';

  @override
  String get celebrateSkip => 'スキップ';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return 'レベルアップ！レベル$levelになりました。';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return 'ランクアップ！$rankになりました。';
  }

  @override
  String get todayQuestMealHint => '食事でも間食でもOK';

  @override
  String get todayQuestMoveHint => '散歩もカウントされます';

  @override
  String get todayQuestSpendHint => '使ったお金も、入ったお金も';

  @override
  String get todayAttrSetUp => '設定する';

  @override
  String get todayAttrStartOne => '始める';

  @override
  String get fireflyTitle => 'ホタルキャッチ';

  @override
  String get fireflyHotspotHint => '草原でホタルをびんに集めます';

  @override
  String get fireflyGameLabel => 'ホタルキャッチ。ドラッグでPipを動かして、ホタルをびんに集めます。';

  @override
  String get fireflyHint => 'ドラッグでPipを動かす · ホタルを集めよう';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'びんの中のホタル $count匹',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => 'かがやき';

  @override
  String fireflyGlowAt(int count) {
    return '$count回で×2';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return 'かがやき連続：$count／$total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'びんがかがやき中：次の$count回は2倍',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => 'ホタル';

  @override
  String get fireflyGolden => '金色';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '時間切れ！$scoreポイント獲得しました。',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => 'リーフグライド';

  @override
  String get glideHotspotHint => '落ち葉に乗って枝のあいだをすり抜けます';

  @override
  String get glideGameLabel => 'リーフグライド。タップでふわっと浮かんで、枝のすき間をすり抜けます。';

  @override
  String get glideHint => 'タップでふわっと上昇 · すき間をすり抜けよう';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スコア：$countポイント',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => 'すき間';

  @override
  String get glideDew => 'しずく';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'ハート切れ。$scoreポイント獲得しました。',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => 'ランタンエコー';

  @override
  String get lanternHotspotHint => 'ランタンが光る順番を見て、同じ順にくり返します';

  @override
  String get lanternGameLabel => 'ランタンエコー。ランタンが光る順番を見て、同じ順にタップします。';

  @override
  String get lanternHint => 'ランタンを見て · 同じ順にタップ';

  @override
  String get lanternRound => 'ラウンド';

  @override
  String lanternRoundLabel(int round) {
    return 'ラウンド$round';
  }

  @override
  String get lanternWatch => '見て';

  @override
  String get lanternYourTurn => 'あなたの番';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return '見て：$total中$step番目';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return 'あなたの番：$total中$step番目';
  }

  @override
  String get lanternLeaf => '葉っぱ';

  @override
  String get lanternMoon => '月';

  @override
  String get lanternStar => '星';

  @override
  String get lanternDrop => 'しずく';

  @override
  String lanternButton(String name) {
    return '$nameのランタン';
  }

  @override
  String lanternButtonLit(String name) {
    return '$nameのランタン、点灯中';
  }

  @override
  String get lanternMistakeAnnounce => 'それじゃないよ。もう一度見てね。';

  @override
  String get lanternLanterns => 'ランタン';

  @override
  String get lanternPerfect => 'パーフェクトエコー！';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'ハート切れ。$scoreラウンドくり返しました。',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: 'パーフェクトエコー！全$scoreラウンドをくり返しました。',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning => 'おはよう！池はまだ目をさましたところだよ。';

  @override
  String get grovePipGreetAfternoon => 'こんにちは。今日は草があったかいね。';

  @override
  String get grovePipGreetEvening => 'こんばんは。森がとっても静かだね。';

  @override
  String grovePipGreetName(String name) {
    return 'やあ、$name。来てくれてうれしいな。';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ごほうびプレイがあと$count回あるよ。$gameはどう？',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ひかりつぶが$count個たまったよ。少しずつ増えるね。',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone => 'まだひかりつぶはないよ。ごほうびプレイで少しもらえるよ。';

  @override
  String get grovePipIdleFireflies => '今夜はホタルが出てるね。';

  @override
  String get grovePipIdlePollen => '見て、花粉が踊ってる。';

  @override
  String get grovePipIdleHere => 'ここが好きなんだ。';

  @override
  String get grovePipIdlePond => '池がとても静かだね。いいよね？';

  @override
  String get grovePipIdleTree => '風が吹くと、古い木がハミングするんだ。';

  @override
  String get grovePipTickles => 'くすぐったい！';

  @override
  String get grovePipWake => 'あっ！ちょっと目を休めてただけだよ。';

  @override
  String grovePipLabel(String name) {
    return '$name。タップで話す、長押しで$nameのカード';
  }

  @override
  String grovePipPetAction(String name) {
    return '$nameをなでる';
  }

  @override
  String grovePipCardForm(String form) {
    return '$formの姿';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '成長のしるし $count／$total';
  }

  @override
  String get grovePipCardWearingNone => 'まだ何もないよ。ショップにいくつかあるよ。';

  @override
  String grovePipRenameTitle(String name) {
    return '$nameの名前を変える';
  }

  @override
  String get foodCategoryBreakfast => '朝食';

  @override
  String get foodCategoryBreadsRice => 'ご飯・パン';

  @override
  String get foodCategoryDals => 'ダール・豆';

  @override
  String get foodCategoryCurries => 'カレー';

  @override
  String get foodCategorySouthIndian => '南インド料理';

  @override
  String get foodCategorySnacks => 'スナック';

  @override
  String get foodCategorySweets => 'スイーツ';

  @override
  String get foodCategoryDrinks => '飲み物';

  @override
  String get foodCategoryFruitsVeg => '果物・野菜';

  @override
  String get foodCategoryProtein => '乳製品・卵・ナッツ';

  @override
  String get foodCategoryGlobal => '定番・世界の料理';

  @override
  String get foodCategoryMine => 'マイ食品';

  @override
  String get foodFilterAll => 'すべて';

  @override
  String get foodFilterMine => 'マイ食品';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '個（小）',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '個（中）',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '個（大）',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '個',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '小鉢',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ボウル',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '皿',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'カップ',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'グラス',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '大さじ',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '小さじ',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '枚',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'スクープ',
    );
    return '$_temp0';
  }

  @override
  String foodAmount(String qty, String unit) {
    return '$qty$unit';
  }

  @override
  String foodAmountWithWeight(String amount, String weight) {
    return '$amount／$weight';
  }

  @override
  String foodProteinAmount(String value) {
    return 'タンパク質${value}g';
  }

  @override
  String foodFibreAmount(String value) {
    return '食物繊維${value}g';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal kcal · タンパク質${protein}g · 食物繊維${fibre}g';
  }

  @override
  String foodPer100g(String values) {
    return '100gあたり：$values';
  }

  @override
  String foodPer100ml(String values) {
    return '100mlあたり：$values';
  }

  @override
  String get foodFibre => '食物繊維';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · 今日';
  }

  @override
  String get foodChangeMeal => '食事の種類を変更';

  @override
  String get foodQuickAdd => 'クイック追加';

  @override
  String get foodSearchHint => '食品を検索：poha, dal, chawal…';

  @override
  String get foodSearchClear => '検索をクリア';

  @override
  String get foodMyMeals => 'マイメニュー';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count品 · $kcal kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => 'すべて追加';

  @override
  String foodAddAllOf(String name) {
    return '「$name」をすべてお皿に追加';
  }

  @override
  String foodOptionsFor(String name) {
    return '$nameのオプション';
  }

  @override
  String get foodDeleteSavedMeal => 'マイメニューから削除';

  @override
  String foodDeleted(String name) {
    return '$nameを削除しました';
  }

  @override
  String get foodSavePlateTitle => 'お皿を保存';

  @override
  String get foodSavePlateBody => 'ワンタップでまた記録できます';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ライブラリ · $countString品',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件ヒット',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return '$nameを追加';
  }

  @override
  String foodAdded(String name) {
    return '$nameを追加しました';
  }

  @override
  String get foodYours => 'マイ食品';

  @override
  String get foodCantFind => '見つかりませんか？';

  @override
  String get foodCreateFood => '食品を登録';

  @override
  String foodNoMatches(String query) {
    return '「$query」に一致する食品はありません';
  }

  @override
  String get foodNoMatchesBody => '一度登録すれば、次回からここに表示されます。数値をクイック追加することもできます。';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'お皿 · $count品',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => '確認';

  @override
  String get foodDiscardTitle => 'このお皿を破棄しますか？';

  @override
  String get foodDiscardBody => 'のせた食品は記録されません。';

  @override
  String get foodDiscard => '破棄';

  @override
  String get foodLoading => '食品を読み込み中';

  @override
  String get foodSize => 'サイズ';

  @override
  String get foodMeasure => '単位';

  @override
  String get foodGramsChip => 'グラム';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => '総重量';

  @override
  String get foodAddToPlate => 'お皿に追加';

  @override
  String get foodLogJustThis => 'これだけ記録';

  @override
  String get foodUpdate => '更新';

  @override
  String get foodRemove => '外す';

  @override
  String get foodEditFood => '食品を編集';

  @override
  String get foodYourPlate => 'あなたのお皿';

  @override
  String get foodBackToSearch => '検索に戻る';

  @override
  String foodChangeAmountOf(String name) {
    return '$nameの量を変更';
  }

  @override
  String foodRemoveItem(String name) {
    return '$nameをお皿から外す';
  }

  @override
  String get foodAddMore => 'ほかの食品を追加';

  @override
  String get foodPlateEmpty => 'お皿は空です。';

  @override
  String get foodOnThisPlate => 'kcal（このお皿）';

  @override
  String get foodAfterThisMeal => 'この食事を含めると';

  @override
  String get foodEstimates => '数値は目安です';

  @override
  String get foodSaveAsMeal => 'マイメニューに保存';

  @override
  String get foodSaveAsMealBody => 'このお皿をワンタップでまた記録できます';

  @override
  String get foodMealName => 'メニュー名';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': 'いつもの朝食',
      'lunch': 'いつもの昼食',
      'dinner': 'いつもの夕食',
      'other': 'いつもの間食',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return '食事を記録 · $kcal kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$mealを記録しました · $kcal kcal';
  }

  @override
  String foodMealSaved(String name) {
    return '「$name」として保存しました';
  }

  @override
  String get foodQuickAddBody => '栄養成分表示やメニューの数値を入力しましょう。';

  @override
  String get foodKcalLabel => 'カロリー（kcal）';

  @override
  String get foodKcalRequired => 'カロリーを入力してください';

  @override
  String get foodFibreGrams => '食物繊維（g）';

  @override
  String foodValueTooHigh(String max) {
    return '$max以下で入力してください';
  }

  @override
  String get foodEditorPer100 => '100gあたりの栄養価';

  @override
  String get foodEditorPer100Hint => 'パッケージやレシピから写しましょう。あとで変更できます。';

  @override
  String get foodPieceWeight => '1個の重さ（任意）';

  @override
  String get foodPieceWeightHelp => '個数で記録できるようになります。';

  @override
  String get foodSaveFood => '食品を保存';

  @override
  String get foodNotFound => 'この食品はもうありません。';

  @override
  String foodEditItem(String name) {
    return '$nameを編集';
  }

  @override
  String foodMoveTo(String meal) {
    return '$mealに移動';
  }

  @override
  String get foodDeleteMeal => '食事を削除';

  @override
  String get healthDailyFibre => '1日の食物繊維';

  @override
  String get foodEnterNumber => '数値を入力してください';

  @override
  String get notifyChannelMealsName => '食事のリマインダー';

  @override
  String get notifyChannelMealsDescription => '献立の食事がまだ記録されていないときの、食事の時間のお知らせ';

  @override
  String get mealReminderTitleBreakfast => '朝食の時間です';

  @override
  String get mealReminderTitleLunch => '昼食の時間です';

  @override
  String get mealReminderTitleDinner => '夕食の時間です';

  @override
  String get mealReminderTitleSnack => '間食の時間です';

  @override
  String mealReminderBody(String foods) {
    return '献立：$foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$mealを記録しました · $kcal kcal';
  }

  @override
  String get dietVeg => 'ベジタリアン';

  @override
  String get dietEgg => '卵を含む';

  @override
  String get dietNonVeg => '肉・魚を含む';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '食事スタイルに合わない$countString品を非表示中',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => 'すべて表示';

  @override
  String get dietShowingAll => 'すべての食品を表示中';

  @override
  String get dietHideAgain => '非表示に戻す';

  @override
  String get dietNoMatchesTitle => '食事スタイルに合う食品がありません';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '「$query」に一致する食品が$countString品ありますが、食事スタイルに合いません。',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '朝食の献立を立てる',
      'lunch': '昼食の献立を立てる',
      'dinner': '夕食の献立を立てる',
      'other': '間食の献立を立てる',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => 'この日の献立の合計';

  @override
  String get foodPlanRepeat => '献立に入れる日';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return '毎週$weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return '$dateのみ';
  }

  @override
  String foodPlanSave(String kcal) {
    return '献立に保存 · $kcal kcal';
  }

  @override
  String get foodPlanTooBig => 'このお皿は献立に入れるには多すぎます。食品をいくつか外してください。';

  @override
  String get foodPlanPastDay => '過ぎた日は変更できません。';

  @override
  String get foodPlanDiscardTitle => 'この変更を破棄しますか？';

  @override
  String get foodPlanDiscardBody => '献立は元のままです。';

  @override
  String get planTitle => '献立';

  @override
  String planWeekLabel(int week, String range) {
    return '第$week週 · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from〜$to';
  }

  @override
  String get planPreviousWeek => '前の週';

  @override
  String get planNextWeek => '次の週';

  @override
  String get planMoreOptions => 'その他のオプション';

  @override
  String get planCopyDay => 'この日をコピー';

  @override
  String get planTemplates => 'テンプレート';

  @override
  String get planClearDay => 'この日をクリア';

  @override
  String get planUseWeekly => '毎週の献立に戻す';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal/$kcalTarget kcal · 食物繊維$fibre/${fibreTarget}g';
  }

  @override
  String get planChangedToday => '今日だけ変更';

  @override
  String get planChangedThisDay => 'この日だけ変更';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '朝食の献立を立てる',
      'lunch': '昼食の献立を立てる',
      'dinner': '夕食の献立を立てる',
      'other': '間食の献立を立てる',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => '献立なし';

  @override
  String get planCopyToDays => 'ほかの日にコピー';

  @override
  String get planClearThisDay => 'この日だけクリア';

  @override
  String planClearEveryWeek(String weekday) {
    return '毎週$weekdayの分をクリア';
  }

  @override
  String planMealCleared(String meal) {
    return '$mealをクリアしました';
  }

  @override
  String planDayCleared(String day) {
    return '$dayをクリアしました';
  }

  @override
  String planBackToWeekly(String day) {
    return '$dayは毎週の献立に戻りました';
  }

  @override
  String get planRepeatsNote => '献立は毎週くり返されます。食事をタップすると変更できます。';

  @override
  String planItemCounted(String qty, String food) {
    return '$food ×$qty';
  }

  @override
  String get planEmptyTitle => '献立は一度立てればOK';

  @override
  String get planEmptyBody => '献立は毎週くり返され、どの日も個別に変更できます。';

  @override
  String get planEmptyStart => '今日の献立を立てる';

  @override
  String get planEmptyTemplate => 'テンプレートから始める';

  @override
  String get planEmptyMyMeals => '保存した食事（マイメニュー）からも選べます。';

  @override
  String planClearDayTitle(String day) {
    return '$dayをクリアしますか？';
  }

  @override
  String planClearDayBody(String weekday) {
    return 'この日だけクリアしますか？それとも毎週の献立の$weekdayをクリアしますか？';
  }

  @override
  String get planClearOnlyThisDate => 'この日だけ';

  @override
  String planCopyDayTitle(String day) {
    return '$dayをコピー';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '$dayの朝食をコピー',
      'lunch': '$dayの昼食をコピー',
      'dinner': '$dayの夕食をコピー',
      'other': '$dayの間食をコピー',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => 'コピー先';

  @override
  String get planCopyRepeat => 'くり返し';

  @override
  String get planCopyEveryWeek => '毎週';

  @override
  String get planCopyOnlyDates => '選んだ日だけ';

  @override
  String get planCopyReplaces => 'コピー先の日の献立は置き換わります。';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日にコピー',
      zero: 'コピー',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日にコピーしました',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => 'この日にはまだ献立がありません。';

  @override
  String planDayPast(String day) {
    return '$day、過去の日';
  }

  @override
  String get planTemplatesEmpty => '気に入った週を保存すれば、いつでもまた適用できます。';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count食',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => '適用';

  @override
  String get planTemplateRename => '名前を変更';

  @override
  String get planTemplateSaveWeek => 'この週をテンプレートに保存';

  @override
  String planTemplateDefaultName(String date) {
    return '$dateの週';
  }

  @override
  String get planTemplateName => 'テンプレート名';

  @override
  String get planTemplateNameRequired => '名前を入力してください';

  @override
  String planTemplateLimit(int count) {
    return 'テンプレートは$count件まで保存できます。新しく保存するには、1件削除してください。';
  }

  @override
  String get planTemplateEmptyWeek => '保存するには、この週にいくつか献立を立てましょう。';

  @override
  String planTemplateApplyTitle(String name) {
    return '「$name」を適用しますか？';
  }

  @override
  String get planTemplateApplyBody => '毎週の献立が置き換わります。過ぎた日はそのままです。';

  @override
  String get planTemplateResetChanged => '個別に変更した日もリセット';

  @override
  String planTemplateApplied(String name) {
    return '「$name」を適用しました';
  }

  @override
  String planTemplateDeleted(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get planPlannedTag => '予定';

  @override
  String get planAteThis => '食べた';

  @override
  String get planChange => '変更';

  @override
  String planLogMeal(String meal) {
    return '$mealを献立どおりに記録';
  }

  @override
  String get planInvite => '献立は一度立てれば、毎週くり返されます';

  @override
  String get planInviteAction => '献立を開く';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return '献立どおりに食べる · $done/$total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '次は$meal：$foods';
  }

  @override
  String get todayQuestPlanDone => '献立の食事をすべて記録しました';

  @override
  String todayQuestPlanLog(String meal) {
    return '$mealを献立どおりに記録';
  }

  @override
  String get groceryTitle => '買い物リスト';

  @override
  String get groceryThisWeek => '今週';

  @override
  String get groceryNextWeek => '来週';

  @override
  String get groceryToBuy => '買うもの';

  @override
  String get groceryToCook => '作るもの';

  @override
  String get groceryMine => 'マイアイテム';

  @override
  String groceryTicked(int done, int total) {
    return 'チェック済み $done/$total';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count食',
    );
    return '$_temp0';
  }

  @override
  String groceryTimes(String count) {
    return '×$count';
  }

  @override
  String groceryKg(String value) {
    return '${value}kg';
  }

  @override
  String groceryLitres(String value) {
    return '${value}L';
  }

  @override
  String get groceryAddHint => 'アイテムを追加';

  @override
  String get groceryAmountHint => '量';

  @override
  String get groceryAdd => 'リストに追加';

  @override
  String groceryRemove(String name) {
    return '$nameを削除';
  }

  @override
  String get groceryEmpty => 'この週の献立はまだありません。';

  @override
  String groceryNoteToday(String sunday) {
    return '献立をもとに、今日から$sundayまでの分です。量は切り上げています。';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return '献立をもとに、$mondayから$sundayまでの分です。量は切り上げています。';
  }

  @override
  String get groceryCopy => 'コピー';

  @override
  String get groceryCopied => '買い物リストをコピーしました';

  @override
  String get groceryLoading => 'リストを準備しています';

  @override
  String get healthDietTitle => '食事スタイル';

  @override
  String get healthDietEverything => '制限なし';

  @override
  String get healthDietEgg => 'ベジタリアン（卵OK）';

  @override
  String get healthDietVeg => 'ベジタリアン';

  @override
  String get healthDietNote => '合わないライブラリの食品を非表示にします。検索中は「すべて表示」もできます。';

  @override
  String get healthDietAppliesNow => 'すぐに反映';

  @override
  String get healthReminderTitle => '食事のリマインダー';

  @override
  String get healthReminderSwitch => '食事の時間にお知らせ';

  @override
  String get healthReminderNote => 'その食事が献立にあり、まだ記録していないときだけ。';

  @override
  String get healthReminderOff => 'オフ';

  @override
  String healthReminderTimeFor(String meal) {
    return '$mealのリマインダー時刻';
  }

  @override
  String healthReminderFor(String meal) {
    return '$mealのリマインダー';
  }

  @override
  String get healthSettingsTitle => '健康の設定';
}
