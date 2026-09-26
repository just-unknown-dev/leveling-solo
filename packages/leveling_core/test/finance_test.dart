import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

FinanceFact fact(LocalDate date, FinanceCategory category, double inr) =>
    FinanceFact(date: date, category: category, amountInr: inr);

/// A month that meets every level-1..4 criterion: salary, rent, daily food,
/// one savings transfer and some investment income.
List<FinanceFact> goodMonth(
  YearMonth month, {
  double salary = 300000,
  double foodPerDay = 200,
  bool transfer = true,
  double investment = 0,
}) => [
  fact(month.firstDay, FinanceCategory.salary, salary),
  fact(month.firstDay.addDays(1), FinanceCategory.housing, 7000),
  for (var d = 2; d < 22; d++)
    fact(month.firstDay.addDays(d), FinanceCategory.food, foodPerDay),
  if (transfer) fact(month.firstDay.addDays(3), FinanceCategory.savings, 5000),
  if (investment > 0)
    fact(month.firstDay.addDays(4), FinanceCategory.investment, investment),
];

void main() {
  group('Money', () {
    test('parses Indian and international grouping', () {
      expect(
        Money.tryParse('1,00,000.50', 'INR'),
        const Money(10000050, 'INR'),
      );
      expect(Money.tryParse('1 234.5', 'USD'), const Money(123450, 'USD'));
      expect(Money.tryParse('99', 'EUR'), const Money(9900, 'EUR'));
    });

    test('respects each currency\'s minor units', () {
      expect(Money.tryParse('1000', 'JPY'), const Money(1000, 'JPY'));
      expect(Money.tryParse('1000.5', 'JPY'), isNull);
      expect(Money.tryParse('1.234', 'KWD'), const Money(1234, 'KWD'));
      expect(Money.tryParse('12.345', 'INR'), isNull);
    });

    test('rejects malformed and absurd input', () {
      for (final input in ['', 'abc', '1.2.3', '-5', '1e9', '9999999999999']) {
        expect(Money.tryParse(input, 'INR'), isNull, reason: input);
      }
    });

    test('formats without floating-point drift', () {
      final sum =
          Money.tryParse('0.10', 'INR')! + Money.tryParse('0.20', 'INR')!;
      expect(sum.toPlainString(), '0.30');
      expect(const Money(1500, 'JPY').toPlainString(), '1500');
    });
  });

  group('PppTable', () {
    test('INR is the unit and USD reflects purchasing power', () {
      const ppp = PppTable.standard;
      expect(ppp.inrPerUnit('INR'), 1.0);
      // One dollar buys roughly what ₹15–30 buys in India.
      expect(ppp.inrPerUnit('USD'), inInclusiveRange(15, 30));
      expect(ppp.toInr(const Money(100, 'USD')), ppp.inrPerUnit('USD'));
    });

    test('round-trips through INR-PPP', () {
      const ppp = PppTable.standard;
      final back = ppp.fromInr(ppp.toInr(const Money(123456, 'EUR')), 'EUR');
      expect(back, const Money(123456, 'EUR'));
    });
  });

  group('FinancePolicy', () {
    test('every category can be logged at every level', () {
      for (final level in FinancePolicy.levels) {
        for (final category in FinanceCategory.values) {
          expect(level.isUnlocked(category), isTrue, reason: '$category');
        }
      }
      expect(FinancePolicy.forLevel(5).monthlyCapsInr, isEmpty);
      expect(FinancePolicy.forLevel(5).levelUp, isNull);
    });

    test('start level from onboarding answers (INR)', () {
      expect(
        FinancePolicy.startLevel(
          monthlyIncomeInr: 20000,
          bankBalanceInr: 10000,
        ),
        1,
      );
      expect(
        FinancePolicy.startLevel(
          monthlyIncomeInr: 60000,
          bankBalanceInr: 40000,
        ),
        2,
      );
      expect(
        FinancePolicy.startLevel(
          monthlyIncomeInr: 700000,
          bankBalanceInr: 1000000,
        ),
        5,
      );
    });

    test('start level scales other currencies by purchasing power', () {
      const ppp = PppTable.standard;
      final level = FinancePolicy.startLevel(
        monthlyIncomeInr: ppp.toInr(Money.fromMajor(5000, 'USD')),
        bankBalanceInr: ppp.toInr(Money.fromMajor(10000, 'USD')),
      );
      expect(level, 3);
    });
  });

  group('evaluateFinanceLevelUp', () {
    final today = LocalDate(2026, 9, 25);
    final august = YearMonth(2026, 8);

    test('level 1 advances after one qualifying month', () {
      final status = evaluateFinanceLevelUp(
        level: 1,
        facts: goodMonth(august, salary: 30000),
        today: today,
        levelStartedOn: august.firstDay,
      );
      expect(status.window, hasLength(1));
      expect(status.window.single.passed, isTrue);
      expect(status.eligible, isTrue);
    });

    test('the month in progress never counts', () {
      final status = evaluateFinanceLevelUp(
        level: 1,
        facts: goodMonth(YearMonth(2026, 9), salary: 30000),
        today: today,
        levelStartedOn: august.firstDay,
      );
      expect(status.eligible, isFalse);
    });

    test('months before the level started do not count', () {
      final status = evaluateFinanceLevelUp(
        level: 1,
        facts: goodMonth(august, salary: 30000),
        today: today,
        levelStartedOn: LocalDate(2026, 8, 15),
      );
      expect(status.window, isEmpty);
      expect(status.eligible, isFalse);
    });

    test('breaking a cap, logging too little or saving too little fails', () {
      FinanceMonthCheck check(List<FinanceFact> facts) =>
          evaluateFinanceLevelUp(
            level: 1,
            facts: facts,
            today: today,
            levelStartedOn: august.firstDay,
          ).window.single;

      final overCap = check(goodMonth(august, salary: 30000, foodPerDay: 400));
      expect(overCap.capsOk, isFalse);
      expect(overCap.breachedCaps, [FinanceCategory.food]);

      final sparse = check(goodMonth(august, salary: 30000).take(10).toList());
      expect(sparse.loggingOk, isFalse);

      final lowSavings = check(goodMonth(august, salary: 12000));
      expect(lowSavings.savingsRateOk, isFalse);
      expect(lowSavings.savingsAmountOk, isFalse);
    });

    test('level 2 needs three straight months with a savings transfer', () {
      final months = [YearMonth(2026, 6), YearMonth(2026, 7), august];
      final facts = [for (final m in months) ...goodMonth(m, salary: 60000)];
      final status = evaluateFinanceLevelUp(
        level: 2,
        facts: facts,
        today: today,
        levelStartedOn: LocalDate(2026, 6, 1),
      );
      expect(status.qualifyingMonthsInRow, 3);
      expect(status.eligible, isTrue);

      final noTransfer = evaluateFinanceLevelUp(
        level: 2,
        facts: [
          ...goodMonth(YearMonth(2026, 6), salary: 60000),
          ...goodMonth(YearMonth(2026, 7), salary: 60000),
          ...goodMonth(august, salary: 60000, transfer: false),
        ],
        today: today,
        levelStartedOn: LocalDate(2026, 6, 1),
      );
      expect(noTransfer.eligible, isFalse);
      expect(noTransfer.qualifyingMonthsInRow, 0);
    });

    test(
      'level 4 also needs passive income covering a month of essentials',
      () {
        final months = [for (var m = 3; m <= 8; m++) YearMonth(2026, m)];
        FinanceLevelUpStatus status(double investment) =>
            evaluateFinanceLevelUp(
              level: 4,
              facts: [
                for (final m in months)
                  ...goodMonth(m, salary: 300000, investment: investment),
              ],
              today: today,
              levelStartedOn: LocalDate(2026, 3, 1),
            );
        expect(status(0).passiveIncomeOk, isFalse);
        expect(status(0).eligible, isFalse);
        expect(status(2000).passiveIncomeOk, isTrue);
        expect(status(2000).eligible, isTrue);
      },
    );

    test('max level has nothing to claim', () {
      final status = evaluateFinanceLevelUp(
        level: 5,
        facts: const [],
        today: today,
        levelStartedOn: august.firstDay,
      );
      expect(status.criteria, isNull);
      expect(status.eligible, isFalse);
    });
  });

  group('financeAlerts', () {
    test('flags caps and overspending, never category use', () {
      final month = YearMonth(2026, 9);
      final summary = FinanceMonthSummary.of(month, [
        fact(month.firstDay, FinanceCategory.salary, 10000),
        fact(month.firstDay, FinanceCategory.food, 7000),
        fact(month.firstDay, FinanceCategory.transport, 1700),
        fact(month.firstDay, FinanceCategory.shopping, 3000),
      ]);
      final kinds = financeAlerts(
        level: 1,
        month: summary,
      ).map((a) => (a.kind, a.category)).toSet();
      expect(kinds, {
        (FinanceAlertKind.overCap, FinanceCategory.food),
        (FinanceAlertKind.nearCap, FinanceCategory.transport),
        (FinanceAlertKind.spendingAboveIncome, null),
      });
    });

    test('categories introduced at later levels raise no alert', () {
      final month = YearMonth(2026, 9);
      final summary = FinanceMonthSummary.of(month, [
        fact(month.firstDay, FinanceCategory.business, 50000),
        fact(month.firstDay, FinanceCategory.investment, 2000),
        fact(month.firstDay, FinanceCategory.shopping, 300),
        fact(month.firstDay, FinanceCategory.entertainment, 200),
      ]);
      expect(financeAlerts(level: 1, month: summary), isEmpty);
    });
  });
}
