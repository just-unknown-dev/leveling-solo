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
  String get commonClose => '닫기';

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

    return '${valueString}kcal';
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
  String get financeCapReachedTitle => '월 한도 도달';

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
  String get habitsCompletedToday => '오늘 완료';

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
      zero: '아직 연속 기록 없음',
    );
    return '$_temp0';
  }

  @override
  String habitsStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count주 연속',
      zero: '아직 연속 기록 없음',
    );
    return '$_temp0';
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
  String get categoryCustom => '퀘스트';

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
  String get questsScreenTitle => '퀘스트';

  @override
  String get questsArchivedHeader => '보관됨';

  @override
  String get questsNewQuestButton => '새 퀘스트';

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
  String get questsSaveChangesButton => '변경 사항 저장';

  @override
  String get questsCreateQuestButton => '퀘스트 만들기';

  @override
  String get navToday => '오늘';

  @override
  String get navHabits => '습관';

  @override
  String get navHealth => '건강';

  @override
  String get navMoney => '재정';

  @override
  String get navQuests => '퀘스트';

  @override
  String get undoAction => '되돌리기';

  @override
  String appRankGemLabel(String letter) {
    return '$letter랭크';
  }

  @override
  String get appBackToToday => '오늘로 돌아가기';

  @override
  String get habitsDisciplineLabel => '수련';

  @override
  String habitsTodayDone(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String habitsCompleteHabitAction(String name) {
    return '$name 완료하기';
  }

  @override
  String habitsDoneTodayStatus(String name) {
    return '$name, 오늘 완료';
  }

  @override
  String habitsDoneThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이번 주 $count회 완료',
    );
    return '$_temp0';
  }

  @override
  String habitsRestMeta(String schedule, String detail) {
    return '$schedule · $detail';
  }

  @override
  String habitsCompletedSnack(String name) {
    return '오늘의 $name 완료';
  }

  @override
  String habitsArchivedSnack(String name) {
    return '$name 보관됨';
  }

  @override
  String get habitsMoreOptions => '옵션 더보기';

  @override
  String get habitsFewerTimesPerWeek => '주당 횟수 줄이기';

  @override
  String get habitsMoreTimesPerWeek => '주당 횟수 늘리기';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSubtitle => '테마, 소리, 짝꿍';

  @override
  String get settingsAppearance => '화면';

  @override
  String get settingsTheme => '테마';

  @override
  String get settingsThemeSystem => '시스템';

  @override
  String get settingsThemeNight => '밤';

  @override
  String get settingsThemeDay => '낮';

  @override
  String get settingsThemeHint => '‘시스템’은 기기의 라이트/다크 모드 설정을 따라요.';

  @override
  String get settingsFeedback => '소리 및 진동';

  @override
  String get settingsSound => '효과음';

  @override
  String get settingsSoundHint => '무언가를 끝냈을 때 부드러운 소리가 나요.';

  @override
  String get settingsSoundWebNote => '웹에서는 아직 소리를 지원하지 않아요';

  @override
  String get settingsHaptics => '진동';

  @override
  String get settingsHapticsHint => '탭하거나 보상을 받을 때 가볍게 진동해요.';

  @override
  String get settingsCompanion => '짝꿍';

  @override
  String settingsCompanionShow(String name) {
    return '$name 보이기';
  }

  @override
  String settingsCompanionHint(String name) {
    return '일부 화면에서 $name의 짧고 다정한 한마디가 보여요.';
  }

  @override
  String get settingsPipName => '짝꿍 이름';

  @override
  String get settingsPipNameHelper => '입력을 마치면 저장돼요.';

  @override
  String settingsPipNameSaved(String name) {
    return '$name, 좋은 이름이에요.';
  }

  @override
  String get settingsAccountSection => '계정 및 개인정보';

  @override
  String get profileStatus => '상태';

  @override
  String get profileLevelLabel => '레벨';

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

    return '레벨 $level까지 $xpString XP';
  }

  @override
  String get profileXpByArea => '영역별 XP';

  @override
  String get profileBadges => '배지';

  @override
  String profileBadgesCount(int earned, int total) {
    return '$earned / $total';
  }

  @override
  String get profileBadgesSeeAll => '모두 보기';

  @override
  String get profileBadgesEmpty => '첫 배지까지 작은 한 걸음이면 돼요.';

  @override
  String get profileShop => '상점';

  @override
  String get profileShopSubtitle => '빛방울로 짝꿍에게 줄 선물 사기';

  @override
  String get achTitle => '업적';

  @override
  String achEarnedCount(int earned, int total) {
    return '$total개 중 $earned개 달성';
  }

  @override
  String get achTitleHint => '칭호가 딸린 배지도 있어요. 획득한 배지를 탭하면 칭호로 사용할 수 있어요.';

  @override
  String achCurrentTitle(String title) {
    return '내 칭호: $title';
  }

  @override
  String achEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString 획득';
  }

  @override
  String get achLocked => '잠김';

  @override
  String achUnlocksTitle(String title) {
    return '칭호: $title';
  }

  @override
  String get achWearing => '사용 중인 칭호';

  @override
  String get achUseTitle => '칭호 사용';

  @override
  String get achRemoveTitle => '칭호 해제';

  @override
  String achTitleSet(String title) {
    return '이제부터 $title!';
  }

  @override
  String get achTitleCleared => '칭호를 해제했어요.';

  @override
  String get achTierBronze => '브론즈';

  @override
  String get achTierSilver => '실버';

  @override
  String get achTierGold => '골드';

  @override
  String get achTierPlatinum => '플래티넘';

  @override
  String get achFirstHabitName => '첫걸음';

  @override
  String get achStreak7Name => '꾸준함';

  @override
  String get achStreak30Name => '꺾이지 않는 마음';

  @override
  String get achMeals50Name => '든든한 식탁';

  @override
  String get achMoves25Name => '부지런한 발걸음';

  @override
  String get achSpends100Name => '가계부 달인';

  @override
  String get achMilestones10Name => '마일스톤 장인';

  @override
  String get achQuestCompleteName => '퀘스트 완료';

  @override
  String achRankName(String letter) {
    return '$letter랭크';
  }

  @override
  String get achFirstBossName => '보스 격파';

  @override
  String get achBossHunterName => '보스 사냥꾼';

  @override
  String get achFirstPlayName => '놀이 시간';

  @override
  String get achFirstPurchaseName => '첫 보물';

  @override
  String get achFullyGrownName => '완전한 성장';

  @override
  String achHabitsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '습관을 $count회 완료하세요.',
      one: '처음으로 습관을 완료하세요.',
    );
    return '$_temp0';
  }

  @override
  String achStreakDesc(int count) {
    return '습관 하나로 $count회 연속 기록을 달성하세요.';
  }

  @override
  String achMealsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '식사를 $count회 기록하세요.',
      one: '식사를 기록하세요.',
    );
    return '$_temp0';
  }

  @override
  String achMovesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'XP를 얻는 활동을 $count회 기록하세요.',
      one: 'XP를 얻는 활동을 기록하세요.',
    );
    return '$_temp0';
  }

  @override
  String achTransactionsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '거래를 $count건 기록하세요.',
      one: '거래를 기록하세요.',
    );
    return '$_temp0';
  }

  @override
  String achMilestonesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '퀘스트 마일스톤을 $count개 달성하세요.',
      one: '퀘스트 마일스톤을 달성하세요.',
    );
    return '$_temp0';
  }

  @override
  String achQuestsDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '퀘스트를 $count개 완료하세요.',
      one: '퀘스트를 완료하세요.',
    );
    return '$_temp0';
  }

  @override
  String achLevelDesc(int level) {
    return '레벨 $level에 도달하세요.';
  }

  @override
  String achBossesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '주간 보스를 $count번 물리치세요.',
      one: '주간 보스를 물리치세요.',
    );
    return '$_temp0';
  }

  @override
  String achPlaysDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '숲에서 보상 플레이를 $count회 마치세요.',
      one: '숲에서 보상 플레이를 마치세요.',
    );
    return '$_temp0';
  }

  @override
  String achPurchasesDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '상점에서 물건을 $count개 사세요.',
      one: '상점에서 무언가를 사세요.',
    );
    return '$_temp0';
  }

  @override
  String achFullyGrownDesc(int level) {
    return '레벨 $level에 도달해 짝꿍을 끝까지 키워 주세요.';
  }

  @override
  String get achTitleSteady => '꾸준한 자';

  @override
  String get achTitleUnbroken => '꺾이지 않는 자';

  @override
  String get achTitlePathfinder => '개척자';

  @override
  String get achTitleBossbreaker => '보스 격파자';

  @override
  String get achTitleBossHunter => '보스 사냥꾼';

  @override
  String get achTitleGroveKeeper => '숲지기';

  @override
  String get authOr => '또는';

  @override
  String get authShowPassword => '비밀번호 보기';

  @override
  String get authHidePassword => '비밀번호 숨기기';

  @override
  String get authGuestNote => '프로필에서 언제든 로그인할 수 있어요.';

  @override
  String get accountStatus => '계정';

  @override
  String get accountSync => '동기화';

  @override
  String healthKcalLeft(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '${valueString}kcal 남음';
  }

  @override
  String healthKcalOver(int value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    return '${valueString}kcal 초과';
  }

  @override
  String get healthMealsToday => '오늘의 식사';

  @override
  String get healthRecentSessions => '최근 세션';

  @override
  String healthDeleteTooltip(String name) {
    return '$name 삭제';
  }

  @override
  String healthEntryRemoved(String name) {
    return '$name 삭제됨';
  }

  @override
  String get healthRecentFoods => '최근';

  @override
  String healthStepDown(String amount) {
    return '$amount만큼 줄이기';
  }

  @override
  String healthStepUp(String amount) {
    return '$amount만큼 늘리기';
  }

  @override
  String get questsHudLabel => '퀘스트 라인';

  @override
  String get questsPipIntro =>
      '퀘스트는 큰 목표를 작은 단계로 나눈 거예요. 하나 골라 시작하거나 직접 만들어 보세요.';

  @override
  String get questsStartWithHeader => '추천 퀘스트';

  @override
  String questsTemplateMeta(int levels, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps단계로 시작',
    );
    return '총 $levels레벨 · $_temp0';
  }

  @override
  String get questsTemplateRunTitle => '10km 완주하기';

  @override
  String get questsTemplateRunStep1 => '쉬지 않고 2km 달리기';

  @override
  String get questsTemplateRunStep2 => '일주일에 세 번 달리기';

  @override
  String get questsTemplateRunStep3 => '10km 달릴 날짜 정하기';

  @override
  String get questsTemplateReadTitle => '올해 책 12권 읽기';

  @override
  String get questsTemplateReadStep1 => '첫 번째 책 고르기';

  @override
  String get questsTemplateReadStep2 => '일주일 동안 매일 20쪽 읽기';

  @override
  String get questsTemplateReadStep3 => '첫 번째 책 다 읽기';

  @override
  String get questsTemplateFundTitle => '3개월 치 비상금 모으기';

  @override
  String get questsTemplateFundStep1 => '한 달 필수 생활비 계산하기';

  @override
  String get questsTemplateFundStep2 => '별도의 저축 계좌 만들기';

  @override
  String get questsTemplateFundStep3 => '매달 자동이체 설정하기';

  @override
  String get questsCreateOwnButton => '나만의 퀘스트 만들기';

  @override
  String questsCardLevel(int level, int maxLevel) {
    return 'Lv.$level/$maxLevel';
  }

  @override
  String questsCardMilestones(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '마일스톤 $done/$total',
      zero: '아직 마일스톤 없음',
    );
    return '$_temp0';
  }

  @override
  String get questsStatusCompleted => '완료';

  @override
  String get questsCardReadyToLevelUp => '레벨 업 가능';

  @override
  String get questsCardReadyToComplete => '완료 가능';

  @override
  String questsMilestonesDoneSemantics(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '마일스톤 $total개 중 $done개 완료',
    );
    return '$_temp0';
  }

  @override
  String get questsLevelLabel => '레벨';

  @override
  String get questsQuestMenuTooltip => '퀘스트 옵션';

  @override
  String get questsMilestoneMenuTooltip => '마일스톤 옵션';

  @override
  String get questsUnarchiveQuestButton => '퀘스트 보관 해제';

  @override
  String get questsArchivedToast => '퀘스트를 보관했어요';

  @override
  String get questsDeletedToast => '퀘스트를 삭제했어요';

  @override
  String get questsMilestoneDeletedToast => '마일스톤을 삭제했어요';

  @override
  String get questsArchivedNote => '보관된 퀘스트예요. 이어서 하려면 보관을 해제하세요.';

  @override
  String get questsNoMilestonesYet => '이 레벨에는 아직 마일스톤이 없어요.';

  @override
  String questsMilestoneLimitHint(int max) {
    return '레벨마다 마일스톤은 최대 $max개까지예요.';
  }

  @override
  String get questsRenameMilestoneAction => '이름 변경';

  @override
  String questsRemoveMilestoneTooltip(int number) {
    return '마일스톤 $number 삭제';
  }

  @override
  String get questsMilestoneRequired => '마일스톤을 하나 이상 추가하세요';

  @override
  String get financeMoneyPathLabel => '재정 여정';

  @override
  String get financeTipsLabel => '팁';

  @override
  String get financeLevelGuideTitle => '카드, 대출, 일상 지출';

  @override
  String financeCardsLoansStatus(String status) {
    return '카드 및 대출 · $status';
  }

  @override
  String financeEverydaySpendingStatus(String status) {
    return '일상 지출 · $status';
  }

  @override
  String get financeNotSpentLabel => '남은 돈';

  @override
  String get financeTransactionsTitle => '거래 내역';

  @override
  String financeTransactionDeleted(String label) {
    return '$label 삭제됨';
  }

  @override
  String get financeDateLabel => '날짜';

  @override
  String get financeDateEarlier => '이전 날짜';

  @override
  String financeDatePickerHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '최대 $days일 전까지 기록할 수 있어요',
    );
    return '$_temp0';
  }

  @override
  String get financeTagsAndNote => '태그 및 메모';

  @override
  String get financeBaselineTitle => '기준 설정하기';

  @override
  String get financeBaselineBody => '월수입과 은행 잔고를 입력하면 시작 레벨을 알 수 있어요. 금방 끝나요.';

  @override
  String get financeBaselineAction => '기준 설정';

  @override
  String get financeOnboardingPrivacy => '입력한 숫자는 이 기기와 비공개 백업에만 저장돼요.';

  @override
  String financeOnboardingTargets(String budget, String savings) {
    return '시작 목표: 매달 최대 $budget 지출, $savings 저축. 언제든 바꿀 수 있어요.';
  }

  @override
  String get bossNameSnoozeSlime => '쿨쿨 슬라임';

  @override
  String get bossNameDoomscrollWisp => '스크롤 도깨비불';

  @override
  String get bossNameClutterGolem => '잡동사니 골렘';

  @override
  String get bossNameImpulseImp => '꼬마 지름신';

  @override
  String get bossFlavourSnoozeSlime => '알람의 ‘다시 알림’ 버튼을 좀 지나치게 좋아해요.';

  @override
  String get bossFlavourDoomscrollWisp => '“딱 하나만 더” 넘길 때마다 더 밝게 빛나요.';

  @override
  String get bossFlavourClutterGolem => '제자리로 돌아가지 못한 물건들이 모인 다정한 더미예요.';

  @override
  String get bossFlavourImpulseImp => '필요 없던 물건에 쓸 동전을 슬쩍 낚아채요.';

  @override
  String get bossSpriteSnoozeSlime => '쿨쿨 슬라임, 수면 모자를 쓴 졸린 슬라임';

  @override
  String get bossSpriteDoomscrollWisp => '스크롤 도깨비불, 휴대폰 불빛을 받은 작은 도깨비불';

  @override
  String get bossSpriteClutterGolem => '잡동사니 골렘, 상자와 책이 쌓인 다정한 더미';

  @override
  String get bossSpriteImpulseImp => '꼬마 지름신, 동전을 꼭 끌어안은 작은 요정';

  @override
  String get bossScreenLabel => '주간 보스';

  @override
  String bossDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 남음',
      one: '마지막 날',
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
    return '보스 체력 $max 중 $hp';
  }

  @override
  String bossRule(int cap) {
    return '이번 주에 기록한 습관, 식사, 운동, 재정 기록이 모두 보스에게 타격을 주고, 퀘스트 완료와 레벨 업이 가장 큰 타격을 줘요. 보스는 하루에 최대 $cap의 피해만 받아요.';
  }

  @override
  String get bossLastHits => '최근 타격';

  @override
  String get bossNoHits => '아직 타격이 없어요. 습관을 완료하거나 식사를 기록해 첫 타격을 날려 보세요.';

  @override
  String bossDamage(int damage) {
    return '−$damage';
  }

  @override
  String bossHitSemantics(String label, int damage) {
    return '$label, 피해 $damage';
  }

  @override
  String get bossHitHabit => '습관 완료';

  @override
  String get bossHitMeal => '식사 기록';

  @override
  String get bossHitActivity => '활동';

  @override
  String get bossHitMoney => '재정 기록';

  @override
  String get bossHitMilestone => '마일스톤';

  @override
  String get bossHitLevelUp => '레벨 업';

  @override
  String get bossHitQuest => '퀘스트 완료';

  @override
  String get bossHitOther => '진행';

  @override
  String get bossRewardTitle => '일요일까지 물리치세요';

  @override
  String bossRewardBody(int motes) {
    return '빛방울 $motes개. 첫 번째와 네 번째 보스는 칭호도 줘요.';
  }

  @override
  String bossDefeatedTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.EEEE(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString에 물리쳤어요';
  }

  @override
  String bossDefeatedBody(int motes) {
    return 'Pip의 숲에 빛방울 +$motes. 월요일에 새 보스가 찾아와요.';
  }

  @override
  String get bossDefeatedBadge => '격파';

  @override
  String get bossLastWeekLabel => '지난주';

  @override
  String bossLastWeekBeaten(String name) {
    return '$name 퇴치에 성공했어요.';
  }

  @override
  String bossLastWeekEscaped(String name, int hp) {
    return '$name, HP $hp 남기고 달아났어요. 이번 주는 새로운 시작이에요.';
  }

  @override
  String get shopScreenLabel => '상점';

  @override
  String get shopTitle => 'Pip을 위한 선물';

  @override
  String shopMotesSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '빛방울 $count개',
    );
    return '$_temp0';
  }

  @override
  String get shopTabAccessories => '액세서리';

  @override
  String get shopTabDecorations => '장식';

  @override
  String get shopHint =>
      '빛방울은 Pip의 숲 보상 플레이, 업적, 주간 보스에서 얻어요. XP에는 영향을 주지 않아요.';

  @override
  String get shopUnfundedTitle => '빛방울을 기다리는 구매가 있어요';

  @override
  String shopUnfundedBody(String items) {
    return '빛방울이 모자랄 때 다른 기기에서 구매한 항목이 있어요: $items. 빛방울이 충분해지면 자동으로 잠금 해제돼요.';
  }

  @override
  String get shopStateWearing => '착용 중';

  @override
  String get shopStateOwned => '보유 중';

  @override
  String get shopStateInGrove => '숲에 있음';

  @override
  String get shopStateHidden => '숨김';

  @override
  String shopStateLocked(String letter) {
    return '$letter랭크에서 잠금 해제';
  }

  @override
  String shopStateNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '빛방울 $count개 더 필요',
    );
    return '$_temp0';
  }

  @override
  String get shopStateWaiting => '빛방울 대기 중';

  @override
  String get shopItemBandana => '반다나';

  @override
  String get shopItemBell => '방울';

  @override
  String get shopItemCape => '망토';

  @override
  String get shopItemLeafWings => '잎사귀 날개';

  @override
  String get shopItemLantern => '등불';

  @override
  String get shopItemBook => '책';

  @override
  String get shopItemLanternPost => '가로등';

  @override
  String get shopItemFlowerBed => '꽃밭';

  @override
  String get shopItemBench => '벤치';

  @override
  String get shopItemStonePath => '징검돌';

  @override
  String get shopItemStarMobile => '별 모빌';

  @override
  String get shopItemKoi => '비단잉어';

  @override
  String get shopDescBandana => '작은 모험에 어울리는 부드러운 스카프.';

  @override
  String get shopDescBell => 'Pip이 폴짝 뛸 때마다 딸랑거리는 작은 방울.';

  @override
  String get shopDescCape => '용감한 날을 위한 짧은 망토.';

  @override
  String get shopDescLeafWings => '날개처럼 팔랑이는 잎사귀 두 장.';

  @override
  String get shopDescLantern => '늦은 산책길을 밝혀 줄 작은 등불.';

  @override
  String get shopDescBook => '조용한 순간을 위한 손바닥만 한 책.';

  @override
  String get shopDescLanternPost => '길가를 밝히는 따스한 불빛.';

  @override
  String get shopDescFlowerBed => '잔잔하게 피어난 꽃들.';

  @override
  String get shopDescBench => '잠시 앉아 쉬어 갈 자리.';

  @override
  String get shopDescStonePath => '풀밭을 가로지르는 징검돌.';

  @override
  String get shopDescStarMobile => '바람에 빙글빙글 도는 작은 별들.';

  @override
  String get shopDescKoi => '연못을 느긋하게 헤엄치는 행복한 비단잉어.';

  @override
  String get shopSlotNeck => '목에 착용';

  @override
  String get shopSlotBack => '등에 착용';

  @override
  String get shopSlotHeld => '손에 들기';

  @override
  String get shopDecorationNote => 'Pip의 숲에 놓여요';

  @override
  String shopPreviewAccessory(String item) {
    return 'Pip, $item 착용 중';
  }

  @override
  String shopBuyButton(int price) {
    return '빛방울 $price개로 구매';
  }

  @override
  String shopBuyConfirmTitle(String item) {
    return '$item 구매할까요?';
  }

  @override
  String shopBuyConfirmBody(int price, int left) {
    return '빛방울 $price개가 필요해요. 구매 후 $left개가 남아요.';
  }

  @override
  String get shopBuyConfirm => '구매';

  @override
  String shopResultOk(String item) {
    return '$item 획득!';
  }

  @override
  String get shopResultNotEnough => '아직 빛방울이 부족해요.';

  @override
  String shopResultRankLocked(String letter) {
    return '$letter랭크에서 잠금 해제돼요.';
  }

  @override
  String get shopResultAlreadyOwned => '이미 가지고 있어요.';

  @override
  String get shopResultUnknown => '이 아이템은 더 이상 상점에 없어요.';

  @override
  String shopNotEnoughHint(int balance) {
    return '빛방울이 $balance개 있어요. 숲의 보상 플레이와 주간 보스로 더 모을 수 있어요.';
  }

  @override
  String shopLockedHint(String letter, int level) {
    return '$letter랭크(레벨 $level)에 도달하면 살 수 있어요.';
  }

  @override
  String shopWaitingHint(int price) {
    return '다른 기기에서 구매했어요. 빛방울 $price개가 모이면 잠금 해제돼요.';
  }

  @override
  String get shopLockedButton => '잠김';

  @override
  String get shopWear => '착용';

  @override
  String get shopTakeOff => '벗기';

  @override
  String shopWearReplaces(String item) {
    return 'Pip이 $item 대신 이걸 착용해요.';
  }

  @override
  String get shopShowInGrove => '숲에 두기';

  @override
  String get shopHideFromGrove => '숲에서 숨기기';

  @override
  String pipSemantics(String name, String mood, String form) {
    return '$name, $mood, 모습: $form';
  }

  @override
  String get pipMoodNeutral => '차분함';

  @override
  String get pipMoodHappy => '행복함';

  @override
  String get pipMoodCheer => '환호 중';

  @override
  String get pipMoodThinking => '생각 중';

  @override
  String get pipMoodSleepy => '졸림';

  @override
  String get pipFormSprout => '새싹';

  @override
  String get pipFormTwoLeaves => '두 잎';

  @override
  String get pipFormBud => '꽃봉오리';

  @override
  String get pipFormBloom => '만개';

  @override
  String get pipFormLeafCrown => '잎사귀 왕관';

  @override
  String get pipFormCrown => '왕관';

  @override
  String pipNoticeHint(String name) {
    return '$name의 숲 열기';
  }

  @override
  String get pipLineAllDone => '오늘 할 일을 모두 마쳤어요. 수고했어요.';

  @override
  String pipLineStreakAtRisk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 습관 $count개만 더 하면 연속 기록이 이어져요.',
      one: '오늘 습관 하나만 더 하면 연속 기록이 이어져요.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineLateNight => '늦었어요. 남은 건 내일 해도 괜찮아요.';

  @override
  String get pipLineMissedYesterday => '어제 놓쳤나요? 한 번은 괜찮아요. 두 번만 놓치지 않으면 돼요.';

  @override
  String get pipLineMealNotLogged => '오늘은 아직 식사 기록이 없어요. 하나 추가해 볼까요?';

  @override
  String pipLineCloseToLevel(int xp, int level) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '레벨 $level까지 $xpString XP 남았어요. 거의 다 왔어요.';
  }

  @override
  String pipLineEvolutionSoon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count레벨만 더 오르면 다음 모습이 돼요.',
      one: '한 레벨만 더 오르면 다음 모습이 돼요.',
    );
    return '$_temp0';
  }

  @override
  String get pipLineRestDay => '오늘은 할 습관이 없어요. 쉬는 것도 성장이에요.';

  @override
  String get pipLineNewUser => '작은 것 하나부터 시작해요. 기록은 제가 챙길게요.';

  @override
  String pipLineQuestsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일일 퀘스트가 $count개 남았어요. 작은 걸음도 소중해요.',
      one: '일일 퀘스트가 하나 남았어요. 작은 걸음도 소중해요.',
    );
    return '$_temp0';
  }

  @override
  String todayDateLabel(String weekday, String date) {
    return '$date · $weekday';
  }

  @override
  String todayGreetingMorning(String name) {
    return '좋은 아침이에요, $name 님';
  }

  @override
  String todayGreetingAfternoon(String name) {
    return '좋은 오후예요, $name 님';
  }

  @override
  String todayGreetingEvening(String name) {
    return '좋은 저녁이에요, $name 님';
  }

  @override
  String get todayGreetingMorningPlain => '좋은 아침이에요';

  @override
  String get todayGreetingAfternoonPlain => '좋은 오후예요';

  @override
  String get todayGreetingEveningPlain => '좋은 저녁이에요';

  @override
  String get todayProfileTooltip => '프로필';

  @override
  String get todayStatusLabel => '상태';

  @override
  String get todayLevelLabel => '레벨';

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

    return '레벨 $level까지 $xpString XP';
  }

  @override
  String todayXpBarLabel(int level) {
    return '레벨 $level까지의 XP';
  }

  @override
  String todayStatHabitsValue(int done, int total) {
    return '$done/$total';
  }

  @override
  String todayStatHabitsSemantics(int done, int total) {
    return '습관: 오늘 $total개 중 $done개 완료';
  }

  @override
  String todayStatHealthSemantics(int kcal) {
    final intl.NumberFormat kcalNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kcalString = kcalNumberFormat.format(kcal);

    return '건강: 오늘 ${kcalString}kcal 기록';
  }

  @override
  String todayStatMoneySemantics(String amount) {
    return '재정: 이번 달 수지 $amount';
  }

  @override
  String todayStatQuestsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '퀘스트: $count개 진행 중',
    );
    return '$_temp0';
  }

  @override
  String get todayStatNone => '–';

  @override
  String todayStatNoneSemantics(String area) {
    return '$area: 아직 없음';
  }

  @override
  String get todayDailyQuests => '일일 퀘스트';

  @override
  String todayQuestsProgress(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String get todayQuestsEmpty => '오늘은 할 일이 없어요. 여유를 즐기세요.';

  @override
  String get todayQuestMeal => '식사 기록하기';

  @override
  String todayQuestMove(int minutes) {
    return '$minutes분 움직이기';
  }

  @override
  String get todayQuestSpend => '오늘의 지출 기록하기';

  @override
  String get todayQuestSetupHabit => '첫 습관 시작하기';

  @override
  String get todayQuestSetupHabitSubtitle => '매일 할 수 있는 작은 일';

  @override
  String get todayQuestSetupQuest => '퀘스트 시작하기';

  @override
  String get todayQuestSetupQuestSubtitle => '작은 단계로 나눈 큰 목표';

  @override
  String get todayQuestSetupMoney => '재정 기록 설정하기';

  @override
  String get todayQuestSetupMoneySubtitle => '1분 정도면 충분해요';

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
    return '완료하기: $title';
  }

  @override
  String todayDoneStatus(String title) {
    return '$title, 완료';
  }

  @override
  String todayUndoAction(String title) {
    return '완료 취소: $title';
  }

  @override
  String todayQuestDoneSnack(String title) {
    return '$title 완료';
  }

  @override
  String todayQuestDoneXpSnack(String title, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '$title 완료 · +$xpString XP';
  }

  @override
  String onboardingStep(int step, int total) {
    return '$total단계 중 $step단계';
  }

  @override
  String get onboardingSkip => '건너뛰기';

  @override
  String get onboardingBack => '뒤로';

  @override
  String get onboardingContinue => '계속';

  @override
  String onboardingMeetPip(String name) {
    return '안녕하세요, 저는 $name! 곁에서 성장을 기록하고, 살며시 챙겨 드릴게요.';
  }

  @override
  String onboardingPipForm(String rank, String form) {
    return '$rank랭크 · $form';
  }

  @override
  String get onboardingNameQuestion => '뭐라고 불러 드릴까요?';

  @override
  String get onboardingNameHint => '이름';

  @override
  String get onboardingNameNote => '나중에 프로필에서 바꿀 수 있어요.';

  @override
  String onboardingFocusGreeting(String name) {
    return '$name 님, 반가워요.';
  }

  @override
  String get onboardingFocusQuestion => '어떤 부분에 집중하고 싶나요?';

  @override
  String get onboardingFocusNote =>
      '원하는 만큼 고르세요. 일일 퀘스트가 여기에 맞춰져요. 아무것도 안 고르면 전부 포함돼요.';

  @override
  String get onboardingHabitQuestion => '첫 습관을 골라 보세요';

  @override
  String get onboardingHabitNote => '작을수록 좋아요. 언제든 바꿀 수 있어요.';

  @override
  String get onboardingHabitStart => '이 습관으로 시작하기';

  @override
  String get onboardingFinish => '시작하기';

  @override
  String get onboardingHabitRead => '10쪽 읽기';

  @override
  String get onboardingHabitWater => '물 한 잔 마시기';

  @override
  String get onboardingHabitWalk => '10분 걷기';

  @override
  String get onboardingHabitStretch => '5분 스트레칭';

  @override
  String get onboardingHabitMeditate => '5분 명상';

  @override
  String get onboardingHabitPlan => '내일 계획하기';

  @override
  String onboardingHabitMeta(String category, int minutes) {
    return '$category · 하루 $minutes분';
  }

  @override
  String get onboardingHabitCreateError =>
      '습관을 추가하지 못했어요. 나중에 습관 탭에서 추가할 수 있어요.';

  @override
  String get groveHud => 'Pip의 숲';

  @override
  String get groveTitle => '잠시 쉬어 가요';

  @override
  String get groveSceneLabel => 'Pip의 숲: 연못, 빛나는 나무, 주간 게시판';

  @override
  String get groveHop => 'Pip 폴짝';

  @override
  String get groveHopHint => '연못에서 폴짝폴짝 뛰는 게임 하기';

  @override
  String get groveBreathe => '숨 고르기';

  @override
  String get groveBreatheHint => 'Pip과 함께 천천히 호흡하기';

  @override
  String get groveBoss => '주간 보스';

  @override
  String get groveBossHint => '이번 주 보스 보기';

  @override
  String get groveShop => '상점';

  @override
  String get groveGames => '게임';

  @override
  String get groveShopHint => '빛방울로 장식과 액세서리 사기';

  @override
  String get grovePlaysTitle => '오늘의 보상 플레이';

  @override
  String grovePlaysCount(int left, int max) {
    return '$left / $max';
  }

  @override
  String grovePlaysSemantics(int left, int max, int used) {
    return '오늘 남은 보상 플레이: $max회 중 $left회. 오늘 사용: $used회.';
  }

  @override
  String get grovePlaysBody =>
      '일일 퀘스트를 하나 마칠 때마다 플레이가 한 번 생겨요. 게임은 Pip의 숲에 빛방울을 주고, XP는 주지 않아요.';

  @override
  String groveMotesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '빛방울 $count개',
    );
    return '$_temp0';
  }

  @override
  String groveMotesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '빛방울',
    );
    return '$_temp0';
  }

  @override
  String get groveRewardSaving => '플레이를 저장하는 중…';

  @override
  String groveRewardEarned(int motes) {
    return 'Pip의 숲에 빛방울 +$motes';
  }

  @override
  String get groveRewardPractice => '연습 플레이예요. 일일 퀘스트를 마치면 보상 플레이를 얻어요.';

  @override
  String groveRewardAllUsed(int max) {
    return '연습 플레이예요. 오늘의 보상 플레이 $max회를 모두 사용했어요.';
  }

  @override
  String get groveBackToGrove => '숲으로 돌아가기';

  @override
  String get grovePause => '일시정지';

  @override
  String get grovePaused => '일시정지됨';

  @override
  String get groveResume => '계속하기';

  @override
  String get groveStartOver => '처음부터';

  @override
  String get hopHint => '탭하면 폴짝 · 길게 누르면 더 높이';

  @override
  String get hopGameLabel => 'Pip 폴짝. 탭하면 뛰고, 길게 누르면 더 높이 뛰어요.';

  @override
  String hopTimeLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds초 남음',
    );
    return '$_temp0';
  }

  @override
  String hopHearts(int left, int total) {
    return '하트 $total개 중 $left개 남음';
  }

  @override
  String get hopTimeUp => '시간 종료!';

  @override
  String get hopOutOfHearts => '하트를 다 썼어요';

  @override
  String get hopScore => '점수';

  @override
  String get hopMotes => '빛방울';

  @override
  String get hopPads => '연잎';

  @override
  String get hopBest => '최고 기록';

  @override
  String get hopNewBest => '최고 기록 경신!';

  @override
  String get hopPlayAgain => '다시 하기';

  @override
  String get breatheHud => 'Pip과 함께 호흡';

  @override
  String get breathePattern => '박스 · 4-4-4-4';

  @override
  String get breathePatternLabel => '박스 호흡: 들이마시기, 멈추기, 내쉬기, 멈추기를 각각 4초씩';

  @override
  String get breatheGetReady => '준비해요';

  @override
  String get breatheIn => '들이마셔요';

  @override
  String get breatheHold => '멈춰요';

  @override
  String get breatheOut => '내쉬어요';

  @override
  String breatheCycle(int current, int total) {
    return '호흡 $current / $total';
  }

  @override
  String get breatheHint => '숨을 들이마시는 동안 아무 곳이나 누르고 있으세요.\n손을 떼며 내쉬세요.';

  @override
  String breatheCountsToward(String habit) {
    return '마치면 $habit에 반영돼요';
  }

  @override
  String get breatheFinishedTitle => '잘했어요';

  @override
  String breatheFinishedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pip과 함께 천천히 $count번 호흡했어요.',
      one: 'Pip과 함께 천천히 한 번 호흡했어요.',
    );
    return '$_temp0';
  }

  @override
  String breatheMarkDone(String habit) {
    return '$habit 완료하기';
  }

  @override
  String breatheMarkedDone(String habit) {
    return '오늘의 $habit 완료';
  }

  @override
  String get breatheAgain => '한 번 더 호흡하기';

  @override
  String get celebrateLevelUp => '레벨 업';

  @override
  String get celebrateLevel => '레벨';

  @override
  String celebrateLevelShort(int level) {
    return 'Lv.$level';
  }

  @override
  String celebratePipGrewLabel(String name, int from, int to) {
    return '$name의 레벨이 $from에서 $to까지 올랐어요';
  }

  @override
  String get celebrateMarkSpot => '점';

  @override
  String get celebrateMarkSash => '어깨띠';

  @override
  String get celebrateMarkSpark => '반짝임';

  @override
  String get celebrateMarkArms => '팔';

  @override
  String get celebrateMarkTassel => '술 장식';

  @override
  String get celebrateMarkEyeGlint => '초롱 눈빛';

  @override
  String get celebrateMarkBlush => '발그레한 볼';

  @override
  String get celebrateMarkRankPin => '랭크 핀';

  @override
  String get celebrateMarkAura => '오라';

  @override
  String get celebrateMarkGoldRim => '금빛 테두리';

  @override
  String celebrateMarkGained(String mark) {
    return '$mark 획득';
  }

  @override
  String celebrateFoundSpot(String name) {
    return '$name에게 새 점이 생겼어요';
  }

  @override
  String celebrateFoundSash(String name) {
    return '$name에게 어깨띠가 생겼어요';
  }

  @override
  String celebrateFoundSpark(String name) {
    return '$name 곁에 반짝임이 피어났어요';
  }

  @override
  String celebrateFoundArms(String name) {
    return '$name에게 작은 팔이 자랐어요';
  }

  @override
  String celebrateFoundTassel(String name) {
    return '$name에게 술 장식이 달렸어요';
  }

  @override
  String celebrateFoundEyeGlint(String name) {
    return '$name의 눈이 초롱초롱해졌어요';
  }

  @override
  String celebrateFoundBlush(String name) {
    return '$name의 볼이 발그레해졌어요';
  }

  @override
  String celebrateFoundRankPin(String name) {
    return '$name에게 랭크 핀이 달렸어요';
  }

  @override
  String celebrateFoundAura(String name) {
    return '$name 주위에 은은한 오라가 감돌아요';
  }

  @override
  String celebrateFoundGoldRim(String name) {
    return '$name에게 금빛 테두리가 생겼어요';
  }

  @override
  String celebrateFoundMarks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name에게 새 성장 표식 $count개가 생겼어요',
      one: '$name에게 새 성장 표식이 생겼어요',
    );
    return '$_temp0';
  }

  @override
  String celebrateFullyGrown(String name) {
    return '다 자란 $name, 당신이 자랑스럽대요';
  }

  @override
  String get celebrateMarkPerLevel => '레벨마다 성장 표식이 하나씩 생겨요.';

  @override
  String celebrateUntilTwoLeaves(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count레벨 더 오르면 $letter랭크에서 $name에게 잎이 두 장 돋아나요.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBud(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count레벨 더 오르면 $letter랭크에서 $name에게 꽃봉오리가 맺혀요.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilBloom(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count레벨 더 오르면 $letter랭크에서 $name의 꽃이 활짝 피어나요.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilLeafCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count레벨 더 오르면 $letter랭크에서 $name에게 잎사귀 왕관이 생겨요.',
    );
    return '$_temp0';
  }

  @override
  String celebrateUntilCrown(String name, int count, String letter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count레벨 더 오르면 $letter랭크에서 $name에게 드디어 왕관이 생겨요.',
    );
    return '$_temp0';
  }

  @override
  String celebrateFinalForm(String name) {
    return '$name의 최종 모습이에요. 그래도 레벨마다 성장 표식이 하나씩 늘어요.';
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
    return '레벨 $level까지';
  }

  @override
  String get celebrateNice => '좋아요';

  @override
  String get celebrateSystemNotice => '시스템 알림';

  @override
  String get celebrateRankUp => '랭크 업';

  @override
  String celebrateRankReached(int level) {
    return '레벨 $level 달성! 기록해 온 습관, 식사, 지출, 마일스톤 하나하나가 여기까지 이끌어 줬어요.';
  }

  @override
  String celebrateGrewTwoLeaves(String name) {
    return '$name에게 잎이 두 장 돋았어요';
  }

  @override
  String celebrateGrewBud(String name) {
    return '$name에게 꽃봉오리가 맺혔어요';
  }

  @override
  String celebrateGrewBloom(String name) {
    return '$name의 꽃이 활짝 피었어요';
  }

  @override
  String celebrateGrewLeafCrown(String name) {
    return '$name에게 잎사귀 왕관이 생겼어요';
  }

  @override
  String celebrateGrewCrown(String name) {
    return '$name에게 왕관이 생겼어요';
  }

  @override
  String get celebrateGrowthRule => '랭크마다 새 모습, 레벨마다 새 표식.';

  @override
  String get celebrateTotalXp => '총 XP';

  @override
  String get celebrateNextRank => '다음 랭크';

  @override
  String get celebrateTopRank => '최고 랭크 달성';

  @override
  String get celebrateContinue => '계속';

  @override
  String get celebrateSkip => '건너뛰기';

  @override
  String celebrateLevelUpAnnouncement(int level) {
    return '레벨 업! 레벨 $level에 도달했어요.';
  }

  @override
  String celebrateRankUpAnnouncement(String rank) {
    return '랭크 업! 현재 랭크: $rank';
  }

  @override
  String get todayQuestMealHint => '식사나 간식 무엇이든';

  @override
  String get todayQuestMoveHint => '산책도 포함돼요';

  @override
  String get todayQuestSpendHint => '쓴 돈이나 번 돈 모두';

  @override
  String get todayAttrSetUp => '설정하기';

  @override
  String get todayAttrStartOne => '시작하기';

  @override
  String get fireflyTitle => '반딧불 잡기';

  @override
  String get fireflyHotspotHint => '풀밭에서 반딧불을 유리병에 담아요';

  @override
  String get fireflyGameLabel => '반딧불 잡기. 드래그해서 Pip을 움직이고 반딧불을 유리병에 담아요.';

  @override
  String get fireflyHint => '드래그해서 Pip 움직이기 · 반딧불을 잡아요';

  @override
  String fireflyJarLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '유리병 속 반딧불 $count마리',
    );
    return '$_temp0';
  }

  @override
  String get fireflyGlow => '반짝임';

  @override
  String fireflyGlowAt(int count) {
    return '$count번이면 ×2';
  }

  @override
  String get fireflyDouble => '×2';

  @override
  String fireflyGlowStreak(int count, int total) {
    return '반짝임 연속: $total번 중 $count번';
  }

  @override
  String fireflyGlowActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '빛나는 유리병: 다음 $count번은 두 배',
    );
    return '$_temp0';
  }

  @override
  String fireflyPoints(int points) {
    return '+$points';
  }

  @override
  String get fireflyFireflies => '반딧불';

  @override
  String get fireflyGolden => '황금';

  @override
  String fireflyResultAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '시간 종료! $score점을 얻었어요.',
    );
    return '$_temp0';
  }

  @override
  String get glideTitle => '나뭇잎 활공';

  @override
  String get glideHotspotHint => '떨어지는 나뭇잎을 타고 나뭇가지 사이를 지나가요';

  @override
  String get glideGameLabel => '나뭇잎 활공. 탭해서 떠오르고 나뭇가지 사이 틈으로 지나가요.';

  @override
  String get glideHint => '탭해서 떠오르기 · 틈 사이로 지나가요';

  @override
  String glideScoreLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '점수: $count점',
    );
    return '$_temp0';
  }

  @override
  String get glideGaps => '통과';

  @override
  String get glideDew => '이슬';

  @override
  String glideOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '하트를 다 썼어요. $score점을 얻었어요.',
    );
    return '$_temp0';
  }

  @override
  String get lanternTitle => '등불 메아리';

  @override
  String get lanternHotspotHint => '등불이 켜지는 순서를 보고, 같은 순서로 따라 해요';

  @override
  String get lanternGameLabel => '등불 메아리. 등불이 켜지는 순서를 보고 같은 순서로 탭해요.';

  @override
  String get lanternHint => '등불을 보고 · 같은 순서로 탭해요';

  @override
  String get lanternRound => '라운드';

  @override
  String lanternRoundLabel(int round) {
    return '라운드 $round';
  }

  @override
  String get lanternWatch => '보기';

  @override
  String get lanternYourTurn => '내 차례';

  @override
  String lanternProgress(int step, int total) {
    return '$step/$total';
  }

  @override
  String lanternWatchStatus(int step, int total) {
    return '보기: $total단계 중 $step단계';
  }

  @override
  String lanternTurnStatus(int step, int total) {
    return '내 차례: $total단계 중 $step단계';
  }

  @override
  String get lanternLeaf => '잎';

  @override
  String get lanternMoon => '달';

  @override
  String get lanternStar => '별';

  @override
  String get lanternDrop => '물방울';

  @override
  String lanternButton(String name) {
    return '$name 등불';
  }

  @override
  String lanternButtonLit(String name) {
    return '$name 등불, 켜짐';
  }

  @override
  String get lanternMistakeAnnounce => '그게 아니에요. 다시 봐요.';

  @override
  String get lanternLanterns => '등불';

  @override
  String get lanternPerfect => '완벽한 메아리!';

  @override
  String lanternOutOfHeartsAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '하트를 다 썼어요. $score라운드를 따라 했어요.',
    );
    return '$_temp0';
  }

  @override
  String lanternPerfectAnnounce(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '완벽한 메아리! $score라운드를 모두 따라 했어요.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipGreetMorning => '좋은 아침! 연못이 이제 막 깨어나고 있어요.';

  @override
  String get grovePipGreetAfternoon => '좋은 오후예요. 오늘은 풀이 따뜻해요.';

  @override
  String get grovePipGreetEvening => '좋은 저녁이에요. 숲이 참 조용하네요.';

  @override
  String grovePipGreetName(String name) {
    return '안녕, $name. 와 줘서 기뻐요.';
  }

  @override
  String grovePipNudge(int count, String game) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '보상 플레이가 $count번 남았어요. $game 어때요?',
    );
    return '$_temp0';
  }

  @override
  String grovePipMotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '빛방울을 $count개 모았어요. 조금씩 쌓여요.',
    );
    return '$_temp0';
  }

  @override
  String get grovePipMotesNone => '아직 빛방울이 없어요. 보상 플레이를 하면 조금 생겨요.';

  @override
  String get grovePipIdleFireflies => '오늘 밤엔 반딧불이 나왔어요.';

  @override
  String get grovePipIdlePollen => '봐요, 꽃가루가 춤을 춰요.';

  @override
  String get grovePipIdleHere => '여기가 좋아요.';

  @override
  String get grovePipIdlePond => '연못이 참 고요해요. 좋죠?';

  @override
  String get grovePipIdleTree => '바람이 불면 오래된 나무가 흥얼거려요.';

  @override
  String get grovePipTickles => '간지러워요!';

  @override
  String get grovePipWake => '앗! 잠깐 눈만 쉬고 있었어요.';

  @override
  String grovePipLabel(String name) {
    return '$name. 탭하면 대화, 길게 누르면 $name 카드';
  }

  @override
  String grovePipPetAction(String name) {
    return '$name 쓰다듬기';
  }

  @override
  String grovePipCardForm(String form) {
    return '모습: $form';
  }

  @override
  String grovePipCardMarks(int count, int total) {
    return '성장 표식 $total개 중 $count개';
  }

  @override
  String get grovePipCardWearingNone => '아직 없어요. 상점에 몇 가지가 있어요.';

  @override
  String grovePipRenameTitle(String name) {
    return '$name 이름 바꾸기';
  }

  @override
  String get foodCategoryBreakfast => '아침 메뉴';

  @override
  String get foodCategoryBreadsRice => '밥·빵';

  @override
  String get foodCategoryDals => '달·콩 요리';

  @override
  String get foodCategoryCurries => '커리';

  @override
  String get foodCategorySouthIndian => '남인도 요리';

  @override
  String get foodCategorySnacks => '간식';

  @override
  String get foodCategorySweets => '디저트';

  @override
  String get foodCategoryDrinks => '음료';

  @override
  String get foodCategoryFruitsVeg => '과일·채소';

  @override
  String get foodCategoryProtein => '유제품·달걀·견과';

  @override
  String get foodCategoryGlobal => '일상·세계 음식';

  @override
  String get foodCategoryMine => '내 음식';

  @override
  String get foodFilterAll => '전체';

  @override
  String get foodFilterMine => '내 음식';

  @override
  String get foodUnitGram => 'g';

  @override
  String get foodUnitMl => 'ml';

  @override
  String foodUnitSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '개(소)',
    );
    return '$_temp0';
  }

  @override
  String foodUnitMedium(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '개(중)',
    );
    return '$_temp0';
  }

  @override
  String foodUnitLarge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '개(대)',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPiece(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '개',
    );
    return '$_temp0';
  }

  @override
  String foodUnitKatori(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '카토리',
    );
    return '$_temp0';
  }

  @override
  String foodUnitBowl(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그릇',
    );
    return '$_temp0';
  }

  @override
  String foodUnitPlate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '접시',
    );
    return '$_temp0';
  }

  @override
  String foodUnitCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '컵',
    );
    return '$_temp0';
  }

  @override
  String foodUnitGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '잔',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '큰술',
    );
    return '$_temp0';
  }

  @override
  String foodUnitTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '작은술',
    );
    return '$_temp0';
  }

  @override
  String foodUnitSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '조각',
    );
    return '$_temp0';
  }

  @override
  String foodUnitScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '스쿱',
    );
    return '$_temp0';
  }

  @override
  String foodAmount(String qty, String unit) {
    return '$qty$unit';
  }

  @override
  String foodAmountWithWeight(String amount, String weight) {
    return '$amount / $weight';
  }

  @override
  String foodProteinAmount(String value) {
    return '단백질 ${value}g';
  }

  @override
  String foodFibreAmount(String value) {
    return '식이섬유 ${value}g';
  }

  @override
  String foodTotalsSummary(String kcal, String protein, String fibre) {
    return '${kcal}kcal · 단백질 ${protein}g · 식이섬유 ${fibre}g';
  }

  @override
  String foodPer100g(String values) {
    return '100g당: $values';
  }

  @override
  String foodPer100ml(String values) {
    return '100ml당: $values';
  }

  @override
  String get foodFibre => '식이섬유';

  @override
  String get foodKcalUnit => 'kcal';

  @override
  String foodMealToday(String meal) {
    return '$meal · 오늘';
  }

  @override
  String get foodChangeMeal => '식사 변경';

  @override
  String get foodQuickAdd => '빠른 추가';

  @override
  String get foodSearchHint => '음식 검색: poha, dal, chawal…';

  @override
  String get foodSearchClear => '검색어 지우기';

  @override
  String get foodMyMeals => '내 식사';

  @override
  String foodSavedMealSummary(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '음식 $count개 · ${kcal}kcal',
    );
    return '$_temp0';
  }

  @override
  String get foodAddAll => '모두 추가';

  @override
  String foodAddAllOf(String name) {
    return '$name 전부 접시에 담기';
  }

  @override
  String foodOptionsFor(String name) {
    return '$name 옵션';
  }

  @override
  String get foodDeleteSavedMeal => '저장한 식사 삭제';

  @override
  String foodDeleted(String name) {
    return '$name 삭제됨';
  }

  @override
  String get foodSavePlateTitle => '접시 저장하기';

  @override
  String get foodSavePlateBody => '탭 한 번으로 다시 기록해요';

  @override
  String foodLibraryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '라이브러리 · 음식 $countString개',
    );
    return '$_temp0';
  }

  @override
  String foodMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '검색 결과 $count개',
    );
    return '$_temp0';
  }

  @override
  String foodAddTooltip(String name) {
    return '$name 추가';
  }

  @override
  String foodAdded(String name) {
    return '$name 추가됨';
  }

  @override
  String get foodYours => '내 음식';

  @override
  String get foodCantFind => '찾는 음식이 없나요?';

  @override
  String get foodCreateFood => '새 음식 등록';

  @override
  String foodNoMatches(String query) {
    return '“$query” 검색 결과가 없어요';
  }

  @override
  String get foodNoMatchesBody => '한 번 등록해 두면 다음부터 바로 나와요. 수치만 빠르게 추가해도 돼요.';

  @override
  String foodPlateItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '접시 · 음식 $count개',
    );
    return '$_temp0';
  }

  @override
  String get foodReview => '확인하기';

  @override
  String get foodDiscardTitle => '이 접시를 비울까요?';

  @override
  String get foodDiscardBody => '담은 음식은 기록되지 않아요.';

  @override
  String get foodDiscard => '비우기';

  @override
  String get foodLoading => '음식을 불러오는 중';

  @override
  String get foodSize => '크기';

  @override
  String get foodMeasure => '단위';

  @override
  String get foodGramsChip => '그램';

  @override
  String get foodMlChip => 'ml';

  @override
  String get foodTotalWeight => '총 중량';

  @override
  String get foodAddToPlate => '접시에 담기';

  @override
  String get foodLogJustThis => '이것만 기록';

  @override
  String get foodUpdate => '변경';

  @override
  String get foodRemove => '빼기';

  @override
  String get foodEditFood => '음식 수정';

  @override
  String get foodYourPlate => '내 접시';

  @override
  String get foodBackToSearch => '검색으로 돌아가기';

  @override
  String foodChangeAmountOf(String name) {
    return '$name 양 변경';
  }

  @override
  String foodRemoveItem(String name) {
    return '$name 빼기';
  }

  @override
  String get foodAddMore => '음식 더 추가';

  @override
  String get foodPlateEmpty => '접시가 비어 있어요.';

  @override
  String get foodOnThisPlate => 'kcal · 이 접시';

  @override
  String get foodAfterThisMeal => '이 식사 후';

  @override
  String get foodEstimates => '수치는 추정치예요';

  @override
  String get foodSaveAsMeal => '내 식사로 저장';

  @override
  String get foodSaveAsMealBody => '탭 한 번으로 이 접시를 다시 기록해요';

  @override
  String get foodMealName => '식사 이름';

  @override
  String foodDefaultMealName(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '내 아침',
      'lunch': '내 점심',
      'dinner': '내 저녁',
      'other': '내 간식',
    });
    return '$_temp0';
  }

  @override
  String foodLogMeal(String kcal) {
    return '식사 기록 · ${kcal}kcal';
  }

  @override
  String foodMealLogged(String meal, String kcal) {
    return '$meal 기록됨 · ${kcal}kcal';
  }

  @override
  String foodMealSaved(String name) {
    return '‘$name’ 이름으로 저장했어요';
  }

  @override
  String get foodQuickAddBody => '라벨이나 메뉴에 있는 수치를 입력하세요.';

  @override
  String get foodKcalLabel => '칼로리 (kcal)';

  @override
  String get foodKcalRequired => '칼로리를 입력하세요';

  @override
  String get foodFibreGrams => '식이섬유 (g)';

  @override
  String foodValueTooHigh(String max) {
    return '최대 $max';
  }

  @override
  String get foodEditorPer100 => '100g당 영양 성분';

  @override
  String get foodEditorPer100Hint => '포장지나 레시피에서 옮겨 적으세요. 나중에 바꿀 수 있어요.';

  @override
  String get foodPieceWeight => '1개 무게 (선택)';

  @override
  String get foodPieceWeightHelp => '개수로 기록할 수 있어요.';

  @override
  String get foodSaveFood => '음식 저장';

  @override
  String get foodNotFound => '더 이상 없는 음식이에요.';

  @override
  String foodEditItem(String name) {
    return '$name 수정';
  }

  @override
  String foodMoveTo(String meal) {
    return '$meal으로 옮기기';
  }

  @override
  String get foodDeleteMeal => '식사 삭제';

  @override
  String get healthDailyFibre => '일일 식이섬유';

  @override
  String get foodEnterNumber => '숫자를 입력하세요';

  @override
  String get notifyChannelMealsName => '식사 알림';

  @override
  String get notifyChannelMealsDescription =>
      '계획한 식사를 아직 기록하지 않았을 때 식사 시간에 보내는 가벼운 알림';

  @override
  String get mealReminderTitleBreakfast => '아침 먹을 시간이에요';

  @override
  String get mealReminderTitleLunch => '점심 먹을 시간이에요';

  @override
  String get mealReminderTitleDinner => '저녁 먹을 시간이에요';

  @override
  String get mealReminderTitleSnack => '간식 먹을 시간이에요';

  @override
  String mealReminderBody(String foods) {
    return '계획한 메뉴: $foods';
  }

  @override
  String planQuestMealLogged(String meal, int kcal) {
    return '$meal 기록됨 · ${kcal}kcal';
  }

  @override
  String get dietVeg => '채식';

  @override
  String get dietEgg => '달걀 포함';

  @override
  String get dietNonVeg => '비채식';

  @override
  String dietHidden(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '식단 설정으로 $countString개 숨김',
    );
    return '$_temp0';
  }

  @override
  String get dietShowAll => '모두 보기';

  @override
  String get dietShowingAll => '모든 음식 표시 중';

  @override
  String get dietHideAgain => '다시 숨기기';

  @override
  String get dietNoMatchesTitle => '식단에 맞는 음식이 없어요';

  @override
  String dietNoMatchesBody(int count, String query) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“$query” 검색 결과 $countString개는 식단에 맞지 않아요.',
    );
    return '$_temp0';
  }

  @override
  String foodPlanTitle(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '아침 계획하기',
      'lunch': '점심 계획하기',
      'dinner': '저녁 계획하기',
      'other': '간식 계획하기',
    });
    return '$_temp0';
  }

  @override
  String foodPlanHud(String meal, String date) {
    return '$meal · $date';
  }

  @override
  String get foodPlanForDay => '이날 계획 합계';

  @override
  String get foodPlanRepeat => '적용할 날';

  @override
  String foodPlanEveryWeekday(String weekday) {
    return '매주 $weekday';
  }

  @override
  String foodPlanOnlyDate(String date) {
    return '$date만';
  }

  @override
  String foodPlanSave(String kcal) {
    return '계획에 저장 · ${kcal}kcal';
  }

  @override
  String get foodPlanTooBig => '이 접시는 계획하기엔 너무 많아요. 음식을 몇 가지 빼 주세요.';

  @override
  String get foodPlanPastDay => '지난 날은 바꿀 수 없어요.';

  @override
  String get foodPlanDiscardTitle => '접시를 비우고 나갈까요?';

  @override
  String get foodPlanDiscardBody => '계획은 그대로 남아요.';

  @override
  String get planTitle => '식사 계획';

  @override
  String planWeekLabel(int week, String range) {
    return '$week주차 · $range';
  }

  @override
  String planDateRange(String from, String to) {
    return '$from ~ $to';
  }

  @override
  String get planPreviousWeek => '이전 주';

  @override
  String get planNextWeek => '다음 주';

  @override
  String get planMoreOptions => '옵션 더보기';

  @override
  String get planCopyDay => '이날 복사';

  @override
  String get planTemplates => '템플릿';

  @override
  String get planClearDay => '이날 비우기';

  @override
  String get planUseWeekly => '주간 계획으로 되돌리기';

  @override
  String planDayTotals(
    String kcal,
    String kcalTarget,
    String fibre,
    String fibreTarget,
  ) {
    return '$kcal / ${kcalTarget}kcal · 식이섬유 $fibre / ${fibreTarget}g';
  }

  @override
  String get planChangedToday => '오늘만 변경';

  @override
  String get planChangedThisDay => '이날만 변경';

  @override
  String planAddMeal(String meal) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '아침 계획하기',
      'lunch': '점심 계획하기',
      'dinner': '저녁 계획하기',
      'other': '간식 계획하기',
    });
    return '$_temp0';
  }

  @override
  String get planNothingPlanned => '계획 없음';

  @override
  String get planCopyToDays => '다른 날에 복사';

  @override
  String get planClearThisDay => '이날만 비우기';

  @override
  String planClearEveryWeek(String weekday) {
    return '매주 $weekday 비우기';
  }

  @override
  String planMealCleared(String meal) {
    return '$meal 계획을 비웠어요';
  }

  @override
  String planDayCleared(String day) {
    return '$day 계획을 비웠어요';
  }

  @override
  String planBackToWeekly(String day) {
    return '$day 계획을 주간 계획으로 되돌렸어요';
  }

  @override
  String get planRepeatsNote => '계획은 매주 반복돼요. 식사를 탭하면 바꿀 수 있어요.';

  @override
  String planItemCounted(String qty, String food) {
    return '$food $qty개';
  }

  @override
  String get planEmptyTitle => '식사 계획, 한 번이면 충분해요';

  @override
  String get planEmptyBody => '계획은 매주 반복되고, 원하는 날만 따로 바꿀 수도 있어요.';

  @override
  String get planEmptyStart => '오늘 식사 계획하기';

  @override
  String get planEmptyTemplate => '템플릿으로 시작하기';

  @override
  String get planEmptyMyMeals => '저장해 둔 ‘내 식사’에서 골라도 돼요.';

  @override
  String planClearDayTitle(String day) {
    return '$day 계획을 비울까요?';
  }

  @override
  String planClearDayBody(String weekday) {
    return '이 날짜만 비울까요, 아니면 주간 계획에서 매주 $weekday 계획을 비울까요?';
  }

  @override
  String get planClearOnlyThisDate => '이 날짜만';

  @override
  String planCopyDayTitle(String day) {
    return '$day 계획 복사';
  }

  @override
  String planCopyMealTitle(String meal, String day) {
    String _temp0 = intl.Intl.selectLogic(meal, {
      'breakfast': '$day 아침 복사',
      'lunch': '$day 점심 복사',
      'dinner': '$day 저녁 복사',
      'other': '$day 간식 복사',
    });
    return '$_temp0';
  }

  @override
  String get planCopyTo => '복사할 날';

  @override
  String get planCopyRepeat => '반복';

  @override
  String get planCopyEveryWeek => '매주';

  @override
  String get planCopyOnlyDates => '선택한 날짜만';

  @override
  String get planCopyReplaces => '선택한 날의 기존 계획을 덮어써요.';

  @override
  String planCopyConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '선택한 $count일에 복사',
      zero: '복사',
    );
    return '$_temp0';
  }

  @override
  String planCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '선택한 $count일에 복사했어요',
    );
    return '$_temp0';
  }

  @override
  String get planCopyNothing => '이날은 아직 계획한 식사가 없어요.';

  @override
  String planDayPast(String day) {
    return '$day, 지난 날';
  }

  @override
  String get planTemplatesEmpty => '마음에 드는 한 주를 저장해 두면 언제든 다시 적용할 수 있어요.';

  @override
  String planTemplateMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '식사 $count끼',
    );
    return '$_temp0';
  }

  @override
  String get planTemplateApply => '적용';

  @override
  String get planTemplateRename => '이름 변경';

  @override
  String get planTemplateSaveWeek => '이 주를 템플릿으로 저장';

  @override
  String planTemplateDefaultName(String date) {
    return '$date 주간';
  }

  @override
  String get planTemplateName => '템플릿 이름';

  @override
  String get planTemplateNameRequired => '이름을 입력하세요';

  @override
  String planTemplateLimit(int count) {
    return '템플릿은 최대 $count개까지 저장할 수 있어요. 하나를 삭제하면 새로 저장할 수 있어요.';
  }

  @override
  String get planTemplateEmptyWeek => '이 주에 식사를 몇 끼 계획하면 저장할 수 있어요.';

  @override
  String planTemplateApplyTitle(String name) {
    return '‘$name’ 템플릿을 적용할까요?';
  }

  @override
  String get planTemplateApplyBody => '주간 계획이 이 템플릿으로 바뀌어요. 지난 날은 그대로예요.';

  @override
  String get planTemplateResetChanged => '따로 바꾼 날도 되돌리기';

  @override
  String planTemplateApplied(String name) {
    return '‘$name’ 적용됨';
  }

  @override
  String planTemplateDeleted(String name) {
    return '‘$name’ 삭제됨';
  }

  @override
  String get planPlannedTag => '계획됨';

  @override
  String get planAteThis => '먹었어요';

  @override
  String get planChange => '변경';

  @override
  String planLogMeal(String meal) {
    return '계획대로 $meal 기록';
  }

  @override
  String get planInvite => '식사를 한 번 계획하면 매주 반복돼요';

  @override
  String get planInviteAction => '식사 계획 열기';

  @override
  String todayQuestPlanTitle(int done, int total) {
    return '계획대로 식사하기 · $done/$total';
  }

  @override
  String todayQuestPlanNext(String meal, String foods) {
    return '다음은 $meal: $foods';
  }

  @override
  String get todayQuestPlanDone => '계획한 식사를 모두 기록했어요';

  @override
  String todayQuestPlanLog(String meal) {
    return '계획대로 $meal 기록';
  }

  @override
  String get groceryTitle => '장보기 목록';

  @override
  String get groceryThisWeek => '이번 주';

  @override
  String get groceryNextWeek => '다음 주';

  @override
  String get groceryToBuy => '살 것';

  @override
  String get groceryToCook => '요리할 것';

  @override
  String get groceryMine => '내 항목';

  @override
  String groceryTicked(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String groceryMeals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count끼',
    );
    return '$_temp0';
  }

  @override
  String groceryTimes(String count) {
    return '$count개';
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
  String get groceryAddHint => '항목 추가';

  @override
  String get groceryAmountHint => '수량';

  @override
  String get groceryAdd => '목록에 추가';

  @override
  String groceryRemove(String name) {
    return '$name 삭제';
  }

  @override
  String get groceryEmpty => '이 주에는 아직 계획한 식사가 없어요.';

  @override
  String groceryNoteToday(String sunday) {
    return '오늘부터 $sunday까지의 식사 계획에서 가져왔어요. 양은 올림한 값이에요.';
  }

  @override
  String groceryNoteWeek(String monday, String sunday) {
    return '$monday부터 $sunday까지의 식사 계획에서 가져왔어요. 양은 올림한 값이에요.';
  }

  @override
  String get groceryCopy => '복사';

  @override
  String get groceryCopied => '장보기 목록을 복사했어요';

  @override
  String get groceryLoading => '목록을 준비하는 중';

  @override
  String get healthDietTitle => '식단';

  @override
  String get healthDietEverything => '모든 음식';

  @override
  String get healthDietEgg => '채식 + 달걀';

  @override
  String get healthDietVeg => '채식';

  @override
  String get healthDietNote => '식단에 맞지 않는 라이브러리 음식은 숨겨요. 검색할 때 모두 볼 수도 있어요.';

  @override
  String get healthDietAppliesNow => '바로 적용돼요';

  @override
  String get healthReminderTitle => '식사 알림';

  @override
  String get healthReminderSwitch => '식사 시간에 알려 주기';

  @override
  String get healthReminderNote => '그 식사를 계획했는데 아직 기록하지 않았을 때만 알려요.';

  @override
  String get healthReminderOff => '끔';

  @override
  String healthReminderTimeFor(String meal) {
    return '$meal 알림 시간';
  }

  @override
  String healthReminderFor(String meal) {
    return '$meal 알림';
  }

  @override
  String get healthSettingsTitle => '건강 설정';
}
