// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Leveling Solo';

  @override
  String get commonCancel => '취소';

  @override
  String get commonDelete => '삭제';

  @override
  String get commonSave => '저장';

  @override
  String get commonEdit => '수정';

  @override
  String get commonAdd => '추가';

  @override
  String get commonDone => '완료';

  @override
  String get commonClose => '닫기';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get commonConfirm => '확인';

  @override
  String get commonNotNow => '나중에';

  @override
  String get commonAllow => '허용';

  @override
  String get commonToday => '오늘';

  @override
  String get commonYesterday => '어제';

  @override
  String commonLevel(int level) {
    return '레벨 $level';
  }

  @override
  String commonLevelShort(int level) {
    return 'Lv.$level';
  }

  @override
  String commonXp(int xp) {
    return '$xp XP';
  }

  @override
  String commonKcal(int value) {
    return '${value}kcal';
  }

  @override
  String commonGrams(int value) {
    return '${value}g';
  }

  @override
  String commonMinutes(int count) {
    return '$count분';
  }

  @override
  String commonDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String commonWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주',
    );
    return '$_temp0';
  }

  @override
  String get commonSomethingWrong => '문제가 발생했어요. 다시 시도해 주세요.';

  @override
  String get dashboardFocusLanesTitle => '집중 영역';

  @override
  String get dashboardFocusLanesSubtitle =>
      '오늘 가장 신경 써야 할 영역을 고르고, 나머지 영역도 함께 꾸준히 이어가세요.';

  @override
  String dashboardWelcomeBack(String name) {
    return '다시 오신 걸 환영해요, $name님';
  }

  @override
  String get dashboardDefaultName => '용사';

  @override
  String get dashboardHeaderTagline => '모든 영역에서 탄력을 쌓아 가는 가벼운 작업 공간';

  @override
  String dashboardNarrativeNearLevelUp(String name, int xpLeft, int nextLevel) {
    return '$name님, 레벨 $nextLevel까지 $xpLeft XP 남았어요. 어느 영역이든 한 번만 제대로 밀어붙이면 지금 바로 도달할 수 있어요.';
  }

  @override
  String dashboardNarrativeAllGreen(String name, int level, int xpLeft) {
    return '모든 영역이 순조로워요, $name님. 레벨 $level 완벽 가동 중 — 다음 마일스톤까지 $xpLeft XP 남았어요. 남는 여유로 더 깊이 파고드세요.';
  }

  @override
  String dashboardNarrativeHabitsDoneHealthOpen(
    String name,
    int kcalLeft,
    int xpLeft,
    int level,
  ) {
    return '습관 스택 완료, $name님. ${kcalLeft}kcal만 더 기록하면 건강 영역도 마무리돼요 — 레벨 $level에서 아직 $xpLeft XP가 기다리고 있어요.';
  }

  @override
  String dashboardNarrativeHabitsDoneFinanceNegative(
    String name,
    int xpLeft,
    int nextLevel,
  ) {
    return '습관은 확실히 챙겼어요, $name님. 재정 영역을 흑자로 돌리면 XP를 챙길 수 있어요 — 레벨 $nextLevel까지 $xpLeft XP 남았어요.';
  }

  @override
  String dashboardNarrativeHabitsDoneNoQuests(String name, int xpLeft) {
    return '습관 완료, $name님. 커스텀 퀘스트를 시작해 네 번째 영역을 밀어붙이고 $xpLeft XP까지 더 빠르게 올라가세요.';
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
      other: '습관 $remaining개 남았어요',
    );
    return '$_temp0, $name님. 레벨 $level에서 다음 레벨까지 $xpLeft XP — 남은 습관을 끝내고 그 기세로 다른 영역도 이어가세요.';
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
      other: '습관 $remaining개',
    );
    return '$name님, 오늘 아직 $_temp0가 남아 있어요. 레벨 $level에서는 꾸준한 반복 하나하나가 XP를 쌓아요 — $xpLeft XP 남았어요.';
  }

  @override
  String dashboardNarrativeFinanceGap(String name, int xpLeft, int nextLevel) {
    return '이번 달을 만회해요, $name님 — 지금 가장 확실한 승리는 재정 적자를 메우는 거예요. 레벨 $nextLevel까지 $xpLeft XP, 흐름이 흑자로 돌아서면 영역 지표가 빠르게 불어나요.';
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
      other: '마일스톤 $count개 완료',
    );
    return '$_temp0, $name님. 습관과 함께 퀘스트도 계속 이어가세요 — 레벨 $level에서 $xpLeft XP 남았어요.';
  }

  @override
  String dashboardNarrativeDefault(String name, int level, int xpLeft) {
    return '현재 레벨 $level, $name님. 다음 레벨까지 $xpLeft XP — 오늘은 모든 영역에서 깔끔하게 실행하는 날이에요. 하나씩 차근차근 쌓아 가세요.';
  }

  @override
  String get dashboardSnapshotTitle => '한눈에 보기';

  @override
  String get dashboardSnapshotSubtitle => '지금 움직이는 시스템을 빠르게 살펴봐요.';

  @override
  String dashboardHabitsCompletedToday(int completed, int total) {
    return '오늘 $completed/$total 완료';
  }

  @override
  String dashboardKcalTracked(int consumed, int target) {
    return '$consumed/${target}kcal 기록';
  }

  @override
  String dashboardNetThisMonth(String amount) {
    return '이번 달 수지 $amount';
  }

  @override
  String dashboardSnapshotQuests(int quests, int milestones) {
    String _temp0 = intl.Intl.pluralLogic(
      quests,
      locale: localeName,
      other: '진행 중인 퀘스트 $quests개',
    );
    String _temp1 = intl.Intl.pluralLogic(
      milestones,
      locale: localeName,
      other: '완료한 마일스톤 $milestones개',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String dashboardNet(String amount) {
    return '수지 $amount';
  }

  @override
  String dashboardQuestsActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '진행 중인 퀘스트 $count개',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskAllHabitsCompleted => '모든 습관 완료';

  @override
  String dashboardTaskFinishHabit(String habit) {
    return '완료하기: $habit';
  }

  @override
  String dashboardTaskDoneToday(int completed, int total) {
    return '오늘 $completed/$total 완료';
  }

  @override
  String dashboardTaskHabitsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 남은 습관 $count개',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskPlanTomorrow => '내일의 습관 스택 계획하기';

  @override
  String get dashboardTaskCompleteRemainingHabits => '남은 습관 모두 완료하기';

  @override
  String get dashboardTaskCalorieTargetReached => '칼로리 목표 달성';

  @override
  String dashboardTaskLogMoreKcal(int kcal) {
    return '약 ${kcal}kcal 더 기록하기';
  }

  @override
  String get dashboardTaskNoFoodYet => '오늘 기록한 음식이 아직 없어요';

  @override
  String dashboardTaskFoodEntriesToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 음식 기록 $count개',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskLogFirstActivity => '오늘 첫 활동 기록하기';

  @override
  String dashboardTaskActivityStreak(int count) {
    return '활동 연속 기록: 오늘 $count회 기록';
  }

  @override
  String get dashboardTaskMovementSubtitle => '움직임을 기록하면 건강 XP가 계속 쌓여요';

  @override
  String get dashboardTaskLogFirstTransaction => '오늘 첫 거래 기록하기';

  @override
  String dashboardTaskTransactionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘: 거래 $count건 기록',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskDailyCaptureSubtitle => '매일 기록하면 예산이 정확해져요';

  @override
  String dashboardTaskTransactionSummary(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get dashboardTaskStayInSurplus => '이번 달 흑자 유지하기';

  @override
  String dashboardTaskRecoverToBreakEven(String amount) {
    return '손익분기까지 $amount 만회하기';
  }

  @override
  String get dashboardTaskCreateQuest => '오늘의 퀘스트 만들기';

  @override
  String dashboardTaskAdvanceQuest(String quest) {
    return '진행하기: $quest';
  }

  @override
  String dashboardTaskActiveQuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '진행 중인 퀘스트 $count개',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTaskCompleteOpenMilestone => '남은 마일스톤 하나 완료하기';

  @override
  String get dashboardTaskAllMilestonesComplete => '모든 마일스톤 완료';

  @override
  String get dashboardTaskAddMilestones => '퀘스트에 마일스톤 추가하기';

  @override
  String dashboardTaskMilestonesCompletedTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '완료한 마일스톤 총 $count개',
    );
    return '$_temp0';
  }

  @override
  String dashboardTasksComplete(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '작업 $completed/$total개 완료',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOpenLane => '영역 열기';

  @override
  String get financeKindIncome => '수입';

  @override
  String get financeKindExpense => '지출';

  @override
  String get financeKindTransfer => '저축';

  @override
  String get financeCategorySalary => '급여';

  @override
  String get financeCategoryBusiness => '사업';

  @override
  String get financeCategoryInvestment => '투자';

  @override
  String get financeCategoryGift => '선물';

  @override
  String get financeCategoryFood => '식비';

  @override
  String get financeCategoryHousing => '주거';

  @override
  String get financeCategoryTransport => '교통';

  @override
  String get financeCategoryBills => '공과금';

  @override
  String get financeCategoryShopping => '쇼핑';

  @override
  String get financeCategoryHealth => '의료';

  @override
  String get financeCategoryFun => '여가';

  @override
  String get financeCategoryEducation => '교육';

  @override
  String get financeCategoryOther => '기타';

  @override
  String get financeCategorySavings => '저축·투자';

  @override
  String get financeTitle => '재정';

  @override
  String get financeSettingsTitle => '예산 및 통화';

  @override
  String financeAlertOverCap(String category, String spent, String cap) {
    return '$category 항목이 한도를 넘었어요 ($spent / $cap).';
  }

  @override
  String financeAlertNearCap(String category, String spent, String cap) {
    return '$category 항목이 한도에 가까워요 ($spent / $cap).';
  }

  @override
  String get financeAlertSpendingAboveIncome => '이번 달 지출이 수입보다 많아요.';

  @override
  String financeAlertLockedCategory(String category, int level) {
    return '$category 지출은 레벨 $level 항목이에요 — 이번 레벨 목표 달성이 늦어질 수 있어요.';
  }

  @override
  String financeLevelCardTitle(int level) {
    return '재정 로드맵 · 레벨 $level';
  }

  @override
  String financeCriteriaLoggingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '한 달에 $days일 이상 기록하기',
    );
    return '$_temp0';
  }

  @override
  String financeCriteriaSavingsRate(int percent) {
    return '수입의 $percent% 이상 남기기';
  }

  @override
  String financeCriteriaMinSavings(String amount) {
    return '매달 최소 $amount 저축하기';
  }

  @override
  String get financeCriteriaCaps => '모든 카테고리 한도 지키기';

  @override
  String get financeCriteriaTransfer => '저축이나 투자로 돈 옮기기';

  @override
  String get financeCriteriaPassiveIncome => '투자 수입으로 한 달 필수 지출 충당하기';

  @override
  String financeNextLevelHeading(int level, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '레벨 $level 달성 조건: $months개월 연속 충족',
    );
    return '$_temp0';
  }

  @override
  String financeFirstMonthPending(String month) {
    return '첫 한 달 전체가 집계돼요 — $month 시작 시 확인돼요.';
  }

  @override
  String financeQualifyingMonths(int count, int total, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '연속 충족 $count/$total개월 (마지막 확인: $date)',
    );
    return '$_temp0';
  }

  @override
  String financeLevelUpSnack(int level) {
    return '재정 레벨 업! 현재 레벨 $level.';
  }

  @override
  String financeClaimLevel(int level) {
    return '레벨 $level 획득';
  }

  @override
  String financeCreditStatus(String status) {
    return '신용 — $status';
  }

  @override
  String financeDebitStatus(String status) {
    return '직불 — $status';
  }

  @override
  String get financeBreakdownTitle => '지출 분포';

  @override
  String get financeAllTags => '모든 태그';

  @override
  String get financeNoSpendingThisMonth => '이번 달 기록된 지출이 아직 없어요.';

  @override
  String financeBreakdownLegend(String category, String amount, int percent) {
    return '$category · $amount ($percent%)';
  }

  @override
  String get financeTopSpendingTags => '지출 상위 태그';

  @override
  String get financeIncomeVsSpending => '수입 대비 지출';

  @override
  String financeSummaryTitle(String month) {
    return '$month · 남은 돈';
  }

  @override
  String get financePreviousMonth => '이전 달';

  @override
  String get financeNextMonth => '다음 달';

  @override
  String get financeStatIncome => '수입';

  @override
  String get financeStatSpent => '지출';

  @override
  String get financeStatSaved => '저축 / 투자';

  @override
  String get financeSpendingBudget => '지출 예산';

  @override
  String get financeSavingsGoal => '저축 목표';

  @override
  String get financeBackToThisMonth => '이번 달로 돌아가기';

  @override
  String get financeDeleteTransactionTitle => '거래를 삭제할까요?';

  @override
  String financeDeleteTransactionBody(String label, String amount) {
    return '$label · $amount. 이 거래로 얻은 XP도 함께 삭제돼요.';
  }

  @override
  String get financeNoTransactions => '기록된 거래가 아직 없어요.';

  @override
  String financeNoTransactionsForTag(String tag) {
    return '\"$tag\" 태그에 해당하는 거래가 없어요.';
  }

  @override
  String get financeCurrencyDetectFailed =>
      '이 기기의 지역에 맞는 통화를 찾지 못했어요. 아래에서 선택하세요.';

  @override
  String financeCurrencySetFromRegion(String code) {
    return '기기 지역에 맞춰 통화를 설정했어요: $code';
  }

  @override
  String get financeMonthlySpendingBudget => '월 지출 예산';

  @override
  String get financeMonthlySavingsGoal => '월 저축 목표';

  @override
  String get financeSavingsAboveBudgetWarning =>
      '저축 목표가 지출 예산보다 높아요 — 둘 다 다시 확인해 보세요.';

  @override
  String financeCurrencyLabel(String code, String symbol) {
    return '통화 · $code ($symbol)';
  }

  @override
  String get financeCurrencyChangeNote =>
      '변경하면 목표 금액의 표시만 바뀌어요 — 지난 거래는 기록할 때의 통화를 그대로 유지해요.';

  @override
  String get financeUseDeviceRegion => '기기 지역 사용';

  @override
  String get financeAddTransactionTitle => '거래 추가';

  @override
  String get financeTransferExplainer =>
      '저축, 예금, 투자로 옮긴 돈이에요. 지출이 아니라 모은 돈으로 집계돼요.';

  @override
  String get financeAmountLabel => '금액';

  @override
  String get financeAmountWholeError => '소수점 없이 금액을 입력하세요';

  @override
  String financeAmountDecimalsError(int digits) {
    String _temp0 = intl.Intl.pluralLogic(
      digits,
      locale: localeName,
      other: '소수점 $digits자리까지 입력하세요',
    );
    return '$_temp0';
  }

  @override
  String get financeAmountPositiveError => '0보다 큰 금액을 입력하세요';

  @override
  String get financeCategoryLabel => '카테고리';

  @override
  String get financeSubcategoryLabel => '세부 카테고리';

  @override
  String get financePopularTags => '인기 태그';

  @override
  String get financeCustomTagLabel => '사용자 태그';

  @override
  String get financeCustomTagHint => '예: 팀 점심';

  @override
  String get financeNoteLabel => '메모 (선택)';

  @override
  String get financeNoteHint => '예: 팀원들과 점심';

  @override
  String get financeAddIncome => '수입 추가';

  @override
  String get financeAddExpense => '지출 추가';

  @override
  String get financeAddSavings => '저축 추가';

  @override
  String financeCategoryLockedTooltip(int level) {
    return '레벨 $level 항목';
  }

  @override
  String financeLockedCategoryTitle(String category, int level) {
    return '$category 항목은 레벨 $level 카테고리예요';
  }

  @override
  String get financeCapReachedTitle => '월 한도 도달';

  @override
  String financeLockedCategoryBody(int level) {
    return '레벨 $level에서는 필수 지출에 집중해요. 기록해도 괜찮아요 — 다만 이번 레벨 목표에는 불리하게 반영돼요.';
  }

  @override
  String financeCapReachedBody(String category, String cap, int level) {
    return '$category 항목의 레벨 $level 월 한도는 $cap인데, 이번 기록으로 한도를 넘어요. 한도를 지키는 것도 다음 레벨 달성 조건이에요.';
  }

  @override
  String get financeCapReview => '수정하기';

  @override
  String get financeCapLogAnyway => '그래도 기록';

  @override
  String get financeEnterValidAmount => '올바른 금액을 입력하세요';

  @override
  String get financeOnboardingLabel => '재정 설정';

  @override
  String get financeOnboardingHeadline => '60초 만에 기준 설정하기';

  @override
  String get financeOnboardingIntro =>
      '시작 레벨은 월수입(60%)과 은행 잔고(40%)를 반영하고, 사는 지역의 물가를 고려해 조정돼요. 시작 위치만 정할 뿐이에요 — 이후 모든 레벨은 기록한 달들을 바탕으로 직접 얻어야 해요.';

  @override
  String get financeOnboardingCurrencyChanged =>
      '통화가 변경되었어요. 추천 시작 레벨을 새로 받으려면 수입과 잔고를 다시 입력하세요.';

  @override
  String get financeChooseCurrency => '통화 선택';

  @override
  String get financeMonthlyIncome => '월수입';

  @override
  String get financeMonthlyIncomeHint => '예: 3,000,000';

  @override
  String get financeBankBalance => '현재 은행 잔고';

  @override
  String get financeBankBalanceHint => '예: 10,000,000';

  @override
  String get financeOnboardingStart => '재정 여정 시작하기';

  @override
  String get financeOnboardingSkip => '나중에 하기 (레벨 1부터 시작)';

  @override
  String get financeOnboardingNextLevelsNote =>
      '다음 레벨은 기록한 달들을 바탕으로 얻어요: 꾸준한 기록, 저축률, 한도 지키기.';

  @override
  String get habitsScreenTitle => '습관';

  @override
  String get habitsNewHabitButton => '새 습관';

  @override
  String get habitsTodaysMomentum => '오늘의 흐름';

  @override
  String habitsDueTodayProgress(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '오늘 할 습관 $total개 중 $done개 완료',
    );
    return '$_temp0';
  }

  @override
  String get habitsEmptyTitle => '실패하기 어려울 만큼 쉬운 습관 하나로 시작하세요';

  @override
  String get habitsEmptyBody => '2분 안에 끝낼 수 있게 줄이세요. 강도보다 꾸준함이 이겨요.';

  @override
  String get habitsDetailTitle => '습관';

  @override
  String get habitsNotFound => '습관을 찾을 수 없어요';

  @override
  String habitsLevelWithTitle(int level, String title) {
    return '레벨 $level · $title';
  }

  @override
  String habitsCurrentStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': '현재 연속 기록 (주)',
      'other': '현재 연속 기록 (일)',
    });
    return '$_temp0';
  }

  @override
  String habitsLongestStreakLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': '최장 연속 기록 (주)',
      'other': '최장 연속 기록 (일)',
    });
    return '$_temp0';
  }

  @override
  String get habitsLevelProgressTitle => '레벨 진행도';

  @override
  String get habitsMaxLevelNote => '최고 레벨 — 연속 기록을 지키세요.';

  @override
  String habitsLevelProgressDays(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$progress/$_temp0';
  }

  @override
  String habitsLevelProgressWeeks(int progress, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주',
    );
    return '$progress/$_temp0';
  }

  @override
  String get habitsLeveledUpSnack => '레벨 업! 새로운 도전이 열렸어요.';

  @override
  String habitsLevelUpButton(int level) {
    return '레벨 업 (Lv.$level)';
  }

  @override
  String habitsDropLevelSuggested(int level) {
    return '두 번 놓쳤어요 — 레벨 낮추기 (Lv.$level)';
  }

  @override
  String habitsDropLevelButton(int level) {
    return '레벨 낮추기 (Lv.$level)';
  }

  @override
  String get habitsIfThenTitle => '만약-그렇다면 대비책';

  @override
  String get habitsCompleteForToday => '오늘 완료하기';

  @override
  String get habitsCompletedToday => '오늘 완료 ✓';

  @override
  String get habitsArchiveHabit => '습관 보관';

  @override
  String habitsDropLevelDialogTitle(int level) {
    return '한 단계 낮춰 레벨 $level에서 다시 시작할까요?';
  }

  @override
  String get habitsDropLevelDialogBody =>
      '건너뛰는 큰 습관보다 지키는 작은 습관이 나아요. 레벨 진행도는 초기화되지만, 얻은 XP는 그대로예요.';

  @override
  String get habitsDropLevelConfirm => '레벨 낮추기';

  @override
  String get habitsLevelPathTitle => '레벨 단계';

  @override
  String get habitsEditorTitleNew => '새 습관';

  @override
  String get habitsEditorTitleEdit => '습관 수정';

  @override
  String get habitsNameLabel => '습관 이름';

  @override
  String get habitsNameHint => '예: 일어나서 팔굽혀펴기 1회';

  @override
  String get habitsNameRequired => '이름을 입력하세요';

  @override
  String get habitsCategoryLabel => '카테고리';

  @override
  String get habitsScheduleLabel => '일정';

  @override
  String get habitsScheduleDaily => '매일';

  @override
  String get habitsSchedulePerWeek => '주당 횟수';

  @override
  String get habitsScheduleWeekdays => '요일 지정';

  @override
  String habitsTimesPerWeek(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '주 $times회',
    );
    return '$_temp0';
  }

  @override
  String get habitsStartsAtLevelOne => '모든 습관은 레벨 1에서 시작해요 — 꾸준히 지켜서 레벨을 올리세요.';

  @override
  String get habitsTargetMinutesLabel => '목표 시간(분)';

  @override
  String get habitsAnchorLabel => '앵커 (습관 쌓기)';

  @override
  String get habitsAnchorHint => '아침 커피를 내린 후에…';

  @override
  String get habitsIfThenLabel => '만약-그렇다면 대비 계획';

  @override
  String get habitsIfThenHint => '만약 여행 중이라면, 제자리 스쿼트 10회를 할 거예요.';

  @override
  String get habitsAddReminder => '알림 추가';

  @override
  String habitsReminderAt(String time) {
    return '$time에 알림';
  }

  @override
  String get habitsSaveChanges => '변경 사항 저장';

  @override
  String get habitsCreateHabit => '습관 만들기';

  @override
  String habitsCardSubtitle(int level, String title, String schedule) {
    return 'Lv.$level · $title · $schedule';
  }

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 연속',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakRestDay(String streak) {
    return '$streak · 쉬는 날';
  }

  @override
  String get habitsReadyToLevelUp => '레벨 업 가능';

  @override
  String get habitsNudgeMissedTwice => '두 번 놓쳤어요 — 그만두지 말고 레벨을 낮춰 보세요.';

  @override
  String get habitsNudgeMissedOnce => '한 번 놓쳤어요 — 두 번은 놓치지 마세요.';

  @override
  String get habitsHistoryTitle => '기록';

  @override
  String habitsHistorySummary(int done, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '최근 $weeks주 동안 $done회 완료',
    );
    return '$_temp0';
  }

  @override
  String get habitsLegendDone => '완료';

  @override
  String get habitsLegendNotDone => '미완료';

  @override
  String get habitsLegendRestDay => '쉬는 날';

  @override
  String get habitsScheduleEveryDay => '매일';

  @override
  String habitsLevelUpRequirementWeekly(int times, int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          '$periods주 연속으로 주 $times회를 달성하세요. 한 번은 놓쳐도 괜찮지만, 두 번 연속 놓치면 진행도가 초기화돼요.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementWeekdays(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other:
          '예정된 날 $periods회를 연속으로 완료하세요. 한 번은 놓쳐도 괜찮지만, 두 번 연속 놓치면 진행도가 초기화돼요.',
    );
    return '$_temp0';
  }

  @override
  String habitsLevelUpRequirementDaily(int periods) {
    String _temp0 = intl.Intl.pluralLogic(
      periods,
      locale: localeName,
      other: '$periods일 연속으로 완료하세요. 한 번은 놓쳐도 괜찮지만, 두 번 연속 놓치면 진행도가 초기화돼요.',
    );
    return '$_temp0';
  }

  @override
  String get habitsCategoryFitness => '운동';

  @override
  String get habitsCategoryLearning => '집중·학습';

  @override
  String get habitsCategoryMindfulness => '마음챙김';

  @override
  String get habitsCategoryOrganization => '정리정돈';

  @override
  String get habitsLevel1Title => '마이크로 습관';

  @override
  String get habitsLevel1Goal => '의지력에 기대지 않고 정체성을 만들어요. 2분 이내.';

  @override
  String get habitsLevel1Activity =>
      '습관을 최소 단위로 줄이세요 — 팔굽혀펴기 1회, 책 1쪽, 호흡 3번, 물건 1개 정리.';

  @override
  String get habitsLevel2Title => '앵커 & 쌓기';

  @override
  String get habitsLevel2Goal => '5~10분짜리 습관을 이미 자동으로 하고 있는 기존 루틴에 연결하세요.';

  @override
  String get habitsLevel2Activity =>
      '습관 쌓기를 활용하세요: \"[기존 루틴] 후에 [새 습관]을 할 거예요.\" 5~10분.';

  @override
  String get habitsLevel3Title => '몰입 블록';

  @override
  String get habitsLevel3Goal => '방해 없는 20~30분의 의미 있는 시간으로 확장하세요.';

  @override
  String get habitsLevel3Activity => '타이머를 시작하기 전에 알림을 끄고, 20~30분 시간 블록을 지키세요.';

  @override
  String get habitsLevel4Title => '보스전';

  @override
  String get habitsLevel4Goal => '기록과 만약-그렇다면 대비책을 갖추고 최대 역량으로 확장하세요.';

  @override
  String get habitsLevel4Activity =>
      '45~60분 세션을 온전히 수행하세요. \"만약-그렇다면\" 계획을 더해 어떤 혼란 속에서도 습관을 지키세요.';

  @override
  String get habitsReminderTitle => '연속 기록을 이어가세요 🔥';

  @override
  String habitsReminderBody(String habitName, String levelTitle) {
    return '$habitName — $levelTitle';
  }

  @override
  String get habitsRemoveReminder => '알림 삭제';

  @override
  String get healthTitle => '건강';

  @override
  String get healthDailyTargets => '일일 목표';

  @override
  String get healthTodaysNutrition => '오늘의 영양';

  @override
  String get healthCalories => '칼로리';

  @override
  String get healthProtein => '단백질';

  @override
  String get healthCarbs => '탄수화물';

  @override
  String get healthFat => '지방';

  @override
  String get healthAddFood => '음식 추가';

  @override
  String get healthNoFoodToday => '오늘 기록한 음식이 아직 없어요.';

  @override
  String healthFoodEntrySummary(int calories, int protein) {
    return '${calories}kcal · 단백질 ${protein}g';
  }

  @override
  String healthActivityCardTitle(int level) {
    return '활동 · 레벨 $level';
  }

  @override
  String healthActivitiesThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 주 $count회',
    );
    return '$_temp0';
  }

  @override
  String healthActivityProgress(int progress, int target, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '충족한 날 $progress / $target일 · $rule',
    );
    return '$_temp0';
  }

  @override
  String healthActivityLevelUpSnack(int level) {
    return '활동 레벨 업! 현재 레벨 $level.';
  }

  @override
  String healthActivityLevelUpButton(int level) {
    return '레벨 업 (Lv.$level)';
  }

  @override
  String get healthLogActivity => '활동 기록';

  @override
  String get healthNoActivity => '기록된 활동이 아직 없어요.';

  @override
  String healthActivitySessionSummary(
    int minutes,
    String intensity,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$minutes분 · $intensity · $dateString';
  }

  @override
  String get healthFoodFromLibrary => '목록에서';

  @override
  String get healthFoodManual => '직접 입력';

  @override
  String get healthMeal => '식사';

  @override
  String get healthAddToLog => '기록에 추가';

  @override
  String get healthSearchFoods => '음식 검색';

  @override
  String get healthRegionAll => '전체';

  @override
  String get healthFoodNoMatches => '검색 결과가 없어요. ‘직접 입력’으로 전환해 항목을 추가하세요.';

  @override
  String get healthFoodPickRequired => '음식을 선택하거나 ‘직접 입력’을 사용하세요';

  @override
  String healthFoodItemSummary(int calories, int protein, String serving) {
    return '${calories}kcal · 단백질 ${protein}g · $serving';
  }

  @override
  String get healthFoodName => '음식 이름';

  @override
  String get healthFoodNameHint => '예: 닭가슴살 덮밥';

  @override
  String get healthFoodNameRequired => '이름을 입력하세요';

  @override
  String get healthProteinGrams => '단백질 (g)';

  @override
  String get healthCarbsGrams => '탄수화물 (g)';

  @override
  String get healthFatGrams => '지방 (g)';

  @override
  String get healthActivity => '활동';

  @override
  String get healthActivityLabelOptional => '이름 (선택)';

  @override
  String get healthActivityLabelHint => '예: 아침 공원 한 바퀴';

  @override
  String get healthDuration => '시간';

  @override
  String get healthSessionQualifies => '활동 레벨 진행도에 반영돼요.';

  @override
  String healthSessionTip(int minutes) {
    return '팁: $minutes분 이상이면 레벨 진행도에 반영돼요.';
  }

  @override
  String get healthIntensity => '강도';

  @override
  String get healthNotesOptional => '메모 (선택)';

  @override
  String get healthLogSession => '세션 기록';

  @override
  String get healthDailyCalories => '일일 칼로리';

  @override
  String get healthDailyProtein => '일일 단백질';

  @override
  String get healthSaveTargets => '목표 저장';

  @override
  String get healthMealBreakfast => '아침';

  @override
  String get healthMealLunch => '점심';

  @override
  String get healthMealDinner => '저녁';

  @override
  String get healthMealSnack => '간식';

  @override
  String get healthActivityTypeWalking => '걷기';

  @override
  String get healthActivityTypeRunning => '달리기';

  @override
  String get healthActivityTypeCycling => '자전거';

  @override
  String get healthActivityTypeSwimming => '수영';

  @override
  String get healthActivityTypeStrength => '근력 운동';

  @override
  String get healthActivityTypeMobility => '스트레칭';

  @override
  String get healthActivityTypeSports => '스포츠';

  @override
  String get healthActivityTypeOther => '기타';

  @override
  String get healthIntensityLight => '저강도';

  @override
  String get healthIntensityModerate => '중강도';

  @override
  String get healthIntensityVigorous => '고강도';

  @override
  String get healthRegionGlobal => '글로벌';

  @override
  String get healthRegionSouthAsian => '남아시아';

  @override
  String get healthRegionEastAsian => '동아시아';

  @override
  String get healthRegionMediterranean => '지중해';

  @override
  String get healthActivityLevel1Title => '기초와 습관 만들기';

  @override
  String get healthActivityLevel1Focus =>
      '오래 앉아 있는 패턴 깨기: 매일 10~15분 걷기, 틈새 운동, 일상 속 움직임 설계.';

  @override
  String get healthActivityLevel1Rule => '조건을 충족한 날 7일을 채우면 레벨 업.';

  @override
  String get healthActivityLevel2Title => '유산소 기초 다지기';

  @override
  String get healthActivityLevel2Focus =>
      '주 4~5일 20~30분 빠르게 걷기; 관절 부담이 적은 수영이나 자전거 추가.';

  @override
  String get healthActivityLevel2Rule => '충족한 날 14일 동안 유산소 기초를 유지하세요.';

  @override
  String get healthActivityLevel3Title => '기능성 근력';

  @override
  String get healthActivityLevel3Focus =>
      '주 2~3일 맨몸 서킷: 스쿼트, 인클라인 푸시업, 글루트 브릿지, 플랭크.';

  @override
  String get healthActivityLevel3Rule => '유산소 + 근력 조합을 충족한 날 20일 동안 유지하세요.';

  @override
  String get healthActivityLevel4Title => '건강 최적화 존';

  @override
  String get healthActivityLevel4Focus => '주 150분 중강도 유산소 + 전신 근력 운동 2회.';

  @override
  String get healthActivityLevel4Rule => '최적화는 계속돼요 — 루틴을 지키세요.';

  @override
  String get appDataResetNotice =>
      '이 기기의 데이터를 읽을 수 없어 초기화했어요. 계정을 사용 중이라면 백업에서 진행 상황을 복원하고 있어요.';

  @override
  String get appSaveFailedNotice =>
      '최근 변경 사항을 이 기기에 저장하지 못했어요. 남은 저장 공간을 확인하세요.';

  @override
  String get appStartingUp => '시작하는 중...';

  @override
  String get appStartupFailed => '앱을 시작하지 못했어요';

  @override
  String get appUnknownError => '알 수 없는 오류';

  @override
  String get appHabitNotFound => '습관을 찾을 수 없어요.';

  @override
  String get appQuestNotFound => '퀘스트를 찾을 수 없어요.';

  @override
  String get categoryFinances => '재정';

  @override
  String get categoryHealth => '건강';

  @override
  String get categoryHabits => '습관';

  @override
  String get categoryCustom => '커스텀';

  @override
  String get categoryFinancesTagline => '안정에서 부까지';

  @override
  String get categoryHealthTagline => '식단과 신체 활동';

  @override
  String get categoryHabitsTagline => '정체성을 만들고 저항을 이겨내요';

  @override
  String get categoryCustomTagline => '나만의 퀘스트';

  @override
  String get rankAwakened => '각성자';

  @override
  String get rankSeeker => '탐색자';

  @override
  String get rankAdept => '숙련자';

  @override
  String get rankVeteran => '베테랑';

  @override
  String get rankElite => '엘리트';

  @override
  String get rankSovereign => '군주';

  @override
  String rankBadgeLabel(String letter, String title) {
    return '$letter랭크 · $title';
  }

  @override
  String rankNextAt(String letter, int level) {
    return '레벨 $level에서 $letter랭크';
  }

  @override
  String get sharedNotFoundTitle => '찾을 수 없음';

  @override
  String get sharedPageNotFound => '존재하지 않는 페이지예요.';

  @override
  String get sharedBackToDashboard => '대시보드로 돌아가기';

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
    return '레벨 업! 레벨 $level에 도달했어요.';
  }

  @override
  String get notifyAllowRemindersTitle => '알림을 허용할까요?';

  @override
  String notifyAllowRemindersBody(String appName) {
    return '$appName에서는 직접 설정한 알림만 원하는 시간에 보내요. 그 외에는 보내지 않아요.';
  }

  @override
  String get notifyPermissionDenied => '알림이 꺼져 있어요. 시스템 설정에서 켤 수 있어요.';

  @override
  String get notifyChannelHabitsName => '습관 알림';

  @override
  String get notifyChannelHabitsDescription => '연속 기록을 이어가도록 돕는 알림';

  @override
  String get authNeedsConnection => '계정을 사용하려면 인터넷 연결이 필요해요. 나중에 다시 시도하세요.';

  @override
  String get authGoogleFailed => 'Google 로그인에 실패했어요. 다시 시도해 주세요.';

  @override
  String get authInvalidEmail => '이메일 주소가 올바르지 않아요.';

  @override
  String get authWrongCredentials => '이메일 또는 비밀번호가 올바르지 않아요.';

  @override
  String get authEmailInUse => '이미 사용 중인 이메일이에요.';

  @override
  String get authWeakPassword => '비밀번호는 6자 이상이어야 해요.';

  @override
  String get authRecentLogin => '계속하려면 다시 로그인해 주세요.';

  @override
  String get authNetworkFailed => '연결되어 있지 않아요. 온라인 상태에서 다시 시도하세요.';

  @override
  String get authTooManyRequests => '시도 횟수가 너무 많아요. 잠시 후 다시 시도하세요.';

  @override
  String get authFailed => '인증에 실패했어요.';

  @override
  String get authLocalHero => '로컬 용사';

  @override
  String get authGuestHero => '게스트 용사';

  @override
  String get authIntro =>
      '로그인하면 진행 상황을 백업하고 모든 기기에서 이어서 사용할 수 있어요. 게스트로 기록한 내용은 모두 유지돼요.';

  @override
  String get authContinueWithGoogle => 'Google로 계속하기';

  @override
  String get authEmailLabel => '이메일';

  @override
  String get authPasswordLabel => '비밀번호';

  @override
  String get authPleaseWait => '잠시만 기다려 주세요…';

  @override
  String get authCreateAccount => '계정 만들기';

  @override
  String get authSignIn => '로그인';

  @override
  String get authHaveAccount => '이미 계정이 있어요';

  @override
  String get authCreateNewAccount => '새 계정 만들기';

  @override
  String get authAccountsUnavailable =>
      '지금은 계정을 사용할 수 없어요. 앱은 계속 사용할 수 있고, 진행 상황은 이 기기에 저장돼요.';

  @override
  String get authContinueAsGuest => '게스트로 계속하기';

  @override
  String get profileTitle => '프로필';

  @override
  String get profileDefaultName => '용사';

  @override
  String get profileGuest => '게스트';

  @override
  String get profileXpByCategory => '영역별 XP';

  @override
  String get profileAccountSubtitleSignedIn => '백업, 로그아웃, 계정 삭제';

  @override
  String get profileAccountSubtitleGuest => '로그인해서 진행 상황을 백업하세요';

  @override
  String get accountTitle => '계정 및 동기화';

  @override
  String get accountDeleteTitle => '계정 삭제';

  @override
  String get accountSignInOrCreate => '로그인 또는 계정 만들기';

  @override
  String get accountSignOut => '로그아웃';

  @override
  String get accountSignOutConfirmTitle => '로그아웃할까요?';

  @override
  String get accountSignOutConfirmBody =>
      '진행 상황은 계정에 그대로 남아 있어요. 이 기기의 데이터는 지워지고 새 게스트 세션이 시작돼요.';

  @override
  String get accountSignedOut => '로그아웃했어요.';

  @override
  String get accountSignedIn => '로그인됨';

  @override
  String get accountBackedUpToAccount => '진행 상황이 계정에 백업되어 있어요.';

  @override
  String get accountGuest => '게스트';

  @override
  String get accountGuestCloudBody =>
      '진행 상황이 이 게스트 세션에 백업되어 있어요. 앱을 다시 설치하거나 기기를 바꿔도 유지하려면 로그인하세요.';

  @override
  String get accountGuestLocalTitle => '게스트 (이 기기 전용)';

  @override
  String get accountGuestLocalBody => '진행 상황은 이 기기에 저장돼요.';

  @override
  String get accountSyncOff => '동기화가 꺼져 있어요 — 진행 상황은 이 기기에 저장돼요.';

  @override
  String get accountSyncOffline => '오프라인 — 다시 연결되면 변경 사항이 업로드돼요.';

  @override
  String get accountSyncing => '동기화 중…';

  @override
  String get accountUpToDate => '최신 상태예요.';

  @override
  String accountUpToDateAt(String time) {
    return '최신 상태 · $time';
  }

  @override
  String get accountSyncError => '일부 변경 사항이 아직 업로드되지 않았어요 — 자동으로 다시 시도하고 있어요.';

  @override
  String get accountSyncNow => '지금 동기화';

  @override
  String get accountDeleteConfirmTitle => '계정과 데이터를 삭제할까요?';

  @override
  String get accountDeleteConfirmBody =>
      '계정과 지금까지 기록한 모든 데이터(습관, 건강, 재정, 퀘스트, XP)가 클라우드와 이 기기에서 영구 삭제돼요. 되돌릴 수 없어요.';

  @override
  String get accountDeleteGoogleReauth => '확인을 위해 Google로 다시 로그인하라는 요청이 표시돼요.';

  @override
  String get accountConfirmPassword => '비밀번호 확인';

  @override
  String get accountDeleteForever => '영구 삭제';

  @override
  String get accountDeleted => '계정과 데이터가 삭제되었어요.';

  @override
  String get accountDeleteFailed => '삭제에 실패했어요. 다시 시도해 주세요.';

  @override
  String get accountDeleteDescription => '계정과 기록한 모든 데이터를 클라우드와 이 기기에서 삭제해요.';

  @override
  String get accountDeleteButton => '계정 및 데이터 삭제';

  @override
  String get privacyTitle => '개인정보 처리방침';

  @override
  String get questsScreenTitle => '커스텀';

  @override
  String get questsEmptyHint => '아직 커스텀 퀘스트가 없어요. 퀘스트를 만들어 XP를 모으세요.';

  @override
  String get questsArchivedHeader => '보관됨';

  @override
  String get questsNewQuestButton => '새 퀘스트';

  @override
  String get questsSummaryTitle => '나만의 퀘스트라인을 설계하세요';

  @override
  String get questsSummaryBody =>
      '개인 목표를 만들고, 레벨마다 마일스톤으로 나눈 뒤, 마일스톤을 완료해 레벨을 올리세요. 레벨 5개를 마치면 퀘스트가 완료돼요.';

  @override
  String get questsActiveQuestsStat => '진행 중인 퀘스트';

  @override
  String get questsCompletedMilestonesStat => '완료한 마일스톤';

  @override
  String questsCardStatusCompleted(int level) {
    return '완료 · 레벨 $level';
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
      other: '마일스톤 $completed/$total',
    );
    return '레벨 $level/$maxLevel · $_temp0';
  }

  @override
  String get questsDetailTitle => '퀘스트 상세';

  @override
  String get questsNotFound => '퀘스트를 찾을 수 없어요';

  @override
  String get questsDeleteDialogTitle => '퀘스트를 삭제할까요?';

  @override
  String questsDeleteDialogBody(String title) {
    return '\"$title\" 퀘스트와 모든 마일스톤, 그리고 획득한 XP가 삭제돼요.';
  }

  @override
  String questsLevelUpToast(int level) {
    return '퀘스트 레벨 업! 레벨 $level — 이 레벨의 마일스톤을 추가하세요.';
  }

  @override
  String get questsCompleteToast => '퀘스트 완료! 🏆';

  @override
  String questsLevelMilestonesHeader(int level) {
    return '레벨 $level 마일스톤';
  }

  @override
  String get questsAddMilestoneLabel => '마일스톤 추가';

  @override
  String get questsNoMilestonesHint => '이 레벨에는 아직 마일스톤이 없어요. 위에서 추가하세요.';

  @override
  String get questsEarlierLevelsHeader => '이전 레벨';

  @override
  String questsPastMilestone(int level, String title) {
    return 'Lv.$level · $title';
  }

  @override
  String questsCompletedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString에 퀘스트를 완료했어요.';
  }

  @override
  String get questsFinalLevelRequirement => '최종 레벨: 모든 마일스톤을 완료하면 퀘스트가 끝나요.';

  @override
  String questsLevelRequirement(int level, int nextLevel) {
    return '레벨 $level의 마일스톤을 모두 완료하면 레벨 $nextLevel에 도달해요.';
  }

  @override
  String questsLevelOfMax(int level, int maxLevel) {
    return '레벨 $level / $maxLevel';
  }

  @override
  String get questsCompletedButton => '완료됨';

  @override
  String get questsCompleteQuestButton => '퀘스트 완료';

  @override
  String get questsLevelUpButton => '레벨 업';

  @override
  String get questsRestoreQuestButton => '퀘스트 복원';

  @override
  String get questsArchiveQuestButton => '퀘스트 보관';

  @override
  String get questsDeleteQuestButton => '퀘스트 삭제';

  @override
  String get questsRenameMilestoneTitle => '마일스톤 이름 변경';

  @override
  String get questsMilestoneTitleLabel => '마일스톤 이름';

  @override
  String get questsEditorEditTitle => '퀘스트 수정';

  @override
  String get questsEditorNewTitle => '새 퀘스트';

  @override
  String get questsTitleLabel => '퀘스트 이름';

  @override
  String get questsTitleHint => '예: 기타 솔로 배우기';

  @override
  String get questsTitleRequired => '퀘스트 이름을 입력하세요';

  @override
  String get questsDescriptionLabel => '설명';

  @override
  String get questsDescriptionHint => '성공하면 어떤 모습일까요?';

  @override
  String get questsEditorMilestonesHelp =>
      '모두 완료하면 레벨 2에 도달해요. 다음 레벨의 마일스톤은 그 레벨에 도달했을 때 추가해요.';

  @override
  String questsMilestoneNumberLabel(int number) {
    return '마일스톤 $number';
  }

  @override
  String get questsOptionalHint => '선택 사항';

  @override
  String get questsSaveChangesButton => '변경 사항 저장';

  @override
  String get questsCreateQuestButton => '퀘스트 만들기';
}
