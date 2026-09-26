import 'dart:math' as math;

import '../xp/rank.dart';
import '../xp/xp_policy.dart';

/// Pip's body shape: one form per [PlayerRank], so Pip evolves at every
/// rank-up.
enum PipForm {
  sprout(PlayerRank.e),
  twoLeaves(PlayerRank.d),
  bud(PlayerRank.c),
  bloom(PlayerRank.b),
  leafCrown(PlayerRank.a),
  crown(PlayerRank.s);

  const PipForm(this.rank);

  final PlayerRank rank;

  static PipForm forRank(PlayerRank rank) =>
      values.firstWhere((form) => form.rank == rank);
}

/// Small details Pip gains one per level within a form, in this order. They
/// reset when Pip evolves; only the S-rank form ever shows all of them.
enum PipMark {
  spot1,
  sash,
  spark1,
  spot2,
  arms,
  tassel,
  spark2,
  eyeGlint,
  spot3,
  spark3,
  blush,
  rankPin,
  aura,
  spark4,
  goldRim,
}

/// Pip's mood. Chosen by the UI; it never depends on progress.
enum PipExpression { neutral, happy, cheer, thinking, sleepy }

/// How Pip looks, derived only from the player level and per-category XP, so
/// every device draws the same Pip.
class PipLook {
  const PipLook._({
    required this.level,
    required this.form,
    required this.rank,
    required this.marks,
    required this.sashArea,
    required this.fullyGrown,
    required this.levelsToNextForm,
  });

  /// First level at which Pip is fully grown: S rank with all marks.
  static const int fullyGrownLevel = 60;

  /// Pip at player [level] (clamped to at least 1).
  ///
  /// Each level within a rank adds the next [PipMark]; the sash takes the
  /// colour of the life area with the most XP in [categoryXp].
  static PipLook forLevel(
    int level, {
    Map<XpCategory, int> categoryXp = const {},
  }) {
    final clamped = math.max(1, level);
    final rank = PlayerRank.forLevel(clamped);
    final markCount = math.min(PipMark.values.length, clamped - rank.minLevel);
    final next = rank.next;
    return PipLook._(
      level: clamped,
      form: PipForm.forRank(rank),
      rank: rank,
      marks: List.unmodifiable(PipMark.values.take(markCount)),
      sashArea: topArea(categoryXp),
      fullyGrown: clamped >= fullyGrownLevel,
      levelsToNextForm: next == null ? null : next.minLevel - clamped,
    );
  }

  /// The category with the most XP (ties go to the earlier [XpCategory]);
  /// `null` when no category has positive XP.
  static XpCategory? topArea(Map<XpCategory, int> categoryXp) {
    XpCategory? best;
    var bestXp = 0;
    for (final category in XpCategory.values) {
      final xp = categoryXp[category] ?? 0;
      if (xp > bestXp) {
        best = category;
        bestXp = xp;
      }
    }
    return best;
  }

  final int level;
  final PipForm form;
  final PlayerRank rank;

  /// Marks earned in the current form, in [PipMark] order.
  final List<PipMark> marks;

  /// Colour of the sash (drawn only once [PipMark.sash] is in [marks]).
  final XpCategory? sashArea;

  final bool fullyGrown;

  /// Levels until the next evolution; `null` at the final form.
  final int? levelsToNextForm;

  bool has(PipMark mark) => marks.contains(mark);

  @override
  bool operator ==(Object other) =>
      other is PipLook &&
      other.level == level &&
      other.form == form &&
      other.rank == rank &&
      other.marks.length == marks.length &&
      other.sashArea == sashArea &&
      other.fullyGrown == fullyGrown &&
      other.levelsToNextForm == levelsToNextForm;

  // Marks are always a prefix of PipMark.values, so their count identifies
  // them.
  @override
  int get hashCode => Object.hash(
    level,
    form,
    rank,
    marks.length,
    sashArea,
    fullyGrown,
    levelsToNextForm,
  );

  @override
  String toString() =>
      'PipLook(level $level, ${form.name}, ${marks.length} marks)';
}

/// What changed between two looks, for the level-up celebration.
class PipChange {
  const PipChange({
    required this.evolved,
    required this.newMarks,
    required this.from,
    required this.to,
  });

  /// Rank-ups evolve Pip and bring the new form's marks (usually none).
  /// Within a form the marks gained are new. Losing levels (revoked XP) is
  /// neither an evolution nor brings new marks.
  static PipChange between(PipLook before, PipLook after) {
    final evolved = after.form.index > before.form.index;
    final List<PipMark> newMarks;
    if (evolved) {
      newMarks = after.marks;
    } else if (after.form == before.form &&
        after.marks.length > before.marks.length) {
      newMarks = List.unmodifiable(after.marks.skip(before.marks.length));
    } else {
      newMarks = const [];
    }
    return PipChange(
      evolved: evolved,
      newMarks: newMarks,
      from: before.form,
      to: after.form,
    );
  }

  final bool evolved;
  final List<PipMark> newMarks;
  final PipForm from;
  final PipForm to;

  bool get isEmpty => !evolved && newMarks.isEmpty;
}
