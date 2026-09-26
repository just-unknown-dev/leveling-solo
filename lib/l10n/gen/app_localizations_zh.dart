// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => '取消';

  @override
  String get commonDelete => '删除';

  @override
  String get commonSave => '保存';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonAdd => '添加';

  @override
  String get commonDone => '完成';

  @override
  String get commonClose => '关闭';

  @override
  String get commonRetry => '重试';

  @override
  String get commonConfirm => '确认';

  @override
  String get commonNotNow => '以后再说';

  @override
  String get commonAllow => '允许';

  @override
  String get commonToday => '今天';

  @override
  String get commonYesterday => '昨天';

  @override
  String commonLevel(int level) {
    return '等级 $level';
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
    return '$value 千卡';
  }

  @override
  String commonGrams(int value) {
    return '$value 克';
  }

  @override
  String commonMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => '出了点问题，请重试。';

  @override
  String get dashboardFocusLanesTitle => '专注领域';

  @override
  String get dashboardFocusLanesSubtitle => '选出今天最需要关注的领域，其余领域同步推进。';

  @override
  String dashboardWelcomeBack(String name) {
    return '欢迎回来，$name';
  }

  @override
  String get dashboardDefaultName => '勇者';

  @override
  String get dashboardHeaderTagline => '更轻盈的工作台，助你在每个领域积蓄动力。';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name 距离 $nextLevel 级只差 $xpLeft XP。在任一领域再发力一次，马上就能升级。';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return '所有领域全线达标，$name。$level 级火力全开——距下一个里程碑还有 $xpLeft XP。趁着余力，再深入一步。';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return '今日习惯已全部完成，$name。再记录 $kcalLeft 千卡即可完成健康领域——$level 级还有 $xpLeft XP 等你拿。';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return '习惯已稳稳拿下，$name。让财务领域转正，XP 就到手了——距 $nextLevel 级还差 $xpLeft XP。';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return '习惯已全部完成，$name。开启一个自定义任务，推进第四个领域，加速这 $xpLeft XP 的攀升。';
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
      other: '还剩 $remaining 个习惯',
    );
    return '$_temp0，$name。$level 级距下一级还有 $xpLeft XP——清空今日清单，让势头带动其他领域。';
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
      other: '$remaining 个习惯',
    );
    return '$name 今天还有 $_temp0未完成。在 $level 级，每一次坚持都会让 XP 增长——还差 $xpLeft XP。';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return '扭转本月局面吧，$name——财务缺口是眼下最明显的突破口。距 $nextLevel 级还差 $xpLeft XP，一旦趋势转正，各领域指标都会快速复利增长。';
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
      other: '已完成 $count 个里程碑',
    );
    return '$_temp0，$name。在坚持习惯的同时推进任务线——$level 级还剩 $xpLeft XP。';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '$name 目前 $level 级，距下一级还差 $xpLeft XP——今天的关键是在每个领域稳稳执行。一次一个，逐个叠加。';
  }

  @override
  String get dashboardSnapshotTitle => '概览';

  @override
  String get dashboardSnapshotSubtitle => '快速了解各个系统的当前进展。';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '今日已完成 $completed/$total';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '已记录 $consumed/$target 千卡';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '本月净额 $amount';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '$quests 个进行中的任务',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '已完成 $milestones 个里程碑',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '净额 $amount';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务进行中',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => '所有习惯已完成';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return '完成：$habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '今日已完成 $completed/$total';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天还剩 $count 个习惯',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => '规划明天的习惯清单';

  @override
  String get dashboardTaskCompleteRemainingHabits => '完成剩余的所有习惯';

  @override
  String get dashboardTaskCalorieTargetReached => '热量目标已达成';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return '再记录约 $kcal 千卡';
  }

  @override
  String get dashboardTaskNoFoodYet => '今天还没有饮食记录';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天已记录 $count 条饮食',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity => '记录今天的第一次运动';

  @override
  String dashboardTaskActivityStreak(int count) {
    return '运动打卡：今天已记录 $count 次';
  }

  @override
  String get dashboardTaskMovementSubtitle => '坚持记录运动，健康 XP 持续累积';

  @override
  String get dashboardTaskLogFirstTransaction => '记下今天的第一笔账';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天：已记录 $count 笔账',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle => '每天记账，预算才更准确';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind：$label';
  }

  @override
  String get dashboardTaskStayInSurplus => '本月保持结余';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return '再补回 $amount 即可收支平衡';
  }

  @override
  String get dashboardTaskCreateQuest => '为今天创建一个任务';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return '推进：$quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个进行中的任务',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone => '完成一个未完成的里程碑';

  @override
  String get dashboardTaskAllMilestonesComplete => '所有里程碑已完成';

  @override
  String get dashboardTaskAddMilestones => '为你的任务添加里程碑';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '累计完成 $count 个里程碑',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已完成 $completed/$total 项',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => '进入领域';

  @override
  String get financeKindIncome => '收入';

  @override
  String get financeKindExpense => '支出';

  @override
  String get financeKindTransfer => '储蓄';

  @override
  String get financeCategorySalary => '工资';

  @override
  String get financeCategoryBusiness => '经营';

  @override
  String get financeCategoryInvestment => '投资';

  @override
  String get financeCategoryGift => '礼金';

  @override
  String get financeCategoryFood => '餐饮';

  @override
  String get financeCategoryHousing => '住房';

  @override
  String get financeCategoryTransport => '交通';

  @override
  String get financeCategoryBills => '账单';

  @override
  String get financeCategoryShopping => '购物';

  @override
  String get financeCategoryHealth => '医疗';

  @override
  String get financeCategoryFun => '娱乐';

  @override
  String get financeCategoryEducation => '教育';

  @override
  String get financeCategoryOther => '其他';

  @override
  String get financeCategorySavings => '储蓄与投资';

  @override
  String get financeTitle => '财务';

  @override
  String get financeSettingsTitle => '预算与货币';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category支出已超出上限（$spent / $cap）。';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category支出接近上限（$spent / $cap）。';
  }

  @override
  String get financeAlertSpendingAboveIncome => '本月支出已超过收入。';

  @override
  String financeAlertLockedCategory(String category, int level) {
    return '$category支出属于 $level 级——可能会拖慢本级目标的进度。';
  }

  @override
  String financeLevelCardTitle(int level) {
    return '财富之路 · 等级 $level';
  }

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '每月至少 $days 天记账',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return '至少留存 $percent% 的收入';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return '每月至少存下 $amount';
  }

  @override
  String get financeCriteriaCaps => '所有类别均不超上限';

  @override
  String get financeCriteriaTransfer => '将资金转入储蓄或投资';

  @override
  String get financeCriteriaPassiveIncome => '投资收益可覆盖一个月的必要开支';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '升至 $level 级：需连续 $months 个月做到',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return '你的第一个完整月份将计入考核——将于$month初核查。';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已连续 $count/$total 个月达标（上次核查：$date）。',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return '财富等级提升！当前为 $level 级。';
  }

  @override
  String financeClaimLevel(int level) {
    return '晋升 $level 级';
  }

  @override
  String financeCreditStatus(String status) {
    return '信贷——$status';
  }

  @override
  String financeDebitStatus(String status) {
    return '支出——$status';
  }

  @override
  String get financeBreakdownTitle => '支出去向';

  @override
  String get financeAllTags => '全部标签';

  @override
  String get financeNoSpendingThisMonth => '本月还没有支出记录。';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount（$percent%）';
  }

  @override
  String get financeTopSpendingTags => '支出最多的标签';

  @override
  String get financeIncomeVsSpending => '收入与支出';

  @override
  String financeSummaryTitle(String month) {
    return '$month · 结余';
  }

  @override
  String get financePreviousMonth => '上个月';

  @override
  String get financeNextMonth => '下个月';

  @override
  String get financeStatIncome => '收入';

  @override
  String get financeStatSpent => '支出';

  @override
  String get financeStatSaved => '储蓄 / 投资';

  @override
  String get financeSpendingBudget => '支出预算';

  @override
  String get financeSavingsGoal => '储蓄目标';

  @override
  String get financeBackToThisMonth => '回到本月';

  @override
  String get financeDeleteTransactionTitle => '删除这笔账？';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount。它获得的 XP 也会一并移除。';
  }

  @override
  String get financeNoTransactions => '还没有记账记录。';

  @override
  String financeNoTransactionsForTag(String tag) {
    return '没有找到标签“$tag”的记录。';
  }

  @override
  String get financeCurrencyDetectFailed => '无法根据设备地区识别货币，请在下方选择。';

  @override
  String financeCurrencySetFromRegion(String code) {
    return '已根据设备地区将货币设为 $code。';
  }

  @override
  String get financeMonthlySpendingBudget => '每月支出预算';

  @override
  String get financeMonthlySavingsGoal => '每月储蓄目标';

  @override
  String get financeSavingsAboveBudgetWarning => '你的储蓄目标高于支出预算——请再核对一下。';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return '货币 · $code（$symbol）';
  }

  @override
  String get financeCurrencyChangeNote => '更改后仅重新标注目标金额——过往账目仍保留记账时的货币。';

  @override
  String get financeUseDeviceRegion => '使用设备地区';

  @override
  String get financeAddTransactionTitle => '记一笔';

  @override
  String get financeTransferExplainer => '转入储蓄、存款或投资的钱。这不算支出——它会计入你留住的钱。';

  @override
  String get financeAmountLabel => '金额';

  @override
  String get financeAmountWholeError => '请输入整数金额';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: '请输入最多 $digits 位小数的金额',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => '请输入大于零的金额';

  @override
  String get financeCategoryLabel => '类别';

  @override
  String get financeSubcategoryLabel => '子类别';

  @override
  String get financePopularTags => '常用标签';

  @override
  String get financeCustomTagLabel => '自定义标签';

  @override
  String get financeCustomTagHint => '例如：团队午餐';

  @override
  String get financeNoteLabel => '备注（可选）';

  @override
  String get financeNoteHint => '例如：和同事吃午饭';

  @override
  String get financeAddIncome => '添加收入';

  @override
  String get financeAddExpense => '添加支出';

  @override
  String get financeAddSavings => '添加储蓄';

  @override
  String financeCategoryLockedTooltip(int level) {
    return '属于 $level 级';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category是 $level 级类别';
  }

  @override
  String get financeCapReachedTitle => '已达每月上限';

  @override
  String financeLockedCategoryBody(int level) {
    return '在 $level 级，财富之路以必要开支为重点。记录这笔完全可以——只是会影响本级的目标。';
  }

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '在 $level 级，$category的每月上限为 $cap，这笔记录会超出上限。控制在上限以内是晋升下一级的条件之一。';
  }

  @override
  String get financeCapReview => '返回修改';

  @override
  String get financeCapLogAnyway => '仍然记录';

  @override
  String get financeEnterValidAmount => '请输入有效金额';

  @override
  String get financeOnboardingLabel => '财务入门';

  @override
  String get financeOnboardingHeadline => '60 秒设定你的财务起点';

  @override
  String get financeOnboardingIntro =>
      '起始等级按月收入（60%）和银行余额（40%）加权计算，并根据你所在地的购买力进行调整。它只决定你的起点——之后的每一级都要靠你记录的月份来赢得。';

  @override
  String get financeOnboardingCurrencyChanged => '货币已更改。请重新输入收入和余额，以更新推荐的起始等级。';

  @override
  String get financeChooseCurrency => '选择你的货币';

  @override
  String get financeMonthlyIncome => '月收入';

  @override
  String get financeMonthlyIncomeHint => '例如：10,000';

  @override
  String get financeBankBalance => '当前银行余额';

  @override
  String get financeBankBalanceHint => '例如：120,000';

  @override
  String get financeOnboardingStart => '开启我的理财之旅';

  @override
  String get financeOnboardingSkip => '暂时跳过（从 1 级开始）';

  @override
  String get financeOnboardingNextLevelsNote =>
      '后续等级根据你记录的月份来获得：记账情况、储蓄率以及是否控制在上限以内。';

  @override
  String get habitsScreenTitle => '习惯';

  @override
  String get habitsNewHabitButton => '新建习惯';

  @override
  String get habitsTodaysMomentum => '今日进度';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '今日应完成 $total 个习惯，已完成 $done 个',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle => '从一个简单到不可能失败的习惯开始';

  @override
  String get habitsEmptyBody => '把它缩小到 2 分钟以内。坚持胜过强度。';

  @override
  String get habitsDetailTitle => '习惯';

  @override
  String get habitsNotFound => '找不到该习惯';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return '等级 $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': '当前连续打卡（周）',
      'other': '当前连续打卡（天）',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': '最长连续打卡（周）',
      'other': '最长连续打卡（天）',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => '等级进度';

  @override
  String get habitsMaxLevelNote => '已满级——守住你的连续打卡。';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 周',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack => '升级了！新挑战已解锁。';

  @override
  String habitsLevelUpButton(int level) {
    return '升至 Lv$level';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return '已连续错过两次——降至 Lv$level';
  }

  @override
  String habitsDropLevelButton(int level) {
    return '降至 Lv$level';
  }

  @override
  String get habitsIfThenTitle => '“如果—就”备用计划';

  @override
  String get habitsCompleteForToday => '完成今日打卡';

  @override
  String get habitsCompletedToday => '今日已完成 ✓';

  @override
  String get habitsArchiveHabit => '归档习惯';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return '降至 $level 级？';
  }

  @override
  String get habitsDropLevelDialogBody =>
      '坚持得住的小习惯，胜过总被跳过的大习惯。等级进度将重新开始，已获得的 XP 会保留。';

  @override
  String get habitsDropLevelConfirm => '降一级';

  @override
  String get habitsLevelPathTitle => '等级之路';

  @override
  String get habitsEditorTitleNew => '新建习惯';

  @override
  String get habitsEditorTitleEdit => '编辑习惯';

  @override
  String get habitsNameLabel => '习惯名称';

  @override
  String get habitsNameHint => '例如：起床后做 1 个俯卧撑';

  @override
  String get habitsNameRequired => '给它起个名字';

  @override
  String get habitsCategoryLabel => '类别';

  @override
  String get habitsScheduleLabel => '频率';

  @override
  String get habitsScheduleDaily => '每天';

  @override
  String get habitsSchedulePerWeek => '每周几次';

  @override
  String get habitsScheduleWeekdays => '指定星期';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '每周 $times 次',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne => '每个习惯都从 1 级开始——坚持下去就能升级。';

  @override
  String get habitsTargetMinutesLabel => '目标时长（分钟）';

  @override
  String get habitsAnchorLabel => '锚点（习惯叠加）';

  @override
  String get habitsAnchorHint => '在我倒好早晨的咖啡之后……';

  @override
  String get habitsIfThenLabel => '“如果—就”备用计划';

  @override
  String get habitsIfThenHint => '如果我在旅行，就做 10 个徒手深蹲。';

  @override
  String get habitsAddReminder => '添加提醒';

  @override
  String habitsReminderAt(String time) {
    return '提醒时间：$time';
  }

  @override
  String get habitsSaveChanges => '保存更改';

  @override
  String get habitsCreateHabit => '创建习惯';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Lv$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续打卡 $count 天',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续打卡 $count 周',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · 休息日';
  }

  @override
  String get habitsReadyToLevelUp => '可以升级了';

  @override
  String get habitsNudgeMissedTwice => '已连续错过两次——降一级，别放弃。';

  @override
  String get habitsNudgeMissedOnce => '错过一次——别再错过第二次。';

  @override
  String get habitsHistoryTitle => '历史记录';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '最近 $weeks 周完成 $done 次',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => '已完成';

  @override
  String get habitsLegendNotDone => '未完成';

  @override
  String get habitsLegendRestDay => '休息日';

  @override
  String get habitsScheduleEveryDay => '每天';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '连续 $periods 周达到每周 $times 次。允许错过一次；连续错过两次将重置进度。',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '连续完成 $periods 个计划日。允许错过一次；连续错过两次将重置进度。',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '连续 $periods 天完成。允许错过一次；连续错过两次将重置进度。',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => '健身';

  @override
  String get habitsCategoryLearning => '专注与学习';

  @override
  String get habitsCategoryMindfulness => '正念';

  @override
  String get habitsCategoryOrganization => '整理收纳';

  @override
  String get habitsLevel1Title => '微习惯';

  @override
  String get habitsLevel1Goal => '不靠意志力，建立身份认同。2 分钟以内。';

  @override
  String get habitsLevel1Activity => '把习惯缩到最小——1 个俯卧撑、1 页书、3 次呼吸、收拾 1 件物品。';

  @override
  String get habitsLevel2Title => '锚定与叠加';

  @override
  String get habitsLevel2Goal => '把一个 5-10 分钟的习惯绑定到已有的日常惯例上。';

  @override
  String get habitsLevel2Activity => '使用习惯叠加：“在我【锚点】之后，我会【新习惯】。”5-10 分钟。';

  @override
  String get habitsLevel3Title => '深度专注时段';

  @override
  String get habitsLevel3Goal => '扩展为 20-30 分钟、有意义且不受打扰的专注时段。';

  @override
  String get habitsLevel3Activity => '守住一段 20-30 分钟的计时专注，开始计时前先关闭通知。';

  @override
  String get habitsLevel4Title => 'Boss 战';

  @override
  String get habitsLevel4Goal => '借助记录和“如果—就”备用计划，全面扩展到完整规模。';

  @override
  String get habitsLevel4Activity =>
      '完成一次完整的 45-60 分钟练习。加上“如果—就”计划，让习惯经得起任何混乱。';

  @override
  String get habitsReminderTitle => '保持连续打卡 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName——$levelTitle';
  }

  @override
  String get habitsRemoveReminder => '移除提醒';

  @override
  String get healthTitle => '健康';

  @override
  String get healthDailyTargets => '每日目标';

  @override
  String get healthTodaysNutrition => '今日营养';

  @override
  String get healthCalories => '热量';

  @override
  String get healthProtein => '蛋白质';

  @override
  String get healthCarbs => '碳水';

  @override
  String get healthFat => '脂肪';

  @override
  String get healthAddFood => '添加食物';

  @override
  String get healthNoFoodToday => '今天还没有饮食记录。';

  @override
  String healthFoodEntrySummary(int calories, int protein) {
    return '$calories 千卡 · 蛋白质 $protein 克';
  }

  @override
  String healthActivityCardTitle(int level) {
    return '运动 · 等级 $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本周 $count 次',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$progress / $target 个达标日 · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return '运动等级提升！当前为 $level 级。';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return '升至 $level 级';
  }

  @override
  String get healthLogActivity => '记录运动';

  @override
  String get healthNoActivity => '还没有运动记录。';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes 分钟 · $intensity · $dateString';
  }

  @override
  String get healthFoodFromLibrary => '从食物库选择';

  @override
  String get healthFoodManual => '手动输入';

  @override
  String get healthMeal => '餐次';

  @override
  String get healthAddToLog => '添加到记录';

  @override
  String get healthSearchFoods => '搜索食物';

  @override
  String get healthRegionAll => '全部';

  @override
  String get healthFoodNoMatches => '没有匹配结果。切换到“手动输入”可添加自定义食物。';

  @override
  String get healthFoodPickRequired => '请选择一种食物，或使用“手动输入”';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '$calories 千卡 · 蛋白质 $protein 克 · $serving';
  }

  @override
  String get healthFoodName => '食物名称';

  @override
  String get healthFoodNameHint => '例如：烤鸡肉饭';

  @override
  String get healthFoodNameRequired => '给它起个名字';

  @override
  String get healthProteinGrams => '蛋白质（克）';

  @override
  String get healthCarbsGrams => '碳水（克）';

  @override
  String get healthFatGrams => '脂肪（克）';

  @override
  String get healthActivity => '运动类型';

  @override
  String get healthActivityLabelOptional => '名称（可选）';

  @override
  String get healthActivityLabelHint => '例如：晨间公园绕圈';

  @override
  String get healthDuration => '时长';

  @override
  String get healthSessionQualifies => '计入你的运动等级进度。';

  @override
  String healthSessionTip(int minutes) {
    return '提示：$minutes 分钟及以上才计入等级进度。';
  }

  @override
  String get healthIntensity => '强度';

  @override
  String get healthNotesOptional => '备注（可选）';

  @override
  String get healthLogSession => '记录本次运动';

  @override
  String get healthDailyCalories => '每日热量';

  @override
  String get healthDailyProtein => '每日蛋白质';

  @override
  String get healthSaveTargets => '保存目标';

  @override
  String get healthMealBreakfast => '早餐';

  @override
  String get healthMealLunch => '午餐';

  @override
  String get healthMealDinner => '晚餐';

  @override
  String get healthMealSnack => '加餐';

  @override
  String get healthActivityTypeWalking => '步行';

  @override
  String get healthActivityTypeRunning => '跑步';

  @override
  String get healthActivityTypeCycling => '骑行';

  @override
  String get healthActivityTypeSwimming => '游泳';

  @override
  String get healthActivityTypeStrength => '力量训练';

  @override
  String get healthActivityTypeMobility => '拉伸';

  @override
  String get healthActivityTypeSports => '体育运动';

  @override
  String get healthActivityTypeOther => '其他';

  @override
  String get healthIntensityLight => '轻度';

  @override
  String get healthIntensityModerate => '中等';

  @override
  String get healthIntensityVigorous => '高强度';

  @override
  String get healthRegionGlobal => '全球';

  @override
  String get healthRegionSouthAsian => '南亚';

  @override
  String get healthRegionEastAsian => '东亚';

  @override
  String get healthRegionMediterranean => '地中海';

  @override
  String get healthActivityLevel1Title => '打基础，养习惯';

  @override
  String get healthActivityLevel1Focus =>
      '打破久坐模式：每天步行 10-15 分钟，穿插“运动零食”，把活动融入日常。';

  @override
  String get healthActivityLevel1Rule => '活动满 7 个达标日，即可升级。';

  @override
  String get healthActivityLevel2Title => '建立有氧基础';

  @override
  String get healthActivityLevel2Focus => '每周 4-5 天快走 20-30 分钟；加入低冲击的游泳或骑行。';

  @override
  String get healthActivityLevel2Rule => '保持有氧基础，累计 14 个达标日。';

  @override
  String get healthActivityLevel3Title => '功能性力量';

  @override
  String get healthActivityLevel3Focus => '每周 2-3 天自重循环训练：深蹲、上斜俯卧撑、臀桥、平板支撑。';

  @override
  String get healthActivityLevel3Rule => '保持有氧 + 力量组合，累计 20 个达标日。';

  @override
  String get healthActivityLevel4Title => '健康优化区';

  @override
  String get healthActivityLevel4Focus => '每周 150 分钟中等强度有氧 + 2 次全身力量训练。';

  @override
  String get healthActivityLevel4Rule => '优化永无止境——守护好你的日常节奏。';

  @override
  String get appDataResetNotice => '无法读取此设备上的数据，因此已将其重置。如果你使用了账号，正在从备份中恢复你的进度。';

  @override
  String get appSaveFailedNotice => '你最近的更改无法保存到此设备。请检查剩余存储空间。';

  @override
  String get appStartingUp => '正在启动……';

  @override
  String get appStartupFailed => '启动失败';

  @override
  String get appUnknownError => '未知错误';

  @override
  String get appHabitNotFound => '找不到该习惯。';

  @override
  String get appQuestNotFound => '找不到该任务。';

  @override
  String get categoryFinances => '财务';

  @override
  String get categoryHealth => '健康';

  @override
  String get categoryHabits => '习惯';

  @override
  String get categoryCustom => '自定义';

  @override
  String get categoryFinancesTagline => '从稳定到富足';

  @override
  String get categoryHealthTagline => '饮食与运动';

  @override
  String get categoryHabitsTagline => '塑造身份，战胜阻力';

  @override
  String get categoryCustomTagline => '你的专属任务';

  @override
  String get rankAwakened => '觉醒者';

  @override
  String get rankSeeker => '探索者';

  @override
  String get rankAdept => '修行者';

  @override
  String get rankVeteran => '老将';

  @override
  String get rankElite => '精英';

  @override
  String get rankSovereign => '君主';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letter 级 · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return '$level 级时晋升 $letter 级';
  }

  @override
  String get sharedNotFoundTitle => '未找到';

  @override
  String get sharedPageNotFound => '此页面不存在。';

  @override
  String get sharedBackToDashboard => '返回主页';

  @override
  String get sharedLevelRingLabel => '等级';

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
    return '升级啦！你已达到 $level 级。';
  }

  @override
  String get notifyAllowRemindersTitle => '允许发送提醒？';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName 只会在你选定的时间发送你设置的提醒，不会发送其他任何内容。';
  }

  @override
  String get notifyPermissionDenied => '通知已关闭。你可以在系统设置中开启。';

  @override
  String get notifyChannelHabitsName => '习惯提醒';

  @override
  String get notifyChannelHabitsDescription => '提醒你保持连续打卡';

  @override
  String get authNeedsConnection => '账号功能需要联网，请稍后再试。';

  @override
  String get authGoogleFailed => 'Google 登录失败，请重试。';

  @override
  String get authInvalidEmail => '该邮箱地址似乎无效。';

  @override
  String get authWrongCredentials => '邮箱或密码错误。';

  @override
  String get authEmailInUse => '该邮箱已被其他账号使用。';

  @override
  String get authWeakPassword => '密码至少需要 6 个字符。';

  @override
  String get authRecentLogin => '请重新登录后继续。';

  @override
  String get authNetworkFailed => '网络未连接，请联网后重试。';

  @override
  String get authTooManyRequests => '尝试次数过多，请稍后再试。';

  @override
  String get authFailed => '身份验证失败。';

  @override
  String get authLocalHero => '本地勇者';

  @override
  String get authGuestHero => '访客勇者';

  @override
  String get authIntro => '登录后即可备份进度，并在你的所有设备上使用。你以访客身份记录的所有内容都会保留。';

  @override
  String get authContinueWithGoogle => '使用 Google 继续';

  @override
  String get authEmailLabel => '邮箱';

  @override
  String get authPasswordLabel => '密码';

  @override
  String get authPleaseWait => '请稍候……';

  @override
  String get authCreateAccount => '创建账号';

  @override
  String get authSignIn => '登录';

  @override
  String get authHaveAccount => '我已有账号';

  @override
  String get authCreateNewAccount => '创建新账号';

  @override
  String get authAccountsUnavailable => '账号功能暂时不可用。你可以继续使用应用——进度会保存在此设备上。';

  @override
  String get authContinueAsGuest => '以访客身份继续';

  @override
  String get profileTitle => '个人资料';

  @override
  String get profileDefaultName => '勇者';

  @override
  String get profileGuest => '访客';

  @override
  String get profileXpByCategory => '各领域 XP';

  @override
  String get profileAccountSubtitleSignedIn => '备份、退出登录、删除账号';

  @override
  String get profileAccountSubtitleGuest => '登录以备份你的进度';

  @override
  String get accountTitle => '账号与同步';

  @override
  String get accountDeleteTitle => '删除账号';

  @override
  String get accountSignInOrCreate => '登录或创建账号';

  @override
  String get accountSignOut => '退出登录';

  @override
  String get accountSignOutConfirmTitle => '退出登录？';

  @override
  String get accountSignOutConfirmBody => '你的进度会保留在账号中。此设备上的数据将被清除，并开始新的访客会话。';

  @override
  String get accountSignedOut => '已退出登录。';

  @override
  String get accountSignedIn => '已登录';

  @override
  String get accountBackedUpToAccount => '你的进度已备份到账号。';

  @override
  String get accountGuest => '访客';

  @override
  String get accountGuestCloudBody => '进度已备份到此访客会话。登录后，即使重装应用或更换设备也能保留。';

  @override
  String get accountGuestLocalTitle => '访客（仅限此设备）';

  @override
  String get accountGuestLocalBody => '进度保存在此设备上。';

  @override
  String get accountSyncOff => '同步已关闭——进度保存在此设备上。';

  @override
  String get accountSyncOffline => '当前离线——重新联网后将上传更改。';

  @override
  String get accountSyncing => '正在同步……';

  @override
  String get accountUpToDate => '已是最新。';

  @override
  String accountUpToDateAt(String time) {
    return '已是最新 · $time';
  }

  @override
  String get accountSyncError => '部分更改尚未上传——正在自动重试。';

  @override
  String get accountSyncNow => '立即同步';

  @override
  String get accountDeleteConfirmTitle => '删除账号和数据？';

  @override
  String get accountDeleteConfirmBody =>
      '这将从云端和此设备上永久删除你的账号及所有记录——习惯、健康、财务、任务和 XP。此操作无法撤销。';

  @override
  String get accountDeleteGoogleReauth => '你需要再次使用 Google 登录以确认。';

  @override
  String get accountConfirmPassword => '确认你的密码';

  @override
  String get accountDeleteForever => '永久删除';

  @override
  String get accountDeleted => '你的账号和数据已删除。';

  @override
  String get accountDeleteFailed => '删除失败，请重试。';

  @override
  String get accountDeleteDescription => '从云端和此设备上删除你的账号及你记录的所有数据。';

  @override
  String get accountDeleteButton => '删除账号和数据';

  @override
  String get privacyTitle => '隐私政策';

  @override
  String get questsScreenTitle => '自定义';

  @override
  String get questsEmptyHint => '还没有自定义任务。创建一个，开始赚取 XP 吧。';

  @override
  String get questsArchivedHeader => '已归档';

  @override
  String get questsNewQuestButton => '新建任务';

  @override
  String get questsSummaryTitle => '设计你自己的任务线';

  @override
  String get questsSummaryBody =>
      '创建一个个人目标，把每个等级拆分成若干里程碑，完成它们即可升级。完成全部五个等级，任务即告完成。';

  @override
  String get questsActiveQuestsStat => '进行中的任务';

  @override
  String get questsCompletedMilestonesStat => '已完成的里程碑';

  @override
  String questsCardStatusCompleted(int level) {
    return '已完成 · 等级 $level';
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
      other: '里程碑 $completed/$total',
    );
    return '等级 $level/$maxLevel · $_temp0';
  }

  @override
  String get questsDetailTitle => '任务详情';

  @override
  String get questsNotFound => '找不到该任务';

  @override
  String get questsDeleteDialogTitle => '删除任务？';

  @override
  String questsDeleteDialogBody(String title) {
    return '这将删除“$title”及其所有里程碑，以及它们获得的 XP。';
  }

  @override
  String questsLevelUpToast(int level) {
    return '任务升级！已达 $level 级——为本级添加里程碑吧。';
  }

  @override
  String get questsCompleteToast => '任务完成！🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return '等级 $level 里程碑';
  }

  @override
  String get questsAddMilestoneLabel => '添加里程碑';

  @override
  String get questsNoMilestonesHint => '本级还没有里程碑，请在上方添加。';

  @override
  String get questsEarlierLevelsHeader => '之前的等级';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '任务已于 $dateString 完成。';
  }

  @override
  String get questsFinalLevelRequirement => '最终等级：完成所有里程碑即可完成任务。';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return '完成 $level 级的所有里程碑，即可升至 $nextLevel 级。';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return '等级 $level/$maxLevel';
  }

  @override
  String get questsCompletedButton => '已完成';

  @override
  String get questsCompleteQuestButton => '完成任务';

  @override
  String get questsLevelUpButton => '升级';

  @override
  String get questsRestoreQuestButton => '恢复任务';

  @override
  String get questsArchiveQuestButton => '归档任务';

  @override
  String get questsDeleteQuestButton => '删除任务';

  @override
  String get questsRenameMilestoneTitle => '重命名里程碑';

  @override
  String get questsMilestoneTitleLabel => '里程碑名称';

  @override
  String get questsEditorEditTitle => '编辑任务';

  @override
  String get questsEditorNewTitle => '新建任务';

  @override
  String get questsTitleLabel => '任务名称';

  @override
  String get questsTitleHint => '例如：学会吉他独奏';

  @override
  String get questsTitleRequired => '给任务起个名字';

  @override
  String get questsDescriptionLabel => '描述';

  @override
  String get questsDescriptionHint => '成功是什么样子？';

  @override
  String get questsEditorMilestonesHelp => '全部完成即可升至 2 级。到达下一级时，再添加该级的里程碑。';

  @override
  String questsMilestoneNumberLabel(int number) {
    return '里程碑 $number';
  }

  @override
  String get questsOptionalHint => '可选';

  @override
  String get questsSaveChangesButton => '保存更改';

  @override
  String get questsCreateQuestButton => '创建任务';
}
