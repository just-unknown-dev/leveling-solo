import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

void main() {
  group('IsoWeek.of', () {
    test('mid-year dates', () {
      final week = IsoWeek.of(LocalDate(2026, 9, 26));
      expect(week.key, '2026-W39');
      expect(week.monday, LocalDate(2026, 9, 21));
      expect(week.sunday, LocalDate(2026, 9, 27));
    });

    test('2026 has 53 weeks and runs into January 2027', () {
      // 2026-01-01 is a Thursday, so week 1 starts on 2025-12-29.
      expect(IsoWeek.of(LocalDate(2025, 12, 29)), IsoWeek(2026, 1));
      expect(IsoWeek.of(LocalDate(2025, 12, 28)).key, '2025-W52');
      expect(IsoWeek.of(LocalDate(2026, 12, 31)).key, '2026-W53');
      expect(IsoWeek.of(LocalDate(2027, 1, 1)).key, '2026-W53');
      expect(IsoWeek.of(LocalDate(2027, 1, 3)).key, '2026-W53');
      expect(IsoWeek.of(LocalDate(2027, 1, 4)).key, '2027-W01');
      expect(IsoWeek.weeksInYear(2026), 53);
      expect(IsoWeek.weeksInYear(2027), 52);
    });

    test('2020 (leap year starting on Wednesday) has 53 weeks', () {
      expect(IsoWeek.weeksInYear(2020), 53);
      expect(IsoWeek.of(LocalDate(2020, 12, 31)).key, '2020-W53');
      expect(IsoWeek.of(LocalDate(2021, 1, 3)).key, '2020-W53');
      expect(IsoWeek.of(LocalDate(2021, 1, 4)).key, '2021-W01');
      expect(IsoWeek.of(LocalDate(2020, 1, 1)).key, '2020-W01');
    });

    test('early-January days can belong to the previous year', () {
      expect(IsoWeek.of(LocalDate(2008, 12, 29)).key, '2009-W01');
      expect(IsoWeek.of(LocalDate(2010, 1, 3)).key, '2009-W53');
      expect(IsoWeek.of(LocalDate(2023, 1, 1)).key, '2022-W52');
      expect(IsoWeek.of(LocalDate(2023, 1, 2)).key, '2023-W01');
    });
  });

  group('IsoWeek', () {
    test('navigates across year boundaries', () {
      expect(IsoWeek(2026, 53).next, IsoWeek(2027, 1));
      expect(IsoWeek(2027, 1).previous, IsoWeek(2026, 53));
      expect(IsoWeek(2027, 52).next, IsoWeek(2028, 1));
      expect(IsoWeek(2028, 1).previous, IsoWeek(2027, 52));
    });

    test('out-of-range weeks roll over', () {
      expect(IsoWeek(2027, 53), IsoWeek(2028, 1));
      expect(IsoWeek(2027, 0), IsoWeek(2026, 53));
    });

    test('contains exactly Monday to Sunday', () {
      final week = IsoWeek(2026, 39);
      expect(week.contains(LocalDate(2026, 9, 20)), isFalse);
      expect(week.contains(LocalDate(2026, 9, 21)), isTrue);
      expect(week.contains(LocalDate(2026, 9, 27)), isTrue);
      expect(week.contains(LocalDate(2026, 9, 28)), isFalse);
    });

    test('keys parse back and reject impossible weeks', () {
      expect(IsoWeek.tryParse('2026-W39'), IsoWeek(2026, 39));
      expect(IsoWeek.tryParse('2026-W53'), IsoWeek(2026, 53));
      expect(IsoWeek.tryParse('2027-W53'), isNull);
      expect(IsoWeek.tryParse('2026-W00'), isNull);
      expect(IsoWeek.tryParse('2026-39'), isNull);
      expect(IsoWeek.tryParse(null), isNull);
      expect(IsoWeek(2026, 1).key, '2026-W01');
    });

    test('orders chronologically', () {
      final weeks = [IsoWeek(2027, 1), IsoWeek(2026, 53), IsoWeek(2026, 2)]
        ..sort();
      expect(weeks, [IsoWeek(2026, 2), IsoWeek(2026, 53), IsoWeek(2027, 1)]);
    });

    test('round-trips every day from 2019 to 2031', () {
      var previous = IsoWeek.of(LocalDate(2018, 12, 31));
      for (
        var date = LocalDate(2019, 1, 1);
        date.isBefore(LocalDate(2032, 1, 1));
        date = date.addDays(1)
      ) {
        final week = IsoWeek.of(date);
        expect(week.contains(date), isTrue, reason: '$date');
        expect(week.monday.weekday, DateTime.monday);
        expect(week.monday, date.weekStart);
        expect(week.sunday.weekday, DateTime.sunday);
        expect(week.week, inInclusiveRange(1, IsoWeek.weeksInYear(week.year)));
        expect(IsoWeek.tryParse(week.key), week);
        expect(IsoWeek(week.year, week.week), week);
        expect(week.next.previous, week);
        expect(IsoWeek.of(week.monday.addDays(3)).year, week.year);
        if (date.weekday == DateTime.monday) {
          expect(previous.next, week, reason: '$date');
        }
        previous = week;
      }
    });
  });
}
