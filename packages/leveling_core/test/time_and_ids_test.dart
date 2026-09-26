import 'dart:math';

import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

void main() {
  group('LocalDate', () {
    test('parses and formats yyyy-MM-dd keys', () {
      final date = LocalDate.parse('2026-09-05');
      expect([date.year, date.month, date.day], [2026, 9, 5]);
      expect(date.key, '2026-09-05');
    });

    test('rejects malformed and overflowing keys', () {
      expect(LocalDate.tryParse('2026-02-30'), isNull);
      expect(LocalDate.tryParse('2026-9-5'), isNull);
      expect(LocalDate.tryParse('nope'), isNull);
      expect(LocalDate.tryParse(null), isNull);
    });

    test('day arithmetic is exact across daylight-saving changes', () {
      // US DST starts 2026-03-08, EU DST ends 2026-10-25.
      final before = LocalDate(2026, 3, 7);
      expect(before.addDays(1), LocalDate(2026, 3, 8));
      expect(before.addDays(2), LocalDate(2026, 3, 9));
      expect(LocalDate(2026, 3, 1).daysUntil(LocalDate(2026, 4, 1)), 31);
      expect(LocalDate(2026, 10, 24).daysUntil(LocalDate(2026, 10, 26)), 2);
    });

    test('from a local DateTime uses its wall-clock date', () {
      final lateNight = DateTime(2026, 3, 8, 23, 59);
      expect(LocalDate.fromDateTime(lateNight), LocalDate(2026, 3, 8));
    });

    test('weekStart is the ISO Monday', () {
      expect(LocalDate(2026, 9, 25).weekStart, LocalDate(2026, 9, 21));
      expect(LocalDate(2026, 9, 21).weekStart, LocalDate(2026, 9, 21));
      expect(LocalDate(2026, 9, 27).weekStart, LocalDate(2026, 9, 21));
    });

    test('YearMonth navigation and bounds', () {
      final jan = YearMonth(2027, 1);
      expect(jan.previous, YearMonth(2026, 12));
      expect(YearMonth(2026, 12).next, jan);
      expect(YearMonth(2028, 2).lastDay, LocalDate(2028, 2, 29));
      expect(YearMonth(2026, 9).contains(LocalDate(2026, 9, 30)), isTrue);
      expect(YearMonth(2026, 9).contains(LocalDate(2026, 10, 1)), isFalse);
    });
  });

  group('UuidV7', () {
    test('produces valid version-7 ids', () {
      final uuid = UuidV7();
      for (var i = 0; i < 50; i++) {
        expect(UuidV7.isValid(uuid.next()), isTrue);
      }
    });

    test('ids sort by creation time, including within one millisecond', () {
      final clock = FixedClock(DateTime.utc(2026, 9, 25, 12));
      final uuid = UuidV7(clock: clock, random: Random(7));
      final ids = <String>[];
      for (var i = 0; i < 20; i++) {
        ids.add(uuid.next());
      }
      clock.value = clock.value.add(const Duration(milliseconds: 1));
      ids.add(uuid.next());
      expect([...ids]..sort(), ids);
      expect(ids.toSet(), hasLength(ids.length));
    });
  });
}
