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
  String get commonClose => '关闭';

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

    return '$valueString 千卡';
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
  String get financeCapReachedTitle => '已达每月上限';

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
  String get habitsCompletedToday => '今日已完成';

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
      zero: '还没有连续打卡',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续打卡 $count 周',
      zero: '还没有连续打卡',
    );
    return '$_temp0';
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
  String get categoryCustom => '任务';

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
  String get questsScreenTitle => '任务';

  @override
  String get questsArchivedHeader => '已归档';

  @override
  String get questsNewQuestButton => '新建任务';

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
  String get questsSaveChangesButton => '保存更改';

  @override
  String get questsCreateQuestButton => '创建任务';

  @override
  String get navToday => '今天';

  @override
  String get navHabits => '习惯';

  @override
  String get navHealth => '健康';

  @override
  String get navMoney => '财务';

  @override
  String get navQuests => '任务';

  @override
  String get undoAction => '撤销';

  @override
  String appRankGemLabel(String letter) {
    return '$letter 级';
  }

  @override
  String get appBackToToday => '返回今天';

  @override
  String get habitsDisciplineLabel => '自律';

  @override
  String habitsTodayDone(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return '完成“$name”';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name，今日已完成';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '本周已完成 $count 次',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '“$name”今日已完成';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '已归档“$name”';
  }

  @override
  String get habitsMoreOptions => '更多选项';

  @override
  String get habitsFewerTimesPerWeek => '减少每周次数';

  @override
  String get habitsMoreTimesPerWeek => '增加每周次数';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSubtitle => '主题、声音与伙伴';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeNight => '夜间';

  @override
  String get settingsThemeDay => '日间';

  @override
  String get settingsThemeHint => '“跟随系统”会根据设备的浅色或深色设置自动切换。';

  @override
  String get settingsFeedback => '声音与触感';

  @override
  String get settingsSound => '音效';

  @override
  String get settingsSoundHint => '完成一件事时，播放轻柔的提示音。';

  @override
  String get settingsSoundWebNote => '网页版暂不支持声音';

  @override
  String get settingsHaptics => '触感反馈';

  @override
  String get settingsHapticsHint => '点按和获得奖励时轻轻振动。';

  @override
  String get settingsCompanion => '伙伴';

  @override
  String settingsCompanionShow(String name) {
    return '显示 $name';
  }

  @override
  String settingsCompanionHint(String name) {
    return '$name 会在部分页面留下一句简短友好的话。';
  }

  @override
  String get settingsPipName => '伙伴的名字';

  @override
  String get settingsPipNameHelper => '输入完成后会自动保存。';

  @override
  String settingsPipNameSaved(String name) {
    return '那就叫 $name 吧。';
  }

  @override
  String get settingsAccountSection => '账号与隐私';

  @override
  String get profileStatus => '状态';

  @override
  String get profileLevelLabel => '等级';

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

    return '距 $level 级还差 $xpString XP';
  }

  @override
  String get profileXpByArea => '各领域 XP';

  @override
  String get profileBadges => '徽章';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned/$total';
  }

  @override
  String get profileBadgesSeeAll => '查看全部';

  @override
  String get profileBadgesEmpty => '再迈出一小步，就能获得你的第一枚徽章。';

  @override
  String get profileShop => '商店';

  @override
  String get profileShopSubtitle => '用光点给伙伴买些小礼物';

  @override
  String get achTitle => '成就';

  @override
  String achEarnedCount(int earned, int total) {
    return '已获得 $earned/$total';
  }

  @override
  String get achTitleHint => '部分徽章附带称号。点按一枚已获得的徽章，即可佩戴它的称号。';

  @override
  String achCurrentTitle(String title) {
    return '你的称号：$title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '获得于 $dateString';
  }

  @override
  String get achLocked => '未解锁';

  @override
  String achUnlocksTitle(String title) {
    return '称号：$title';
  }

  @override
  String get achWearing => '当前称号';

  @override
  String get achUseTitle => '佩戴称号';

  @override
  String get achRemoveTitle => '取下称号';

  @override
  String achTitleSet(String title) {
    return '你现在是“$title”。';
  }

  @override
  String get achTitleCleared => '已取下称号。';

  @override
  String get achTierBronze => '青铜';

  @override
  String get achTierSilver => '白银';

  @override
  String get achTierGold => '黄金';

  @override
  String get achTierPlatinum => '铂金';

  @override
  String get achFirstHabitName => '第一步';

  @override
  String get achStreak7Name => '稳扎稳打';

  @override
  String get achStreak30Name => '从未间断';

  @override
  String get achMeals50Name => '好好吃饭';

  @override
  String get achMoves25Name => '动起来';

  @override
  String get achSpends100Name => '记账达人';

  @override
  String get achMilestones10Name => '里程碑缔造者';

  @override
  String get achQuestCompleteName => '任务完成';

  @override
  String achRankName(String letter) {
    return '$letter 级';
  }

  @override
  String get achFirstBossName => '首战告捷';

  @override
  String get achBossHunterName => 'Boss 猎人';

  @override
  String get achFirstPlayName => '游戏时间';

  @override
  String get achFirstPurchaseName => '第一件宝物';

  @override
  String get achFullyGrownName => '完全长大';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成习惯 $count 次。',
      one: '第一次完成习惯。',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return '任意一个习惯连续打卡 $count 次。';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '记录 $count 餐。',
      one: '记录一餐。',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '记录 $count 次可获得 XP 的运动。',
      one: '记录一次可获得 XP 的运动。',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '记 $count 笔账。',
      one: '记一笔账。',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '达成 $count 个任务里程碑。',
      one: '达成一个任务里程碑。',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完成 $count 个任务。',
      one: '完成一个任务。',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return '达到 $level 级。';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '击败 $count 个每周 Boss。',
      one: '击败一个每周 Boss。',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在小树林里完成 $count 次奖励局。',
      one: '在小树林里完成一次奖励局。',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '在商店购买 $count 件物品。',
      one: '在商店购买一件物品。',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return '陪你的伙伴完全长大：达到 $level 级。';
  }

  @override
  String get achTitleSteady => '稳健者';

  @override
  String get achTitleUnbroken => '恒心者';

  @override
  String get achTitlePathfinder => '开拓者';

  @override
  String get achTitleBossbreaker => 'Boss 克星';

  @override
  String get achTitleBossHunter => 'Boss 猎人';

  @override
  String get achTitleGroveKeeper => '守林人';

  @override
  String get authOr => '或';

  @override
  String get authShowPassword => '显示密码';

  @override
  String get authHidePassword => '隐藏密码';

  @override
  String get authGuestNote => '你随时可以在个人资料中登录。';

  @override
  String get accountStatus => '账号';

  @override
  String get accountSync => '同步';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '还剩 $valueString 千卡';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '超出 $valueString 千卡';
  }

  @override
  String get healthMealsToday => '今日饮食';

  @override
  String get healthRecentSessions => '近期运动';

  @override
  String healthDeleteTooltip(String name) {
    return '删除“$name”';
  }

  @override
  String healthEntryRemoved(String name) {
    return '已删除“$name”';
  }

  @override
  String get healthRecentFoods => '最近';

  @override
  String healthStepDown(String amount) {
    return '减少 $amount';
  }

  @override
  String healthStepUp(String amount) {
    return '增加 $amount';
  }

  @override
  String get questsHudLabel => '任务线';

  @override
  String get questsPipIntro => '任务就是拆成小步骤的大目标。挑一个开始，或者自己创建一个。';

  @override
  String get questsStartWithHeader => '从这里开始';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps 个步骤',
    );
    return '共 $levels 级 · 第一级 $_temp0';
  }

  @override
  String get questsTemplateRunTitle => '跑完 10 公里';

  @override
  String get questsTemplateRunStep1 => '不停歇地跑完 2 公里';

  @override
  String get questsTemplateRunStep2 => '一周内跑步三次';

  @override
  String get questsTemplateRunStep3 => '定下你跑 10 公里的日子';

  @override
  String get questsTemplateReadTitle => '今年读完 12 本书';

  @override
  String get questsTemplateReadStep1 => '选好第一本书';

  @override
  String get questsTemplateReadStep2 => '连续一周，每天读 20 页';

  @override
  String get questsTemplateReadStep3 => '读完第一本书';

  @override
  String get questsTemplateFundTitle => '存下 3 个月的应急金';

  @override
  String get questsTemplateFundStep1 => '算出一个月的必要开支';

  @override
  String get questsTemplateFundStep2 => '开一个单独的储蓄账户';

  @override
  String get questsTemplateFundStep3 => '设置每月自动转账';

  @override
  String get questsCreateOwnButton => '创建自己的任务';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Lv$level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '里程碑 $done/$total',
      zero: '还没有里程碑',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => '已完成';

  @override
  String get questsCardReadyToLevelUp => '可以升级了';

  @override
  String get questsCardReadyToComplete => '可以完成了';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已完成 $done/$total 个里程碑',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => '等级';

  @override
  String get questsQuestMenuTooltip => '任务选项';

  @override
  String get questsMilestoneMenuTooltip => '里程碑选项';

  @override
  String get questsUnarchiveQuestButton => '取消归档';

  @override
  String get questsArchivedToast => '任务已归档';

  @override
  String get questsDeletedToast => '任务已删除';

  @override
  String get questsMilestoneDeletedToast => '里程碑已删除';

  @override
  String get questsArchivedNote => '此任务已归档。取消归档即可继续。';

  @override
  String get questsNoMilestonesYet => '本级还没有里程碑。';

  @override
  String questsMilestoneLimitHint(int max) {
    return '每级最多 $max 个里程碑。';
  }

  @override
  String get questsRenameMilestoneAction => '重命名';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return '移除里程碑 $number';
  }

  @override
  String get questsMilestoneRequired => '至少添加一个里程碑';

  @override
  String get financeMoneyPathLabel => '理财之路';

  @override
  String get financeTipsLabel => '小贴士';

  @override
  String get financeLevelGuideTitle => '信用卡、贷款与日常开销';

  @override
  String financeCardsLoansStatus(String status) {
    return '信用卡与贷款 · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return '日常开销 · $status';
  }

  @override
  String get financeNotSpentLabel => '结余';

  @override
  String get financeTransactionsTitle => '收支记录';

  @override
  String financeTransactionDeleted(String label) {
    return '已删除“$label”';
  }

  @override
  String get financeDateLabel => '日期';

  @override
  String get financeDateEarlier => '更早';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '最多可补记 $days 天前的账',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => '标签与备注';

  @override
  String get financeBaselineTitle => '设定你的起点';

  @override
  String get financeBaselineBody => '填写月收入和银行余额，找到你的起始等级。只需一分钟。';

  @override
  String get financeBaselineAction => '设定起点';

  @override
  String get financeOnboardingPrivacy => '你的数据只保存在你的设备和私人备份中。';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return '初始目标：每月支出不超过 $budget，储蓄 $savings。你可以随时修改。';
  }

  @override
  String get bossNameSnoozeSlime => '赖床史莱姆';

  @override
  String get bossNameDoomscrollWisp => '刷屏小精灵';

  @override
  String get bossNameClutterGolem => '杂物魔像';

  @override
  String get bossNameImpulseImp => '冲动小恶魔';

  @override
  String get bossFlavourSnoozeSlime => '它实在有点太爱按“再睡一会儿”了。';

  @override
  String get bossFlavourDoomscrollWisp => '每多一次“再刷一下”，它就更亮一分。';

  @override
  String get bossFlavourClutterGolem => '一堆从没被收拾好的东西，脾气倒是很好。';

  @override
  String get bossFlavourImpulseImp => '它总抓着钱币，去买你并不需要的东西。';

  @override
  String get bossSpriteSnoozeSlime => '赖床史莱姆，一只戴着睡帽、睡眼惺忪的史莱姆';

  @override
  String get bossSpriteDoomscrollWisp => '刷屏小精灵，一只被手机屏幕照亮的小精灵';

  @override
  String get bossSpriteClutterGolem => '杂物魔像，一堆由箱子和书本堆成的友善家伙';

  @override
  String get bossSpriteImpulseImp => '冲动小恶魔，一只抱着硬币的小恶魔';

  @override
  String get bossScreenLabel => '每周 Boss';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $count 天',
      one: '最后一天',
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
    return 'Boss 生命值 $hp/$max';
  }

  @override
  String bossRule(int cap) {
    return '本周记录的习惯、饮食、运动和收支都会对 Boss 造成伤害，完成任务和升级的伤害最高。Boss 每天最多承受 $cap 点伤害。';
  }

  @override
  String get bossLastHits => '最近攻击';

  @override
  String get bossNoHits => '还没有攻击。完成一个习惯或记录一餐，打出第一击吧。';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label，$damage 点伤害';
  }

  @override
  String get bossHitHabit => '完成习惯';

  @override
  String get bossHitMeal => '记录饮食';

  @override
  String get bossHitActivity => '运动';

  @override
  String get bossHitMoney => '记账';

  @override
  String get bossHitMilestone => '里程碑';

  @override
  String get bossHitLevelUp => '升级';

  @override
  String get bossHitQuest => '完成任务';

  @override
  String get bossHitOther => '进展';

  @override
  String get bossRewardTitle => '在周日前击败它';

  @override
  String bossRewardBody(int motes) {
    return '奖励 $motes 光点。击败第一个和第四个 Boss 时还能获得称号。';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return '已于$dateString击败';
  }

  @override
  String bossDefeatedBody(int motes) {
    return '为 Pip 的小树林赢得 +$motes 光点。新的 Boss 将在周一到来。';
  }

  @override
  String get bossDefeatedBadge => '已击败';

  @override
  String get bossLastWeekLabel => '上周';

  @override
  String bossLastWeekBeaten(String name) {
    return '你打败了$name。';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return '$name还剩 $hp 点 HP，溜走了。这周又是新的开始。';
  }

  @override
  String get shopScreenLabel => '商店';

  @override
  String get shopTitle => '给 Pip 的小礼物';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 光点',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => '配饰';

  @override
  String get shopTabDecorations => '装饰';

  @override
  String get shopHint => '光点来自 Pip 小树林里的奖励局、成就和每周 Boss，永远不会改变你的 XP。';

  @override
  String get shopUnfundedTitle => '有一件物品在等待光点';

  @override
  String shopUnfundedBody(String items) {
    return '$items是在另一台设备上购买的，当时光点不够。等你攒够光点，它就会自动解锁。';
  }

  @override
  String get shopStateWearing => '佩戴中';

  @override
  String get shopStateOwned => '已拥有';

  @override
  String get shopStateInGrove => '已摆放';

  @override
  String get shopStateHidden => '已收起';

  @override
  String shopStateLocked(String letter) {
    return '$letter 级解锁';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还差 $count 光点',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => '等待光点';

  @override
  String get shopItemBandana => '领巾';

  @override
  String get shopItemBell => '铃铛';

  @override
  String get shopItemCape => '披风';

  @override
  String get shopItemLeafWings => '叶子翅膀';

  @override
  String get shopItemLantern => '提灯';

  @override
  String get shopItemBook => '小书';

  @override
  String get shopItemLanternPost => '路灯';

  @override
  String get shopItemFlowerBed => '花坛';

  @override
  String get shopItemBench => '长椅';

  @override
  String get shopItemStonePath => '石板小径';

  @override
  String get shopItemStarMobile => '星星挂饰';

  @override
  String get shopItemKoi => '锦鲤';

  @override
  String get shopDescBandana => '一条柔软的领巾，陪你踏上小小的冒险。';

  @override
  String get shopDescBell => 'Pip 一跳，小铃铛就叮当作响。';

  @override
  String get shopDescCape => '一件短披风，献给勇敢的日子。';

  @override
  String get shopDescLeafWings => '两片像翅膀一样扇动的叶子。';

  @override
  String get shopDescLantern => '一盏小提灯，照亮晚归的路。';

  @override
  String get shopDescBook => '一本口袋书，陪你度过安静时光。';

  @override
  String get shopDescLanternPost => '小路旁的一盏暖光。';

  @override
  String get shopDescFlowerBed => '一片静静绽放的花。';

  @override
  String get shopDescBench => '可以坐下来歇一会儿的地方。';

  @override
  String get shopDescStonePath => '穿过草地的踏脚石。';

  @override
  String get shopDescStarMobile => '在微风中轻轻转动的小星星。';

  @override
  String get shopDescKoi => '一条悠闲又快乐的锦鲤，游在池塘里。';

  @override
  String get shopSlotNeck => '戴在颈间';

  @override
  String get shopSlotBack => '戴在背上';

  @override
  String get shopSlotHeld => 'Pip 拿在手里';

  @override
  String get shopDecorationNote => '摆放在 Pip 的小树林里';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip 戴着$item';
  }

  @override
  String shopBuyButton(int price) {
    return '用 $price 光点购买';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return '购买$item？';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return '需要 $price 光点，购买后还剩 $left 光点。';
  }

  @override
  String get shopBuyConfirm => '购买';

  @override
  String shopResultOk(String item) {
    return '$item归你啦！';
  }

  @override
  String get shopResultNotEnough => '光点还不够。';

  @override
  String shopResultRankLocked(String letter) {
    return '达到 $letter 级后解锁。';
  }

  @override
  String get shopResultAlreadyOwned => '你已经拥有它了。';

  @override
  String get shopResultUnknown => '商店里已经没有这件物品了。';

  @override
  String shopNotEnoughHint(int balance) {
    return '你有 $balance 光点。小树林里的奖励局和每周 Boss 能赚到更多。';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return '达到 $letter 级（等级 $level）即可购买。';
  }

  @override
  String shopWaitingHint(int price) {
    return '已在另一台设备上购买。攒够 $price 光点后即可解锁。';
  }

  @override
  String get shopLockedButton => '未解锁';

  @override
  String get shopWear => '戴上';

  @override
  String get shopTakeOff => '摘下';

  @override
  String shopWearReplaces(String item) {
    return 'Pip 会先摘下$item，再戴上这个。';
  }

  @override
  String get shopShowInGrove => '摆进小树林';

  @override
  String get shopHideFromGrove => '从小树林收起';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name，$mood，$form形态';
  }

  @override
  String get pipMoodNeutral => '平静';

  @override
  String get pipMoodHappy => '开心';

  @override
  String get pipMoodCheer => '欢呼';

  @override
  String get pipMoodThinking => '思考中';

  @override
  String get pipMoodSleepy => '困倦';

  @override
  String get pipFormSprout => '嫩芽';

  @override
  String get pipFormTwoLeaves => '双叶';

  @override
  String get pipFormBud => '花苞';

  @override
  String get pipFormBloom => '盛放';

  @override
  String get pipFormLeafCrown => '叶冠';

  @override
  String get pipFormCrown => '王冠';

  @override
  String pipNoticeHint(String name) {
    return '打开 $name 的小树林';
  }

  @override
  String get pipLineAllDone => '今天的都完成了，干得漂亮。';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '今天再完成 $count 个习惯，它们的连续打卡就能继续。',
      one: '今天再完成一个习惯，它的连续打卡就能继续。',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight => '夜深了。剩下的，明天再说吧。';

  @override
  String get pipLineMissedYesterday => '昨天错过了？错过一次没关系，只要别连着错过两次。';

  @override
  String get pipLineMealNotLogged => '今天还没有记录饮食。要记一餐吗？';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '距 $level 级还差 $xpString XP，就快到了。';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再升 $count 级，我就要进入下一个形态啦。',
      one: '再升一级，我就要进入下一个形态啦。',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay => '今天没有要做的习惯。休息也算数。';

  @override
  String get pipLineNewUser => '从一件小事开始吧，我会帮你记着。';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $count 个每日任务。小步也算数。',
      one: '还剩一个每日任务。小步也算数。',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$date · $weekday';
  }

  @override
  String todayGreetingMorning(String name) {
    return '早上好，$name';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return '下午好，$name';
  }

  @override
  String todayGreetingEvening(String name) {
    return '晚上好，$name';
  }

  @override
  String get todayGreetingMorningPlain => '早上好';

  @override
  String get todayGreetingAfternoonPlain => '下午好';

  @override
  String get todayGreetingEveningPlain => '晚上好';

  @override
  String get todayProfileTooltip => '个人资料';

  @override
  String get todayStatusLabel => '状态';

  @override
  String get todayLevelLabel => '等级';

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

    return '距 $level 级还差 $xpString XP';
  }

  @override
  String todayXpBarLabel(int level) {
    return '升至 $level 级的 XP 进度';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return '习惯：今日已完成 $done/$total';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '健康：今日已记录 $kcalString 千卡';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return '财务：本月净额 $amount';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '任务：$count 个进行中',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area：暂无';
  }

  @override
  String get todayDailyQuests => '每日任务';

  @override
  String todayQuestsProgress(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String get todayQuestsEmpty => '今天的清单是空的，享受这份清闲吧。';

  @override
  String get todayQuestMeal => '记录一餐';

  @override
  String todayQuestMove(int minutes) {
    return '运动 $minutes 分钟';
  }

  @override
  String get todayQuestSpend => '记录今日收支';

  @override
  String get todayQuestSetupHabit => '开始你的第一个习惯';

  @override
  String get todayQuestSetupHabitSubtitle => '一件每天都能做到的小事';

  @override
  String get todayQuestSetupQuest => '开启一个任务';

  @override
  String get todayQuestSetupQuestSubtitle => '把大目标拆成小步骤';

  @override
  String get todayQuestSetupMoney => '开始记账';

  @override
  String get todayQuestSetupMoneySubtitle => '大约只需一分钟';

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
    return '完成：$title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title，已完成';
  }

  @override
  String todayUndoAction(String title) {
    return '标记为未完成：$title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '“$title”已完成';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '“$title”已完成 · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get onboardingSkip => '跳过';

  @override
  String get onboardingBack => '返回';

  @override
  String get onboardingContinue => '继续';

  @override
  String onboardingMeetPip(String name) {
    return '你好，我是 $name。我会帮你记录进度，并温柔地提醒你。';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rank 级 · $form';
  }

  @override
  String get onboardingNameQuestion => '我该怎么称呼你？';

  @override
  String get onboardingNameHint => '你的名字';

  @override
  String get onboardingNameNote => '之后可以在个人资料中修改。';

  @override
  String onboardingFocusGreeting(String name) {
    return '很高兴认识你，$name。';
  }

  @override
  String get onboardingFocusQuestion => '你想在哪些方面努力？';

  @override
  String get onboardingFocusNote => '随意选择。你的每日任务会据此安排；都不选则包含全部。';

  @override
  String get onboardingHabitQuestion => '选一个入门习惯';

  @override
  String get onboardingHabitNote => '小，才是关键。你随时可以修改。';

  @override
  String get onboardingHabitStart => '从这个习惯开始';

  @override
  String get onboardingFinish => '出发吧';

  @override
  String get onboardingHabitRead => '读 10 页书';

  @override
  String get onboardingHabitWater => '喝一杯水';

  @override
  String get onboardingHabitWalk => '散步 10 分钟';

  @override
  String get onboardingHabitStretch => '拉伸 5 分钟';

  @override
  String get onboardingHabitMeditate => '冥想 5 分钟';

  @override
  String get onboardingHabitPlan => '规划明天';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · 每天 $minutes 分钟';
  }

  @override
  String get onboardingHabitCreateError => '无法添加该习惯。你可以稍后在“习惯”中添加。';

  @override
  String get groveHud => 'Pip 的小树林';

  @override
  String get groveTitle => '歇一会儿';

  @override
  String get groveSceneLabel => 'Pip 的小树林：一方池塘、一棵发光的树和每周告示板';

  @override
  String get groveHop => 'Pip 跳跳';

  @override
  String get groveHopHint => '在池塘边玩跳跃小游戏';

  @override
  String get groveBreathe => '呼吸';

  @override
  String get groveBreatheHint => '和 Pip 一起慢慢呼吸';

  @override
  String get groveBoss => '每周 Boss';

  @override
  String get groveBossHint => '查看本周的 Boss';

  @override
  String get groveShop => '商店';

  @override
  String get groveGames => '游戏';

  @override
  String get groveShopHint => '用光点购买装饰和配饰';

  @override
  String get grovePlaysTitle => '今日奖励局';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left/$max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return '今日剩余奖励局：$left/$max。今日已用：$used。';
  }

  @override
  String get grovePlaysBody =>
      '每完成一个每日任务，就能获得一次奖励局。游戏只会为 Pip 的小树林带来光点，从不带来 XP。';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 光点',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '光点',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => '正在保存本局……';

  @override
  String groveRewardEarned(int motes) {
    return '为 Pip 的小树林赢得 +$motes 光点';
  }

  @override
  String get groveRewardPractice => '练习局。完成一个每日任务，即可获得一次奖励局。';

  @override
  String groveRewardAllUsed(int max) {
    return '练习局。今天的 $max 次奖励局都已用完。';
  }

  @override
  String get groveBackToGrove => '返回小树林';

  @override
  String get grovePause => '暂停';

  @override
  String get grovePaused => '已暂停';

  @override
  String get groveResume => '继续';

  @override
  String get groveStartOver => '重新开始';

  @override
  String get hopHint => '轻点跳跃 · 长按跳得更高';

  @override
  String get hopGameLabel => 'Pip 跳跳。轻点跳跃，长按跳得更高。';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '还剩 $seconds 秒',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return '还剩 $left/$total 颗爱心';
  }

  @override
  String get hopTimeUp => '时间到！';

  @override
  String get hopOutOfHearts => '爱心用完了';

  @override
  String get hopScore => '得分';

  @override
  String get hopMotes => '光点';

  @override
  String get hopPads => '荷叶';

  @override
  String get hopBest => '最佳';

  @override
  String get hopNewBest => '新纪录！';

  @override
  String get hopPlayAgain => '再玩一次';

  @override
  String get breatheHud => '和 Pip 一起呼吸';

  @override
  String get breathePattern => '箱式呼吸 · 4-4-4-4';

  @override
  String get breathePatternLabel => '箱式呼吸：吸气、屏息、呼气、屏息，各 4 秒';

  @override
  String get breatheGetReady => '准备';

  @override
  String get breatheIn => '吸气';

  @override
  String get breatheHold => '屏息';

  @override
  String get breatheOut => '呼气';

  @override
  String breatheCycle(int current, int total) {
    return '第 $current/$total 次呼吸';
  }

  @override
  String get breatheHint => '吸气时，按住屏幕任意位置。\n松开手指，开始呼气。';

  @override
  String breatheCountsToward(String habit) {
    return '完成后计入“$habit”';
  }

  @override
  String get breatheFinishedTitle => '做得很好';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '和 Pip 一起做了 $count 次缓慢的呼吸。',
      one: '和 Pip 一起做了一次缓慢的呼吸。',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return '将“$habit”标记为完成';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '“$habit”今日已完成';
  }

  @override
  String get breatheAgain => '再来一次';

  @override
  String get celebrateLevelUp => '升级';

  @override
  String get celebrateLevel => '等级';

  @override
  String celebrateLevelShort(int level) {
    return 'Lv$level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name 从 $from 级升到了 $to 级';
  }

  @override
  String get celebrateMarkSpot => '斑点';

  @override
  String get celebrateMarkSash => '绶带';

  @override
  String get celebrateMarkSpark => '闪光';

  @override
  String get celebrateMarkArms => '小手';

  @override
  String get celebrateMarkTassel => '流苏';

  @override
  String get celebrateMarkEyeGlint => '眼神光';

  @override
  String get celebrateMarkBlush => '红晕';

  @override
  String get celebrateMarkRankPin => '段位徽章';

  @override
  String get celebrateMarkAura => '光环';

  @override
  String get celebrateMarkGoldRim => '金边';

  @override
  String celebrateMarkGained(String mark) {
    return '+ $mark';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name 长出了一个新斑点';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name 找到了一条绶带';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name 找到了一点闪光';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name 长出了小手';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name 找到了一束流苏';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$name 的眼睛闪起了光';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name 的脸颊泛起了淡淡红晕';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name 获得了一枚段位徽章';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name 散发出柔和的光环';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name 获得了一圈金边';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name 获得了 $count 个新印记',
      one: '$name 获得了一个新印记',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '$name 已经完全长大，并为你感到骄傲';
  }

  @override
  String get celebrateMarkPerLevel => '每升一级，就会多一个成长印记。';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再升 $count 级，$name 就会在 $letter 级时长出双叶。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再升 $count 级，$name 就会在 $letter 级时长出花苞。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再升 $count 级，$name 就会在 $letter 级时开花。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再升 $count 级，$name 就会在 $letter 级时长出叶冠。',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '再升 $count 级，$name 就会在 $letter 级时戴上王冠。',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name 已是最终形态，但每升一级仍会多一个印记。';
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
    return '升至 $level 级';
  }

  @override
  String get celebrateNice => '太棒了';

  @override
  String get celebrateSystemNotice => '系统通知';

  @override
  String get celebrateRankUp => '段位晋升';

  @override
  String celebrateRankReached(int level) {
    return '你达到了 $level 级。你记录的每一个习惯、每一餐、每一笔开销和每一个里程碑，都让你走到了这里。';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name 长出了双叶';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name 长出了花苞';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name 开花了';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name 长出了叶冠';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name 戴上了王冠';
  }

  @override
  String get celebrateGrowthRule => '每晋升一个段位换一种形态，每升一级多一个印记。';

  @override
  String get celebrateTotalXp => '总 XP';

  @override
  String get celebrateNextRank => '下一段位';

  @override
  String get celebrateTopRank => '已达最高段位';

  @override
  String get celebrateContinue => '继续';

  @override
  String get celebrateSkip => '跳过';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return '升级了！你达到了 $level 级。';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return '段位晋升！你现在是 $rank。';
  }

  @override
  String get todayQuestMealHint => '正餐或零食都算';

  @override
  String get todayQuestMoveHint => '散步也算';

  @override
  String get todayQuestSpendHint => '今天的支出或收入';

  @override
  String get todayAttrSetUp => '去设置';

  @override
  String get todayAttrStartOne => '开始一个';

  @override
  String get fireflyTitle => '萤火虫收集';

  @override
  String get fireflyHotspotHint => '在草地上把萤火虫收进瓶子里';

  @override
  String get fireflyGameLabel => '萤火虫收集。拖动来移动 Pip，把萤火虫收进瓶子里。';

  @override
  String get fireflyHint => '拖动来移动 Pip · 收集萤火虫';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '瓶中有 $count 只萤火虫',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => '光芒';

  @override
  String fireflyGlowAt(int count) {
    return '连续 $count 次 ×2';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return '光芒连击：$count/$total';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '瓶子发光中：接下来 $count 次收集得分翻倍',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => '萤火虫';

  @override
  String get fireflyGolden => '金色光点';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '时间到！你获得了 $score 分。',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => '落叶滑翔';

  @override
  String get glideHotspotHint => '乘着落叶穿过树枝';

  @override
  String get glideGameLabel => '落叶滑翔。轻点让叶子飘起，穿过树枝间的空隙。';

  @override
  String get glideHint => '轻点飘起 · 穿过空隙';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '得分：$count 分',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => '空隙';

  @override
  String get glideDew => '露珠';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '爱心用完了。你获得了 $score 分。',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => '灯笼回声';

  @override
  String get lanternHotspotHint => '看灯笼依次亮起，再按同样的顺序点亮';

  @override
  String get lanternGameLabel => '灯笼回声。看灯笼依次亮起，然后按同样的顺序轻点。';

  @override
  String get lanternHint => '先看灯笼 · 再按顺序轻点';

  @override
  String get lanternRound => '回合';

  @override
  String lanternRoundLabel(int round) {
    return '第 $round 回合';
  }

  @override
  String get lanternWatch => '观看';

  @override
  String get lanternYourTurn => '轮到你了';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return '观看：第 $step 步，共 $total 步';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return '轮到你了：第 $step 步，共 $total 步';
  }

  @override
  String get lanternLeaf => '叶子';

  @override
  String get lanternMoon => '月亮';

  @override
  String get lanternStar => '星星';

  @override
  String get lanternDrop => '水滴';

  @override
  String lanternButton(String name) {
    return '$name灯笼';
  }

  @override
  String lanternButtonLit(String name) {
    return '$name灯笼，已点亮';
  }

  @override
  String get lanternMistakeAnnounce => '不是这个。再看一遍。';

  @override
  String get lanternLanterns => '灯笼';

  @override
  String get lanternPerfect => '完美回声！';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '爱心用完了。你重复了 $score 个回合。',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '完美回声！你重复了全部 $score 个回合。',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning => '早上好！池塘才刚醒来呢。';

  @override
  String get grovePipGreetAfternoon => '下午好。今天的草地暖暖的。';

  @override
  String get grovePipGreetEvening => '晚上好。小树林现在好安静。';

  @override
  String grovePipGreetName(String name) {
    return '嗨，$name。很高兴你来看我。';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还剩 $count 次奖励局。玩玩$game吗？',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已经攒了 $count 光点，慢慢就多了。',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone => '还没有光点。奖励局能带来一些。';

  @override
  String get grovePipIdleFireflies => '今晚萤火虫出来了。';

  @override
  String get grovePipIdlePollen => '看，花粉在跳舞。';

  @override
  String get grovePipIdleHere => '我喜欢这里。';

  @override
  String get grovePipIdlePond => '池塘好安静，很美吧？';

  @override
  String get grovePipIdleTree => '风一吹，老树就会哼歌。';

  @override
  String get grovePipTickles => '好痒！';

  @override
  String get grovePipWake => '啊！我只是闭目养神一下。';

  @override
  String grovePipLabel(String name) {
    return '$name。轻点聊天，长按查看$name的卡片';
  }

  @override
  String grovePipPetAction(String name) {
    return '摸摸$name';
  }

  @override
  String grovePipCardForm(String form) {
    return '$form形态';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '成长印记 $count/$total';
  }

  @override
  String get grovePipCardWearingNone => '还什么都没有。商店里有一些小东西。';

  @override
  String grovePipRenameTitle(String name) {
    return '给$name改名';
  }

  @override
  String get foodCategoryBreakfast => '早餐';

  @override
  String get foodCategoryBreadsRice => '米饭与面饼';

  @override
  String get foodCategoryDals => '豆类';

  @override
  String get foodCategoryCurries => '咖喱';

  @override
  String get foodCategorySouthIndian => '南印度菜';

  @override
  String get foodCategorySnacks => '小吃';

  @override
  String get foodCategorySweets => '甜点';

  @override
  String get foodCategoryDrinks => '饮品';

  @override
  String get foodCategoryFruitsVeg => '果蔬';

  @override
  String get foodCategoryProtein => '奶、蛋和坚果';

  @override
  String get foodCategoryGlobal => '日常与国际';

  @override
  String get foodCategoryMine => '我的食物';

  @override
  String get foodFilterAll => '全部';

  @override
  String get foodFilterMine => '我的食物';

  @override
  String get foodUnitGram => '克';

  @override
  String get foodUnitMl => '毫升';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '小份',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '中份',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '大份',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '个',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '小碗',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '碗',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '盘',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '杯',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '玻璃杯',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '汤匙',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '茶匙',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '片',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '勺',
    );
    return '$_temp0';
  }

  @override
  String foodAmount(String qty, String unit) {
    return '$qty $unit';
  }

  @override
  String foodAmountWithWeight(String amount, String weight) {
    return '$amount（$weight）';
  }

  @override
  String foodProteinAmount(String value) {
    return '蛋白质 $value 克';
  }

  @override
  String foodFibreAmount(String value) {
    return '纤维 $value 克';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '$kcal 千卡 · 蛋白质 $protein 克 · 纤维 $fibre 克';
  }

  @override
  String foodPer100g(String values) {
    return '每 100 克：$values';
  }

  @override
  String foodPer100ml(String values) {
    return '每 100 毫升：$values';
  }

  @override
  String get foodFibre => '纤维';

  @override
  String get foodKcalUnit => '千卡';

  @override
  String foodMealToday(String meal) {
    return '$meal · 今天';
  }

  @override
  String get foodChangeMeal => '更换餐次';

  @override
  String get foodQuickAdd => '快速添加';

  @override
  String get foodSearchHint => '搜索食物：poha、dal、chawal…';

  @override
  String get foodSearchClear => '清除搜索';

  @override
  String get foodMyMeals => '我的餐食';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项 · $kcal 千卡',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => '全部添加';

  @override
  String foodAddAllOf(String name) {
    return '把“$name”全部加入餐盘';
  }

  @override
  String foodOptionsFor(String name) {
    return '“$name”的选项';
  }

  @override
  String get foodDeleteSavedMeal => '删除已保存的餐食';

  @override
  String foodDeleted(String name) {
    return '已删除“$name”';
  }

  @override
  String get foodSavePlateTitle => '保存餐盘';

  @override
  String get foodSavePlateBody => '下次一键再次记录';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '食物库 · $countString 种',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个结果',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return '添加“$name”';
  }

  @override
  String foodAdded(String name) {
    return '已添加“$name”';
  }

  @override
  String get foodYours => '我的';

  @override
  String get foodCantFind => '找不到？';

  @override
  String get foodCreateFood => '创建食物';

  @override
  String foodNoMatches(String query) {
    return '没有找到“$query”';
  }

  @override
  String get foodNoMatchesBody => '创建一次，下次就能在这里找到；也可以快速添加数值。';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '餐盘 · $count 项',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => '查看';

  @override
  String get foodDiscardTitle => '放弃当前餐盘？';

  @override
  String get foodDiscardBody => '盘中的食物不会被记录。';

  @override
  String get foodDiscard => '放弃';

  @override
  String get foodLoading => '正在加载食物';

  @override
  String get foodSize => '大小';

  @override
  String get foodMeasure => '单位';

  @override
  String get foodGramsChip => '克';

  @override
  String get foodMlChip => '毫升';

  @override
  String get foodTotalWeight => '总重量';

  @override
  String get foodAddToPlate => '加入餐盘';

  @override
  String get foodLogJustThis => '只记录这一项';

  @override
  String get foodUpdate => '更新';

  @override
  String get foodRemove => '移除';

  @override
  String get foodEditFood => '编辑食物';

  @override
  String get foodYourPlate => '你的餐盘';

  @override
  String get foodBackToSearch => '返回搜索';

  @override
  String foodChangeAmountOf(String name) {
    return '更改“$name”的份量';
  }

  @override
  String foodRemoveItem(String name) {
    return '移除“$name”';
  }

  @override
  String get foodAddMore => '添加更多食物';

  @override
  String get foodPlateEmpty => '餐盘是空的。';

  @override
  String get foodOnThisPlate => '千卡 · 本餐盘';

  @override
  String get foodAfterThisMeal => '加上这一餐';

  @override
  String get foodEstimates => '数值仅为估算';

  @override
  String get foodSaveAsMeal => '存为我的餐食';

  @override
  String get foodSaveAsMealBody => '下次一键再次记录这一餐';

  @override
  String get foodMealName => '餐食名称';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '我的早餐',
      'lunch': '我的午餐',
      'dinner': '我的晚餐',
      'other': '我的加餐',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return '记录本餐 · $kcal 千卡';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '已记录$meal · $kcal 千卡';
  }

  @override
  String foodMealSaved(String name) {
    return '已保存为“$name”';
  }

  @override
  String get foodQuickAddBody => '输入食品标签或菜单上的数值。';

  @override
  String get foodKcalLabel => '热量（千卡）';

  @override
  String get foodKcalRequired => '请输入热量';

  @override
  String get foodFibreGrams => '纤维（克）';

  @override
  String foodValueTooHigh(String max) {
    return '最多 $max';
  }

  @override
  String get foodEditorPer100 => '每 100 克的数值';

  @override
  String get foodEditorPer100Hint => '可以照着包装或食谱填写，之后也能修改。';

  @override
  String get foodPieceWeight => '单个重量（可选）';

  @override
  String get foodPieceWeightHelp => '填写后即可按个记录。';

  @override
  String get foodSaveFood => '保存食物';

  @override
  String get foodNotFound => '这个食物已不存在。';

  @override
  String foodEditItem(String name) {
    return '编辑“$name”';
  }

  @override
  String foodMoveTo(String meal) {
    return '移到$meal';
  }

  @override
  String get foodDeleteMeal => '删除这一餐';

  @override
  String get healthDailyFibre => '每日纤维';

  @override
  String get foodEnterNumber => '请输入数字';

  @override
  String get notifyChannelMealsName => '用餐提醒';

  @override
  String get notifyChannelMealsDescription => '计划的餐食还没记录时，在用餐时间提醒你';

  @override
  String get mealReminderTitleBreakfast => '早餐时间';

  @override
  String get mealReminderTitleLunch => '午餐时间';

  @override
  String get mealReminderTitleDinner => '晚餐时间';

  @override
  String get mealReminderTitleSnack => '加餐时间';

  @override
  String mealReminderBody(String foods) {
    return '计划吃：$foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '已记录$meal · $kcal 千卡';
  }

  @override
  String get dietVeg => '素食';

  @override
  String get dietEgg => '含蛋';

  @override
  String get dietNonVeg => '非素食';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已按饮食偏好隐藏 $countString 种',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => '显示全部';

  @override
  String get dietShowingAll => '正在显示全部食物';

  @override
  String get dietHideAgain => '重新隐藏';

  @override
  String get dietNoMatchesTitle => '没有符合你饮食偏好的食物';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $countString 种食物匹配“$query”，但不符合你的饮食偏好。',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '安排早餐',
      'lunch': '安排午餐',
      'dinner': '安排晚餐',
      'other': '安排加餐',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => '当天已计划';

  @override
  String get foodPlanRepeat => '安排在';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return '每个$weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return '仅 $date';
  }

  @override
  String foodPlanSave(String kcal) {
    return '保存到计划 · $kcal 千卡';
  }

  @override
  String get foodPlanTooBig => '餐盘里的食物太多，无法加入计划。拿掉几样吧。';

  @override
  String get foodPlanPastDay => '过去的日期无法更改。';

  @override
  String get foodPlanDiscardTitle => '放弃这些更改？';

  @override
  String get foodPlanDiscardBody => '计划将保持不变。';

  @override
  String get planTitle => '饮食计划';

  @override
  String planWeekLabel(int week, String range) {
    return '第 $week 周 · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get planPreviousWeek => '上一周';

  @override
  String get planNextWeek => '下一周';

  @override
  String get planMoreOptions => '更多选项';

  @override
  String get planCopyDay => '复制当天';

  @override
  String get planTemplates => '模板';

  @override
  String get planClearDay => '清空当天';

  @override
  String get planUseWeekly => '恢复每周计划';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / $kcalTarget 千卡 · 纤维 $fibre / $fibreTarget 克';
  }

  @override
  String get planChangedToday => '今天已调整';

  @override
  String get planChangedThisDay => '当天已调整';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '安排早餐',
      'lunch': '安排午餐',
      'dinner': '安排晚餐',
      'other': '安排加餐',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => '没有安排';

  @override
  String get planCopyToDays => '复制到其他日子';

  @override
  String get planClearThisDay => '只清除这一天';

  @override
  String planClearEveryWeek(String weekday) {
    return '清除每个$weekday';
  }

  @override
  String planMealCleared(String meal) {
    return '已清除$meal';
  }

  @override
  String planDayCleared(String day) {
    return '已清空$day的计划';
  }

  @override
  String planBackToWeekly(String day) {
    return '$day已恢复为每周计划';
  }

  @override
  String get planRepeatsNote => '你的计划每周重复。点按某一餐即可更改。';

  @override
  String planItemCounted(String qty, String food) {
    return '$food × $qty';
  }

  @override
  String get planEmptyTitle => '餐食只需安排一次';

  @override
  String get planEmptyBody => '计划每周重复，每一天也都可以单独调整。';

  @override
  String get planEmptyStart => '安排今天的餐食';

  @override
  String get planEmptyTemplate => '从模板开始';

  @override
  String get planEmptyMyMeals => '安排时可以直接选用你保存的餐食（我的餐食）。';

  @override
  String planClearDayTitle(String day) {
    return '清空$day的计划？';
  }

  @override
  String planClearDayBody(String weekday) {
    return '只清空这一天，还是清空每周计划里的每个$weekday？';
  }

  @override
  String get planClearOnlyThisDate => '仅这一天';

  @override
  String planCopyDayTitle(String day) {
    return '复制$day的计划';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '复制$day的早餐',
      'lunch': '复制$day的午餐',
      'dinner': '复制$day的晚餐',
      'other': '复制$day的加餐',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => '复制到';

  @override
  String get planCopyRepeat => '重复';

  @override
  String get planCopyEveryWeek => '每周';

  @override
  String get planCopyOnlyDates => '仅这些日期';

  @override
  String get planCopyReplaces => '这会替换那些日子已有的安排。';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '复制到 $count 天',
      zero: '复制',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已复制到 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => '这一天还没有安排餐食。';

  @override
  String planDayPast(String day) {
    return '$day，已过去';
  }

  @override
  String get planTemplatesEmpty => '把喜欢的一周存下来，随时可以再次套用。';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 餐',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => '套用';

  @override
  String get planTemplateRename => '重命名';

  @override
  String get planTemplateSaveWeek => '将这一周存为模板';

  @override
  String planTemplateDefaultName(String date) {
    return '$date 起的一周';
  }

  @override
  String get planTemplateName => '模板名称';

  @override
  String get planTemplateNameRequired => '给它起个名字';

  @override
  String planTemplateLimit(int count) {
    return '最多可保存 $count 个模板。删除一个即可保存新的。';
  }

  @override
  String get planTemplateEmptyWeek => '这周先安排几餐，就可以保存了。';

  @override
  String planTemplateApplyTitle(String name) {
    return '套用“$name”？';
  }

  @override
  String get planTemplateApplyBody => '它会替换你的每周计划，过去的日子保持不变。';

  @override
  String get planTemplateResetChanged => '同时重置你单独调整过的日子';

  @override
  String planTemplateApplied(String name) {
    return '已套用“$name”';
  }

  @override
  String planTemplateDeleted(String name) {
    return '已删除“$name”';
  }

  @override
  String get planPlannedTag => '已计划';

  @override
  String get planAteThis => '吃过了';

  @override
  String get planChange => '调整';

  @override
  String planLogMeal(String meal) {
    return '按计划记录$meal';
  }

  @override
  String get planInvite => '餐食安排一次，每周自动重复';

  @override
  String get planInviteAction => '打开饮食计划';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return '按计划用餐 · $done/$total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '接下来是$meal：$foods';
  }

  @override
  String get todayQuestPlanDone => '计划的餐食都已记录';

  @override
  String todayQuestPlanLog(String meal) {
    return '按计划记录$meal';
  }

  @override
  String get groceryTitle => '购物清单';

  @override
  String get groceryThisWeek => '本周';

  @override
  String get groceryNextWeek => '下周';

  @override
  String get groceryToBuy => '待购买';

  @override
  String get groceryToCook => '待烹饪';

  @override
  String get groceryMine => '我添加的';

  @override
  String groceryTicked(int done, int total) {
    return '已勾选 $done/$total';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 餐',
    );
    return '$_temp0';
  }

  @override
  String groceryTimes(String count) {
    return '$count 个';
  }

  @override
  String groceryKg(String value) {
    return '$value 千克';
  }

  @override
  String groceryLitres(String value) {
    return '$value 升';
  }

  @override
  String get groceryAddHint => '添加一项';

  @override
  String get groceryAmountHint => '数量';

  @override
  String get groceryAdd => '加入清单';

  @override
  String groceryRemove(String name) {
    return '移除“$name”';
  }

  @override
  String get groceryEmpty => '这周还没有安排餐食。';

  @override
  String groceryNoteToday(String sunday) {
    return '来自你的饮食计划，今天至$sunday。数量已向上取整。';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return '来自你的饮食计划，$monday至$sunday。数量已向上取整。';
  }

  @override
  String get groceryCopy => '复制';

  @override
  String get groceryCopied => '已复制购物清单';

  @override
  String get groceryLoading => '正在准备你的清单';

  @override
  String get healthDietTitle => '饮食偏好';

  @override
  String get healthDietEverything => '不限';

  @override
  String get healthDietEgg => '蛋奶素';

  @override
  String get healthDietVeg => '素食';

  @override
  String get healthDietNote => '隐藏食物库中不符合的食物。搜索时仍可显示全部。';

  @override
  String get healthDietAppliesNow => '立即生效';

  @override
  String get healthReminderTitle => '用餐提醒';

  @override
  String get healthReminderSwitch => '在用餐时间提醒我';

  @override
  String get healthReminderNote => '仅在该餐已计划、但还没记录时提醒。';

  @override
  String get healthReminderOff => '已关闭';

  @override
  String healthReminderTimeFor(String meal) {
    return '$meal提醒时间';
  }

  @override
  String healthReminderFor(String meal) {
    return '$meal提醒';
  }

  @override
  String get healthSettingsTitle => '健康设置';
}
