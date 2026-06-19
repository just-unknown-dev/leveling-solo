import 'package:just_signals/just_signals.dart';

import '../../../core/data/storage/kv_service.dart';
import '../../../core/data/storage/storage_keys.dart';
import '../../../core/data/sync/sync_service.dart';
import '../../../core/leveling/life_category.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/util/date_keys.dart';
import '../data/finance_repository.dart';
import '../data/money_transaction.dart';
import '../domain/finance_framework.dart';

/// Reactive controller for the Finances feature: income/expense logging against
/// a monthly budget and savings goal, plus the manual 4-level money path.
class FinancesController {
  FinancesController({
    required FinanceRepository repository,
    required XpEngine xpEngine,
    required KvService kv,
    required SyncService sync,
  }) : _repo = repository,
       _xp = xpEngine,
       _kv = kv,
       _sync = sync;

  final FinanceRepository _repo;
  final XpEngine _xp;
  final KvService _kv;
  final SyncService _sync;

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

  Future<void> load() async {
    loading.value = true;
    spendingBudget.value =
        await _kv.readDouble(StorageKeys.monthlySpendingBudget) ??
        _defaultSpendingBudget;
    savingsGoal.value =
        await _kv.readDouble(StorageKeys.monthlySavingsGoal) ??
        _defaultSavingsGoal;
    financeLevel.value = await _kv.readInt(StorageKeys.financeLevel) ?? 1;
    currencySymbol.value =
        await _kv.readString(StorageKeys.currencySymbol) ??
        _defaultCurrencySymbol;

    await _refresh();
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
    currencySymbol.value = trimmed;
    await _kv.writeString(StorageKeys.currencySymbol, trimmed);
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
}
