/// Player ranks from E (just started) to S, earned by overall player level.
///
/// With [LevelCurve], steady daily play reaches C in about two months, B in
/// about six and S after a few years.
enum PlayerRank {
  e(1),
  d(5),
  c(10),
  b(20),
  a(30),
  s(45);

  const PlayerRank(this.minLevel);

  /// The first player level at this rank.
  final int minLevel;

  /// The rank letter shown in the UI ("E" … "S").
  String get letter => name.toUpperCase();

  /// The next rank up, or null at S.
  PlayerRank? get next => index + 1 < values.length ? values[index + 1] : null;

  static PlayerRank forLevel(int level) {
    var rank = PlayerRank.e;
    for (final candidate in values) {
      if (level >= candidate.minLevel) rank = candidate;
    }
    return rank;
  }
}
