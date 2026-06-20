import 'package:just_signals/just_signals.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/services/currency_geolocation_service.dart';
import '../../../core/util/date_keys.dart';
import '../data/finance_config_service.dart';
import '../data/finance_currency_service.dart';
import '../data/finance_repository.dart';
import '../data/finance_rules_service.dart';
import '../data/money_transaction.dart';
import '../domain/finance_framework.dart';
import '../domain/finance_categories.dart';
import '../domain/finance_rules.dart';

/// Reactive controller for the Finances feature: income/expense logging
/// against budget/savings goals, the 5-level Progressive Financial Evolution
/// Framework, per-level category unlocks, and spending cap enforcement.
class FinancesController {
  FinancesController({
    required FinanceRepository repository,
    required FinanceConfigService config,
    required XpEngine xpEngine,
    required KvService kv,
    required SyncService sync,
    required CurrencyGeolocationService currencyGeolocation,
    required FinanceCurrencyService currencyService,
    required FinanceRulesService rulesService,
  }) : _repo = repository,
       _config = config,
       _xp = xpEngine,
       _kv = kv,
       _sync = sync,
       _currencyGeolocation = currencyGeolocation,
       _currencyService = currencyService,
       _rulesService = rulesService;

  final FinanceRepository _repo;
  final FinanceConfigService _config;
  final XpEngine _xp;
  final KvService _kv;
  final SyncService _sync;
  final CurrencyGeolocationService _currencyGeolocation;
  final FinanceCurrencyService _currencyService;
  final FinanceRulesService _rulesService;

  static const double _defaultSpendingBudget = 2000;
  static const double _defaultSavingsGoal = 500;
  static const String _defaultCurrencySymbol = r'$';

  final Signal<List<MoneyTransaction>> monthTransactions =
      Signal<List<MoneyTransaction>>([]);
  final Signal<List<MoneyTransaction>> recentTransactions =
      Signal<List<MoneyTransaction>>([]);
  final Signal<double> spendingBudget = Signal<double>(_defaultSpendingBudget);
  final Signal<double> savingsGoal = Signal<double>(_defaultSavingsGoal);
  final Signal<int> financeLevel = Signal<int>(1);
  final Signal<String> currencySymbol = Signal<String>(_defaultCurrencySymbol);
  final Signal<bool> loading = Signal<bool>(false);
  final Signal<bool> onboardingDone = Signal<bool>(false);
  final Signal<bool> onboardingLevelNeedsRecalc = Signal<bool>(false);
  final Signal<double> monthlyIncome = Signal<double>(0);
  final Signal<double> bankBalance = Signal<double>(0);
  final Signal<List<RuleViolation>> activeRuleViolations =
      Signal<List<RuleViolation>>([]);

  // --- Derived month state ---

  MonthSummary get _summary => summarize(monthTransactions.value);
  double get monthIncome => _summary.income;
  double get monthExpense => _summary.expense;
  double get monthNet => _summary.net;

  Map<TransactionCategory, double> get expenseBreakdown =>
      expenseByCategory(monthTransactions.value);

  double get budgetFraction => spendingBudget.value <= 0
      ? 0
      : (monthExpense / spendingBudget.value).clamp(0, 1).toDouble();

  double get savingsFraction => savingsGoal.value <= 0
      ? 0
      : (monthNet.clamp(0, double.infinity) / savingsGoal.value)
            .clamp(0, 1)
            .toDouble();

  // --- Derived level state ---

  FinanceLevelInfo get financeLevelInfo =>
      FinanceFramework.forLevel(financeLevel.value);

  bool get canLevelUpFinance => FinanceFramework.canLevelUp(financeLevel.value);

  String get frameworkName => _config.config.meta.frameworkName;

  List<FinanceLevelInfo> get allFinanceLevels => _config.config.levels
      .map((level) => level.toDomain())
      .toList(growable: false);

  double get currentCurrencyModifier =>
      _currencyService.modifierForSymbol(currencySymbol.value);

  // --- Category policy helpers ---

  /// Returns the current month's spend total for a given [category].
  double spentThisMonthFor(TransactionCategory category) => monthTransactions
      .value
      .where((t) => t.type == TransactionType.expense && t.category == category)
      .fold(0.0, (sum, t) => sum + t.amount);

  /// Whether adding [amount] to [category] would exceed the monthly cap at the
  /// current level. Returns false if the category is uncapped or not found.
  bool wouldExceedCap(TransactionCategory category, double amount) {
    final cap = FinanceCategoryPolicy.monthlyCapFor(
      financeLevel.value,
      category,
    );
    if (cap == null) return false; // uncapped
    return spentThisMonthFor(category) + amount > cap;
  }

  /// Whether [category] is unlocked at the current finance level.
  bool isCategoryUnlocked(TransactionType type, TransactionCategory category) =>
      FinanceCategoryPolicy.isUnlocked(financeLevel.value, type, category);

  /// Canonical subcategories for a category, sourced from JSON config.
  List<String> subcategoriesFor(TransactionCategory category) {
    for (final item in _config.config.categories) {
      if (item.key == category.name) return item.subcategories;
    }
    return const [];
  }

  /// Popular tags for a type/category, sourced from JSON config.
  List<String> popularTagsFor({
    required TransactionType type,
    required TransactionCategory category,
  }) {
    final set = <String>{};
    for (final item in _config.config.tags) {
      if (item.type != type.name || item.category != category.name) continue;
      final tag = item.tag.trim();
      if (tag.isNotEmpty) set.add(tag);
    }
    return set.toList(growable: false);
  }

  /// Distinct tags present in current month expense transactions.
  List<String> monthExpenseTags() {
    final set = <String>{};
    for (final t in monthTransactions.value) {
      if (t.type != TransactionType.expense) continue;
      for (final tag in t.tags) {
        final cleaned = tag.trim();
        if (cleaned.isNotEmpty) set.add(cleaned);
      }
    }
    final values = set.toList();
    values.sort((a, b) => a.compareTo(b));
    return values;
  }

  /// Expense totals by category, optionally scoped by a selected tag.
  Map<TransactionCategory, double> expenseBreakdownFiltered({String? tag}) {
    final selected = tag?.trim();
    if (selected == null || selected.isEmpty) {
      return expenseByCategory(monthTransactions.value);
    }
    final filtered = monthTransactions.value.where(
      (t) => t.type == TransactionType.expense && t.tags.contains(selected),
    );
    return expenseByCategory(filtered);
  }

  Future<String?> readExpenseTagFilter() async {
    final tag = await _kv.readString(StorageKeys.financeExpenseTagFilter);
    final cleaned = tag?.trim();
    if (cleaned == null || cleaned.isEmpty) return null;
    return cleaned;
  }

  Future<void> saveExpenseTagFilter(String? tag) async {
    final cleaned = tag?.trim();
    if (cleaned == null || cleaned.isEmpty) {
      await _kv.delete(StorageKeys.financeExpenseTagFilter);
      return;
    }
    await _kv.writeString(StorageKeys.financeExpenseTagFilter, cleaned);
  }

  List<({String tag, double amount})> topExpenseTags({int limit = 4}) {
    final totals = <String, double>{};
    for (final t in monthTransactions.value) {
      if (t.type != TransactionType.expense || t.tags.isEmpty) continue;
      for (final tag in t.tags) {
        final cleaned = tag.trim();
        if (cleaned.isEmpty) continue;
        totals[cleaned] = (totals[cleaned] ?? 0) + t.amount;
      }
    }
    final ranked = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ranked
        .take(limit)
        .map((e) => (tag: e.key, amount: e.value))
        .toList(growable: false);
  }

  Future<void> load() async {
    loading.value = true;
    spendingBudget.value =
        await _kv.readDouble(StorageKeys.monthlySpendingBudget) ??
        _defaultSpendingBudget;
    savingsGoal.value =
        await _kv.readDouble(StorageKeys.monthlySavingsGoal) ??
        _defaultSavingsGoal;
    financeLevel.value = await _kv.readInt(StorageKeys.financeLevel) ?? 1;
    final storedCurrency = (await _kv.readString(
      StorageKeys.currencySymbol,
    ))?.trim();
    if (storedCurrency == null || storedCurrency.isEmpty) {
      final autoSymbol = await _currencyGeolocation.detectCurrencySymbol();
      final resolved = autoSymbol?.trim().isNotEmpty == true
          ? autoSymbol!.trim()
          : _defaultCurrencySymbol;
      currencySymbol.value = resolved;
      await _kv.writeString(StorageKeys.currencySymbol, resolved);
    } else {
      currencySymbol.value = storedCurrency;
    }
    onboardingDone.value =
        (await _kv.readInt(StorageKeys.financeOnboardingDone) ?? 0) == 1;
    onboardingLevelNeedsRecalc.value = false;
    monthlyIncome.value =
        await _kv.readDouble(StorageKeys.financeMonthlyIncome) ?? 0;
    bankBalance.value =
        await _kv.readDouble(StorageKeys.financeBankBalance) ?? 0;

    await _refresh();
    await _rulesService.load();
    _evaluateRules();
    loading.value = false;
  }

  Future<void> _refresh() async {
    final (start, end) = _currentMonthRange();
    monthTransactions.value = await _repo.transactionsInRange(start, end);
    recentTransactions.value = await _repo.recentTransactions();
  }

  Future<void> addTransaction(MoneyTransaction t) async {
    await _repo.add(t);
    await _refresh();
    _evaluateRules();
    await _xp.award(5, category: LifeCategory.finances);
    _unawaitedSync();
  }

  Future<void> deleteTransaction(MoneyTransaction t) async {
    if (t.id == null) return;
    await _repo.delete(t.id!);
    await _refresh();
  }

  Future<void> setTargets({
    required double budget,
    required double savings,
  }) async {
    spendingBudget.value = budget;
    savingsGoal.value = savings;
    await _kv.writeDouble(StorageKeys.monthlySpendingBudget, budget);
    await _kv.writeDouble(StorageKeys.monthlySavingsGoal, savings);
  }

  Future<void> setCurrencySymbol(String symbol) async {
    final trimmed = symbol.trim().isEmpty
        ? _defaultCurrencySymbol
        : symbol.trim();
    final changed = currencySymbol.value != trimmed;
    currencySymbol.value = trimmed;
    await _kv.writeString(StorageKeys.currencySymbol, trimmed);

    if (changed && !onboardingDone.value) {
      onboardingLevelNeedsRecalc.value = true;
    }
  }

  /// Detects currency from the current location/locale and applies it.
  /// Returns the resolved symbol when detection succeeds.
  Future<String?> autoSelectCurrencyFromLocation() async {
    final autoSymbol = await _currencyGeolocation.detectCurrencySymbol();
    final trimmed = autoSymbol?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    await setCurrencySymbol(trimmed);
    return trimmed;
  }

  /// Advances the financial level. Progression is manual — the user decides
  /// when they have met the milestone for their current stage.
  Future<void> levelUpFinance() async {
    if (!canLevelUpFinance) return;
    final next = financeLevel.value + 1;
    financeLevel.value = next;
    await _kv.writeInt(StorageKeys.financeLevel, next);
    await _xp.award(50 * next, category: LifeCategory.finances);
  }

  /// Saves onboarding inputs, calculates the starting level, and marks
  /// onboarding complete.
  Future<void> completeOnboarding({
    required double income,
    required double balance,
  }) async {
    monthlyIncome.value = income;
    bankBalance.value = balance;
    await _kv.writeDouble(StorageKeys.financeMonthlyIncome, income);
    await _kv.writeDouble(StorageKeys.financeBankBalance, balance);

    final level = calculateFinanceStartLevel(
      monthlyIncome: income,
      bankBalance: balance,
      currencyModifier: currentCurrencyModifier,
    );
    financeLevel.value = level;
    await _kv.writeInt(StorageKeys.financeLevel, level);

    onboardingDone.value = true;
    onboardingLevelNeedsRecalc.value = false;
    await _kv.writeInt(StorageKeys.financeOnboardingDone, 1);
  }

  void acknowledgeOnboardingCurrencyRecalcHint() {
    onboardingLevelNeedsRecalc.value = false;
  }

  /// First and last day of the current calendar month as yyyy-MM-dd keys.
  (String, String) _currentMonthRange() {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final last = DateTime(now.year, now.month + 1, 0);
    return (dateKey(first), dateKey(last));
  }

  void _unawaitedSync() {
    // Fire-and-forget; sync is best-effort and offline-safe.
    _sync.pushAll();
  }

  /// Evaluate finance rules for the current level and state, update violations.
  void _evaluateRules() {
    if (!_rulesService.isLoaded) return;

    final context = FinanceRuleContext(
      level: financeLevel.value,
      monthlyIncome: monthlyIncome.value > 0 ? monthlyIncome.value : null,
      monthlyExpense: monthExpense,
      monthlyBudget: spendingBudget.value,
      categorySpending: Map.fromEntries(
        expenseBreakdown.entries.map((e) => MapEntry(e.key.name, e.value)),
      ),
      unlockedCategories: TransactionCategory.values
          .where(
            (c) => FinanceCategoryPolicy.isUnlocked(
              financeLevel.value,
              c.isIncome ? TransactionType.income : TransactionType.expense,
              c,
            ),
          )
          .map((c) => c.name)
          .toList(),
      bankBalance: bankBalance.value,
      recentTransactions: monthTransactions.value
          .map(
            (t) => (
              category: t.category.name,
              amount: t.amount,
              date: DateTime.tryParse(t.date) ?? DateTime.now(),
            ),
          )
          .toList(),
    );

    activeRuleViolations.value = _rulesService.checkLevel(
      financeLevel.value,
      context,
    );
  }
}
