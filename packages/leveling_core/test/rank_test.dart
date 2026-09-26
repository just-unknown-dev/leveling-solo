import 'package:leveling_core/leveling_core.dart';
import 'package:test/test.dart';

void main() {
  test('ranks follow player level boundaries', () {
    expect(PlayerRank.forLevel(1), PlayerRank.e);
    expect(PlayerRank.forLevel(4), PlayerRank.e);
    expect(PlayerRank.forLevel(5), PlayerRank.d);
    expect(PlayerRank.forLevel(19), PlayerRank.c);
    expect(PlayerRank.forLevel(20), PlayerRank.b);
    expect(PlayerRank.forLevel(44), PlayerRank.a);
    expect(PlayerRank.forLevel(45), PlayerRank.s);
    expect(PlayerRank.forLevel(999), PlayerRank.s);
    expect(PlayerRank.forLevel(0), PlayerRank.e);
  });

  test('next rank and letters', () {
    expect(PlayerRank.e.next, PlayerRank.d);
    expect(PlayerRank.s.next, isNull);
    expect(PlayerRank.values.map((r) => r.letter).join(), 'EDCBAS');
  });
}
