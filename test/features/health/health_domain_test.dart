import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/features/health/domain/health_framework.dart';
import 'package:leveling_solo/features/health/ui/widgets/health_widgets.dart';

void main() {
  group('MealType.forTime', () {
    MealType at(int hour, [int minute = 0]) =>
        MealType.forTime(DateTime(2026, 9, 26, hour, minute));

    test('follows the time of day', () {
      expect(at(0), MealType.breakfast);
      expect(at(7), MealType.breakfast);
      expect(at(10, 59), MealType.breakfast);
      expect(at(11), MealType.lunch);
      expect(at(15, 59), MealType.lunch);
      expect(at(16), MealType.snack);
      expect(at(17, 59), MealType.snack);
      expect(at(18), MealType.dinner);
      expect(at(22, 59), MealType.dinner);
      expect(at(23), MealType.snack);
      expect(at(23, 59), MealType.snack);
    });
  });

  group('TargetStepper steps', () {
    int up(int v) => TargetStepper.stepUp(v, min: 1200, max: 4000, step: 50);
    int down(int v) =>
        TargetStepper.stepDown(v, min: 1200, max: 4000, step: 50);

    test('move one step along the grid and stay in range', () {
      expect(up(2000), 2050);
      expect(down(2000), 1950);
      expect(up(2025), 2050, reason: 'snaps to the grid');
      expect(down(2025), 2000, reason: 'snaps to the grid');
      expect(up(4000), 4000);
      expect(down(1200), 1200);
      expect(up(3990), 4000);
    });
  });
}
