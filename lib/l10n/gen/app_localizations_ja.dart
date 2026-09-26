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
  String get commonDone => '完了';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonConfirm => '確認';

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
  String get dashboardFocusLanesTitle => 'フォーカスエリア';

  @override
  String get dashboardFocusLanesSubtitle =>
      '今日いちばん力を入れたいエリアを選び、ほかのエリアも並行して進めましょう。';

  @override
  String dashboardWelcomeBack(String name) {
    return 'おかえりなさい、$name';
  }

  @override
  String get dashboardDefaultName => '勇者';

  @override
  String get dashboardHeaderTagline => 'すべてのエリアで勢いをつけるための、シンプルなワークスペース。';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name、レベル$nextLevelまであと$xpLeft XPです。どのエリアでもひと押しすれば、すぐに到達できます。';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return '$name、すべてのエリアが順調です。レベル$levelは絶好調 — 次の節目まであと$xpLeft XP。余力を使って、さらに一歩踏み込みましょう。';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return '習慣はすべて完了です、$name。あと$kcalLeft kcal記録すれば健康エリアもクリア — レベル$levelで$xpLeft XPが待っています。';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return '習慣はばっちりです、$name。マネーエリアをプラスに転じればXPを獲得 — レベル$nextLevelまであと$xpLeft XP。';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return '習慣はクリアです、$name。カスタムクエストを始めて4つ目のエリアを進め、$xpLeft XPへの道のりを加速させましょう。';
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
      other: '習慣はあと$remaining個',
    );
    return '$_temp0、$name。レベル$levelから次のレベルまであと$xpLeft XP — 残りを片づけて、その勢いでほかのエリアも進めましょう。';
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
      other: '$remaining個の習慣',
    );
    return '$nameには今日まだ$_temp0が残っています。レベル$levelでは、一回一回の積み重ねがXPを増やします — あと$xpLeft XP。';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return '今月を立て直しましょう、$name — いま最も確実な一手は収支の赤字を埋めることです。レベル$nextLevelまであと$xpLeft XP。流れがプラスに転じれば、エリアの成果は一気に伸びます。';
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
      other: 'マイルストーンを$count個達成',
    );
    return '$_temp0、$name。習慣と並行してクエストを進め続けましょう — レベル$levelで残り$xpLeft XP。';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$nameはレベル$level。次のレベルまであと$xpLeft XP — 今日はすべてのエリアで着実に実行する日です。ひとつずつ積み上げましょう。';
  }

  @override
  String get dashboardSnapshotTitle => 'スナップショット';

  @override
  String get dashboardSnapshotSubtitle => '進行中の各エリアをひと目で確認できます。';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '今日は$completed/$total完了';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/$target kcal 記録済み';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '今月の収支 $amount';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '進行中のクエスト$quests件',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '達成したマイルストーン$milestones個',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '収支 $amount';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のクエストが進行中',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => 'すべての習慣を完了';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return '$habitを完了';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '今日は$completed/$total完了';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日の残りの習慣：$count個',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => '明日の習慣を計画する';

  @override
  String get dashboardTaskCompleteRemainingHabits => '残りの習慣をすべて完了する';

  @override
  String get dashboardTaskCalorieTargetReached => 'カロリー目標を達成';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return 'あと約$kcal kcalを記録';
  }

  @override
  String get dashboardTaskNoFoodYet => '今日の食事記録はまだありません';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日の食事記録：$count件',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity => '今日最初の運動を記録';

  @override
  String dashboardTaskActivityStreak(int count) {
    return '運動を継続中：今日$count件記録';
  }

  @override
  String get dashboardTaskMovementSubtitle => '運動を記録するほど健康XPが積み上がります';

  @override
  String get dashboardTaskLogFirstTransaction => '今日最初の取引を記録';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今日：$count件の取引を記録',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle => '毎日の記録で予算を正確に保てます';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind：$label';
  }

  @override
  String get dashboardTaskStayInSurplus => '今月は黒字をキープ';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return '$amountを取り戻して赤字を解消';
  }

  @override
  String get dashboardTaskCreateQuest => '今日のクエストを作成';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return '$questを進める';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '進行中のクエスト$count件',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone => '未完了のマイルストーンを1つ達成';

  @override
  String get dashboardTaskAllMilestonesComplete => 'すべてのマイルストーンを達成';

  @override
  String get dashboardTaskAddMilestones => 'クエストにマイルストーンを追加';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '達成したマイルストーン：累計$count個',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total タスク完了',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => 'エリアを開く';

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
  String get financeTitle => 'マネー';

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
  String financeAlertLockedCategory(String category, int level) {
    return '$categoryの支出はレベル$levelの項目です — このレベルの目標達成が遅れるかもしれません。';
  }

  @override
  String financeLevelCardTitle(int level) {
    return 'マネーパス · レベル$level';
  }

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
  String financeCreditStatus(String status) {
    return '借入・クレジット — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return '支出 — $status';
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
  String financeSummaryTitle(String month) {
    return '$month · 残ったお金';
  }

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
  String get financeDeleteTransactionTitle => '取引を削除しますか？';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount。この取引で獲得したXPも取り消されます。';
  }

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
  String financeCategoryLockedTooltip(int level) {
    return 'レベル$levelの項目';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$categoryはレベル$levelのカテゴリです';
  }

  @override
  String get financeCapReachedTitle => '月の上限に達しました';

  @override
  String financeLockedCategoryBody(int level) {
    return 'レベル$levelでは生活必需品に集中します。記録してもかまいません — このレベルの目標ではマイナスとして扱われるだけです。';
  }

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
  String get financeOnboardingLabel => 'マネーの初期設定';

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
  String get habitsTodaysMomentum => '今日の進捗';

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
  String get habitsCompletedToday => '今日は完了 ✓';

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
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週連続',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · 休息日';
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
  String get healthDailyTargets => '1日の目標';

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
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories kcal · タンパク質${protein}g';
  }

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
  String get healthFoodFromLibrary => 'ライブラリから';

  @override
  String get healthFoodManual => '手動入力';

  @override
  String get healthMeal => '食事';

  @override
  String get healthAddToLog => '記録に追加';

  @override
  String get healthSearchFoods => '食品を検索';

  @override
  String get healthRegionAll => 'すべて';

  @override
  String get healthFoodNoMatches => '該当なし。「手動入力」に切り替えると自由に追加できます。';

  @override
  String get healthFoodPickRequired => '食品を選ぶか、「手動入力」を使ってください';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories kcal · タンパク質${protein}g · $serving';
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
  String get healthRegionGlobal => '世界';

  @override
  String get healthRegionSouthAsian => '南アジア';

  @override
  String get healthRegionEastAsian => '東アジア';

  @override
  String get healthRegionMediterranean => '地中海';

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
  String get categoryCustom => 'カスタム';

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
  String get sharedBackToDashboard => 'ダッシュボードに戻る';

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
  String sharedLevelUpBanner(int level) {
    return 'レベルアップ！レベル$levelに到達しました。';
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
  String get profileGuest => 'ゲスト';

  @override
  String get profileXpByCategory => 'エリア別XP';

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
  String get questsScreenTitle => 'カスタム';

  @override
  String get questsEmptyHint => 'カスタムクエストはまだありません。作成してXPを獲得しましょう。';

  @override
  String get questsArchivedHeader => 'アーカイブ済み';

  @override
  String get questsNewQuestButton => '新しいクエスト';

  @override
  String get questsSummaryTitle => '自分だけのクエストラインを作ろう';

  @override
  String get questsSummaryBody =>
      '個人の目標を作成し、各レベルをマイルストーンに分け、それを達成してレベルアップさせましょう。5レベルでクエスト完了です。';

  @override
  String get questsActiveQuestsStat => '進行中のクエスト';

  @override
  String get questsCompletedMilestonesStat => '達成したマイルストーン';

  @override
  String questsCardStatusCompleted(int level) {
    return '完了 · レベル$level';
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
      other: 'マイルストーン $completed/$total',
    );
    return 'レベル$level/$maxLevel · $_temp0';
  }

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
  String get questsNoMilestonesHint => 'このレベルのマイルストーンはまだありません。上から追加してください。';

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
  String get questsRestoreQuestButton => 'クエストを復元';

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
  String get questsOptionalHint => '任意';

  @override
  String get questsSaveChangesButton => '変更を保存';

  @override
  String get questsCreateQuestButton => 'クエストを作成';
}
