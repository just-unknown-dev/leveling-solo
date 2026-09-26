import 'dart:async';
import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/data/progress/level_event_repository.dart';
import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/services/locale_currency_service.dart';
import '../data/finance_config_service.dart';
import '../data/finance_currency_service.dart';
import '../data/finance_repository.dart';
import '../data/money_transaction.dart';
import '../domain/finance_framework.dart';
import 'finance_month_view.dart';

/// Reactive controller for Finances: logging income, expenses and savings
/// transfers, the month's budget view, and the 5-level finance path.
///
/// Levels are earned from data: [levelUpStatus] evaluates recent complete
/// months against [FinancePolicy] and [claimLevelUp] records the level once
/// they qualify. All rupee targets are purchasing-power (INR-PPP) values,
/// converted with [PppTable] into the user's currency.
class FinancesController {
  FinancesController({
    required FinanceRepository repository,
    required FinanceConfigService config,
    required LevelEventRepository levels,
    required XpEngine xpEngine,
    required KvService kv,
    required SyncService sync,
    required LocaleCurrencyService localeCurrency,
    required FinanceCurrencyService currencyService,
    required Clock clock,
    required UuidV7 uuid,
    required String Function() ownerUid,
    PppTable ppp = PppTable.standard,
  }) : _repo = repository,
       _config = config,
       _levels = levels,
       _xp = xpEngine,
       _kv = kv,
       _sync = sync,
       _localeCurrency = localeCurrency,
       _fx = currencyService,
       _clock = clock,
       _uuid = uuid,
       _ownerUid = ownerUid,
       _ppp = ppp;

  final FinanceRepository _repo;
  final FinanceConfigService _config;
  final LevelEventRepository _levels;
  final XpEngine _xp;
  final KvService _kv;
  final SyncService _sync;
  final LocaleCurrencyService _localeCurrency;
  final FinanceCurrencyService _fx;
  final Clock _clock;
  final UuidV7 _uuid;
  final String Function() _ownerUid;
  final PppTable _ppp;

  static const String _fallbackCurrency = 'INR';

  /// Default targets (INR-PPP), converted into the user's currency.
  static const int _defaultBudgetInr = 20000;
  static const int _defaultSavingsInr = 5000;

  /// Months of history loaded for level evaluation (longest window + 1).
  static const int _historyMonths = 7;

  /// How many days back a transaction can be logged.
  static const int maxBackdateDays = 7;

  final Signal<List<MoneyTransaction>> monthTransactions =
      Signal<List<MoneyTransaction>>([]);
  final Signal<List<MoneyTransaction>> recentTransactions =
      Signal<List<MoneyTransaction>>([]);

  /// The month the Finances screen is showing (current month by default).
  final Signal<YearMonth> viewMonth = Signal<YearMonth>(YearMonth(1970, 1));
  final Signal<List<MoneyTransaction>> viewedTransactions =
      Signal<List<MoneyTransaction>>([]);
  final Signal<double> spendingBudget = Signal<double>(0);
  final Signal<double> savingsGoal = Signal<double>(0);
  final Signal<int> financeLevel = Signal<int>(1);
  final Signal<String> currencyCode = Signal<String>(_fallbackCurrency);
  final Signal<bool> loading = Signal<bool>(false);
  final Signal<bool> onboardingDone = Signal<bool>(false);
  final Signal<bool> onboardingLevelNeedsRecalc = Signal<bool>(false);
  final Signal<FinanceLevelUpStatus?> levelUpStatus =
      Signal<FinanceLevelUpStatus?>(null);
  final Signal<List<FinanceAlert>> alerts = Signal<List<FinanceAlert>>([]);

  List<MoneyTransaction> _history = [];
  LocalDate _levelStartedOn = LocalDate(1970, 1, 1);
  bool _claiming = false;

  /// Whether the user saved their own budget / savings goal. Until then the
  /// defaults follow the display currency.
  bool _targetsCustomized = false;

  LocalDate get _today => _clock.today();

  /// Today, by the controller's clock.
  LocalDate get today => _today;

  /// The earliest date a new transaction can be logged on.
  LocalDate get earliestLogDate => _today.addDays(-maxBackdateDays);

  /// [date] clamped to the days a transaction can be logged on: from
  /// [maxBackdateDays] ago up to today.
  LocalDate clampLogDate(LocalDate date) {
    final today = _today;
    if (date.isAfter(today)) return today;
    final earliest = earliestLogDate;
    return date.isBefore(earliest) ? earliest : date;
  }

  // --- Formatting ---

  String get currencySymbol =>
      NumberFormat.simpleCurrency(name: currencyCode.value).currencySymbol;

  /// Formats a major-unit amount in the display currency.
  String format(double amount, {bool compact = false}) {
    final digits = compact ? 0 : CurrencyUnits.minorDigits(currencyCode.value);
    return NumberFormat.currency(
      locale: Intl.getCurrentLocale(),
      name: currencyCode.value,
      symbol: currencySymbol,
      decimalDigits: digits,
    ).format(amount);
  }

  String formatMoney(Money money) => NumberFormat.currency(
    locale: Intl.getCurrentLocale(),
    name: money.currency,
    symbol: NumberFormat.simpleCurrency(name: money.currency).currencySymbol,
    decimalDigits: CurrencyUnits.minorDigits(money.currency),
  ).format(money.major);

  /// An INR-PPP amount expressed in the display currency.
  double fromInr(num inr) =>
      _ppp.fromInr(inr.toDouble(), currencyCode.value).major;

  /// A display-currency amount expressed in INR-PPP.
  double toInr(double amount) =>
      _ppp.toInr(Money.fromMajor(amount, currencyCode.value));

  double _inDisplay(Money money) =>
      _fx.convert(money.major, from: money.currency, to: currencyCode.value);

  // --- Month view (display currency) ---

  /// This month's transactions and totals (dashboard, caps, alerts).
  late final Computed<FinanceMonthView> currentMonthView = Computed(
    () => FinanceMonthView(
      month: _today.yearMonth,
      transactions: monthTransactions.value,
      toDisplay: _inDisplay,
    ),
  );

  /// The month selected on the Finances screen.
  late final Computed<FinanceMonthView> viewedMonthView = Computed(
    () => FinanceMonthView(
      month: viewMonth.value,
      transactions: viewedTransactions.value,
      toDisplay: _inDisplay,
    ),
  );

  double get monthIncome => currentMonthView.value.income;
  double get monthExpense => currentMonthView.value.expense;
  double get monthTransfers => currentMonthView.value.transfers;

  /// Money not spent this month (transfers count as saved, not spent).
  double get monthNet => currentMonthView.value.net;

  Map<FinanceCategory, double> get expenseBreakdown =>
      currentMonthView.value.expenseBreakdown();

  bool get viewingCurrentMonth => viewMonth.value == _today.yearMonth;

  /// Budget use for [view] (the current month by default).
  double budgetFractionOf(FinanceMonthView view) => spendingBudget.value <= 0
      ? 0
      : (view.expense / spendingBudget.value).clamp(0, 1).toDouble();

  /// Savings-goal progress for [view].
  double savingsFractionOf(FinanceMonthView view) => savingsGoal.value <= 0
      ? 0
      : (view.net.clamp(0, double.infinity) / savingsGoal.value)
            .clamp(0, 1)
            .toDouble();

  double get budgetFraction => budgetFractionOf(currentMonthView.value);

  double get savingsFraction => savingsFractionOf(currentMonthView.value);

  double spentThisMonthFor(FinanceCategory category) =>
      currentMonthView.value.sum(TransactionKind.expense, category);

  /// Spending on [category] in [month] (display currency).
  double spentIn(YearMonth month, FinanceCategory category) {
    if (month == _today.yearMonth) return spentThisMonthFor(category);
    var sum = 0.0;
    for (final t in _history) {
      if (t.category == category &&
          t.kind == TransactionKind.expense &&
          month.contains(t.date)) {
        sum += _inDisplay(t.amount);
      }
    }
    return sum;
  }

  // --- Level & policy ---

  FinanceLevelPolicy get levelPolicy =>
      FinancePolicy.forLevel(financeLevel.value);

  FinanceLevelInfo get financeLevelInfo =>
      _config.config.levelInfo(financeLevel.value);

  List<FinanceLevelInfo> get allFinanceLevels => [
    for (var level = 1; level <= FinancePolicy.maxLevel; level++)
      _config.config.levelInfo(level),
  ];

  String get frameworkName => _config.config.frameworkName;

  /// The monthly cap for [category] in the display currency; `null` if
  /// uncapped at the current level. Every category can be logged at every
  /// level: levels only add caps, targets and insights.
  double? capFor(FinanceCategory category) {
    final capInr = levelPolicy.monthlyCapsInr[category];
    return capInr == null ? null : fromInr(capInr);
  }

  /// Whether logging [amount] on [category] (dated [on], today by default)
  /// takes that month over the category's cap.
  bool wouldExceedCap(FinanceCategory category, Money amount, {LocalDate? on}) {
    final cap = capFor(category);
    if (cap == null) return false;
    final month = clampLogDate(on ?? _today).yearMonth;
    return spentIn(month, category) + _inDisplay(amount) > cap;
  }

  /// Starting level for onboarding answers given in the display currency.
  int recommendedStartLevel({
    required double income,
    required double balance,
  }) => FinancePolicy.startLevel(
    monthlyIncomeInr: toInr(income),
    bankBalanceInr: toInr(balance),
  );

  // --- Config helpers ---

  List<String> subcategoriesFor(FinanceCategory category) {
    for (final item in _config.config.categories) {
      if (item.key == category.name) return item.subcategories;
    }
    return const [];
  }

  List<String> popularTagsFor(FinanceCategory category) => {
    for (final item in _config.config.tags)
      if (item.category == category.name && item.tag.trim().isNotEmpty)
        item.tag.trim(),
  }.toList(growable: false);

  Future<String?> readExpenseTagFilter() async {
    final tag = (await _kv.readString(
      StorageKeys.financeExpenseTagFilter,
    ))?.trim();
    return tag == null || tag.isEmpty ? null : tag;
  }

  Future<void> saveExpenseTagFilter(String? tag) async {
    final cleaned = tag?.trim();
    if (cleaned == null || cleaned.isEmpty) {
      await _kv.delete(StorageKeys.financeExpenseTagFilter);
    } else {
      await _kv.writeString(StorageKeys.financeExpenseTagFilter, cleaned);
    }
  }

  // --- Loading ---

  Future<void> load() async {
    loading.value = true;
    try {
      var code = (await _kv.readString(StorageKeys.currencyCode))?.trim();
      if (code == null || code.isEmpty) {
        code = _localeCurrencyCode() ?? _fallbackCurrency;
        await _kv.writeString(StorageKeys.currencyCode, code);
      }
      currencyCode.value = code;

      final budget = await _kv.readDouble(StorageKeys.monthlySpendingBudget);
      final savings = await _kv.readDouble(StorageKeys.monthlySavingsGoal);
      _targetsCustomized = budget != null || savings != null;
      _applyDefaultTargets();
      if (budget != null) spendingBudget.value = budget;
      if (savings != null) savingsGoal.value = savings;

      onboardingDone.value =
          (await _kv.readInt(StorageKeys.financeOnboardingDone) ?? 0) == 1;
      onboardingLevelNeedsRecalc.value = false;
      await _loadLevel();
      await _refresh();
    } finally {
      loading.value = false;
    }
  }

  /// Level = the higher of the onboarding start level and the latest earned
  /// level-up. Progress toward the next level counts from when it started.
  Future<void> _loadLevel() async {
    final startLevel = await _kv.readInt(StorageKeys.financeStartLevel) ?? 1;
    final startedOn =
        LocalDate.tryParse(
          await _kv.readString(StorageKeys.financeStartedOn),
        ) ??
        LocalDate(1970, 1, 1);
    final events = await _levels.forSubject(LevelDomain.finance);
    final latest = events.isEmpty ? null : events.last;
    if (latest != null && latest.level > startLevel) {
      financeLevel.value = latest.level;
      _levelStartedOn = latest.date;
    } else {
      financeLevel.value = startLevel;
      _levelStartedOn = startedOn;
    }
  }

  Future<void> _refresh() async {
    final today = _today;
    final month = today.yearMonth;
    var first = month;
    for (var i = 0; i < _historyMonths - 1; i++) {
      first = first.previous;
    }
    _history = await _repo.inRange(first.firstDay, month.lastDay);
    monthTransactions.value = _history
        .where((t) => month.contains(t.date))
        .toList();
    recentTransactions.value = await _repo.recent();
    await _loadViewedMonth();
    _evaluate();
  }

  // --- Month navigation ---

  static int _monthIndex(YearMonth m) => m.year * 12 + m.month;

  bool get canShowNextMonth =>
      _monthIndex(viewMonth.value) < _monthIndex(_today.yearMonth);

  /// Whether the view follows the current month (also across midnight at
  /// the end of a month), rather than a month the user picked.
  bool _followCurrentMonth = true;

  Future<void> showMonth(YearMonth month) async {
    _followCurrentMonth = _monthIndex(month) >= _monthIndex(_today.yearMonth);
    viewMonth.value = month;
    await _loadViewedMonth();
  }

  Future<void> showPreviousMonth() => showMonth(viewMonth.value.previous);

  Future<void> showCurrentMonth() => showMonth(_today.yearMonth);

  Future<void> showNextMonth() async {
    if (canShowNextMonth) await showMonth(viewMonth.value.next);
  }

  /// Loads [viewMonth], clamped to the current month.
  Future<void> _loadViewedMonth() async {
    final current = _today.yearMonth;
    if (_followCurrentMonth ||
        _monthIndex(viewMonth.value) > _monthIndex(current)) {
      _followCurrentMonth = true;
      viewMonth.value = current;
    }
    final month = viewMonth.value;
    viewedTransactions.value = month == current
        ? monthTransactions.value
        : _history.any((t) => month.contains(t.date))
        ? _history.where((t) => month.contains(t.date)).toList()
        : await _repo.inRange(month.firstDay, month.lastDay);
  }

  void _evaluate() {
    final facts = [
      for (final t in _history)
        FinanceFact(
          date: t.date,
          category: t.category,
          amountInr: _ppp.toInr(t.amount),
        ),
    ];
    levelUpStatus.value = evaluateFinanceLevelUp(
      level: financeLevel.value,
      facts: facts,
      today: _today,
      levelStartedOn: _levelStartedOn,
    );
    alerts.value = financeAlerts(
      level: financeLevel.value,
      month: FinanceMonthSummary.of(_today.yearMonth, facts),
    );
  }

  // --- Targets ---

  /// [value] rounded to two significant figures (1,008 -> 1,000; 252 -> 250),
  /// so suggested amounts read as friendly numbers in any currency.
  static double friendlyAmount(double value) {
    if (!value.isFinite || value <= 0) return 0;
    final exponent = (math.log(value) / math.ln10).floor() - 1;
    if (exponent >= 0) {
      final unit = math.pow(10, exponent).toDouble();
      return (value / unit).round() * unit;
    }
    final scale = math.pow(10, -exponent).toDouble();
    return (value * scale).round() / scale;
  }

  /// The suggested monthly spending budget in the display currency.
  double get defaultBudget => friendlyAmount(fromInr(_defaultBudgetInr));

  /// The suggested monthly savings goal in the display currency.
  double get defaultSavingsGoal => friendlyAmount(fromInr(_defaultSavingsInr));

  void _applyDefaultTargets() {
    spendingBudget.value = defaultBudget;
    savingsGoal.value = defaultSavingsGoal;
  }

  // --- Actions ---

  /// Logs a transaction on [date] (today by default). The date is clamped to
  /// the last [maxBackdateDays] days: never in the future, never older.
  Future<void> addTransaction({
    required FinanceCategory category,
    required Money amount,
    String subcategory = '',
    List<String> tags = const [],
    String note = '',
    LocalDate? date,
  }) async {
    final now = _clock.nowUtcIso();
    final day = clampLogDate(date ?? _today);
    await _repo.add(
      MoneyTransaction(
        uid: _uuid.next(),
        ownerUid: _ownerUid(),
        createdAt: now,
        updatedAt: now,
        amount: amount,
        category: category,
        subcategory: subcategory,
        tags: tags,
        note: note,
        date: day,
      ),
    );
    await _afterChange(day);
  }

  /// Deletes [t] and the XP it earned; [restoreTransaction] undoes it.
  Future<void> deleteTransaction(MoneyTransaction t) async {
    await _repo.delete(t.uid, _clock.nowUtcIso());
    await _afterChange(t.date);
  }

  /// Undoes [deleteTransaction]: the entry and its XP come back.
  Future<void> restoreTransaction(MoneyTransaction t) async {
    final dates = await _repo.restoreTransaction(t.uid, _clock.nowUtcIso());
    if (dates.isEmpty) return;
    await _refresh();
    await _xp.reconcileDays(dates);
    unawaited(_sync.pushAll());
  }

  Future<void> setTargets({
    required double budget,
    required double savings,
  }) async {
    spendingBudget.value = budget;
    savingsGoal.value = savings;
    _targetsCustomized = true;
    await _kv.writeDouble(StorageKeys.monthlySpendingBudget, budget);
    await _kv.writeDouble(StorageKeys.monthlySavingsGoal, savings);
  }

  Future<void> setCurrency(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty || !_fx.supports(normalized)) return;
    final changed = currencyCode.value != normalized;
    currencyCode.value = normalized;
    await _kv.writeString(StorageKeys.currencyCode, normalized);
    // Suggested targets follow the currency until the user sets their own.
    if (changed && !_targetsCustomized) _applyDefaultTargets();
    if (changed && !onboardingDone.value) {
      onboardingLevelNeedsRecalc.value = true;
    }
    _evaluate();
  }

  /// Applies the device locale's currency. Returns the code, or `null` when
  /// the locale has no supported currency.
  Future<String?> autoSelectCurrencyFromLocale() async {
    final code = _localeCurrencyCode();
    if (code == null) return null;
    await setCurrency(code);
    return code;
  }

  String? _localeCurrencyCode() {
    final code = _localeCurrency.detectCurrencyCode();
    return code != null && _fx.supports(code) ? code : null;
  }

  /// Records the next level once [levelUpStatus] is eligible (earns XP).
  Future<void> claimLevelUp() async {
    if (_claiming || !(levelUpStatus.value?.eligible ?? false)) return;
    _claiming = true;
    try {
      await _levels.record(
        domain: LevelDomain.finance,
        level: financeLevel.value + 1,
        date: _today,
        nowIso: _clock.nowUtcIso(),
      );
      await _loadLevel();
      await _afterChange(_today);
    } finally {
      _claiming = false;
    }
  }

  /// Saves onboarding answers (in the display currency) and sets the starting
  /// level. The starting level never earns XP.
  Future<void> completeOnboarding({
    required double income,
    required double balance,
  }) async {
    await _kv.writeDouble(StorageKeys.financeMonthlyIncome, income);
    await _kv.writeDouble(StorageKeys.financeBankBalance, balance);
    await _kv.writeInt(
      StorageKeys.financeStartLevel,
      recommendedStartLevel(income: income, balance: balance),
    );
    await _kv.writeString(StorageKeys.financeStartedOn, _today.key);
    await _kv.writeInt(StorageKeys.financeOnboardingDone, 1);
    onboardingDone.value = true;
    onboardingLevelNeedsRecalc.value = false;
    await _loadLevel();
    _evaluate();
  }

  void acknowledgeOnboardingCurrencyRecalcHint() {
    onboardingLevelNeedsRecalc.value = false;
  }

  Future<void> _afterChange(LocalDate date) async {
    await _refresh();
    await _xp.reconcileDay(date);
    unawaited(_sync.pushAll());
  }
}
