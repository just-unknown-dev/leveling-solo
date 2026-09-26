import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/settings/app_settings.dart';
import '../../../l10n/l10n.dart';

export '../../pip/ui/pip_labels.dart' show PipFormLabel;

/// The name the user gave Pip (default "Pip").
String pipName() =>
    JustDi.getOrNull<AppSettings>()?.pipName.value ??
    AppSettings.defaultPipName;

/// Names and celebration lines for Pip's growth marks.
extension PipMarkLabels on PipMark {
  /// The mark's name, e.g. "Spark".
  String get label => switch (this) {
    PipMark.spot1 ||
    PipMark.spot2 ||
    PipMark.spot3 => L10n.current.celebrateMarkSpot,
    PipMark.sash => L10n.current.celebrateMarkSash,
    PipMark.spark1 ||
    PipMark.spark2 ||
    PipMark.spark3 ||
    PipMark.spark4 => L10n.current.celebrateMarkSpark,
    PipMark.arms => L10n.current.celebrateMarkArms,
    PipMark.tassel => L10n.current.celebrateMarkTassel,
    PipMark.eyeGlint => L10n.current.celebrateMarkEyeGlint,
    PipMark.blush => L10n.current.celebrateMarkBlush,
    PipMark.rankPin => L10n.current.celebrateMarkRankPin,
    PipMark.aura => L10n.current.celebrateMarkAura,
    PipMark.goldRim => L10n.current.celebrateMarkGoldRim,
  };

  /// The level-up headline for Pip called [name], e.g. "Pip found a spark".
  String foundLine(String name) => switch (this) {
    PipMark.spot1 ||
    PipMark.spot2 ||
    PipMark.spot3 => L10n.current.celebrateFoundSpot(name),
    PipMark.sash => L10n.current.celebrateFoundSash(name),
    PipMark.spark1 ||
    PipMark.spark2 ||
    PipMark.spark3 ||
    PipMark.spark4 => L10n.current.celebrateFoundSpark(name),
    PipMark.arms => L10n.current.celebrateFoundArms(name),
    PipMark.tassel => L10n.current.celebrateFoundTassel(name),
    PipMark.eyeGlint => L10n.current.celebrateFoundEyeGlint(name),
    PipMark.blush => L10n.current.celebrateFoundBlush(name),
    PipMark.rankPin => L10n.current.celebrateFoundRankPin(name),
    PipMark.aura => L10n.current.celebrateFoundAura(name),
    PipMark.goldRim => L10n.current.celebrateFoundGoldRim(name),
  };
}

/// Celebration lines for Pip's forms (form names: [PipFormLabel]).
extension PipFormLines on PipForm {
  /// The rank-up line for Pip called [name], e.g. "Pip grew a bloom". Pip
  /// starts as a sprout, so that form has no line of its own.
  String grewLine(String name) => switch (this) {
    PipForm.sprout => name,
    PipForm.twoLeaves => L10n.current.celebrateGrewTwoLeaves(name),
    PipForm.bud => L10n.current.celebrateGrewBud(name),
    PipForm.bloom => L10n.current.celebrateGrewBloom(name),
    PipForm.leafCrown => L10n.current.celebrateGrewLeafCrown(name),
    PipForm.crown => L10n.current.celebrateGrewCrown(name),
  };

  /// E.g. "7 more levels until Pip blooms at B-rank." for [levels] levels
  /// left until this form.
  String untilLine(String name, int levels) {
    final letter = rank.letter;
    return switch (this) {
      PipForm.sprout => '',
      PipForm.twoLeaves => L10n.current.celebrateUntilTwoLeaves(
        name,
        levels,
        letter,
      ),
      PipForm.bud => L10n.current.celebrateUntilBud(name, levels, letter),
      PipForm.bloom => L10n.current.celebrateUntilBloom(name, levels, letter),
      PipForm.leafCrown => L10n.current.celebrateUntilLeafCrown(
        name,
        levels,
        letter,
      ),
      PipForm.crown => L10n.current.celebrateUntilCrown(name, levels, letter),
    };
  }
}

/// The level-up headline for [change]: the new mark, several new marks, or
/// (once Pip has them all) a proud Pip.
String foundLine(PipChange change, {required String name}) {
  final marks = change.newMarks;
  if (marks.isEmpty) return L10n.current.celebrateFullyGrown(name);
  if (marks.length == 1) return marks.single.foundLine(name);
  return L10n.current.celebrateFoundMarks(name, marks.length);
}

/// "One new growth mark per level." plus how far the next form is, for Pip
/// at [look]; empty once Pip is fully grown.
String growthLine(PipLook look, {required String name}) {
  if (look.fullyGrown) return '';
  final levels = look.levelsToNextForm;
  final next = look.rank.next;
  if (levels == null || next == null) {
    return L10n.current.celebrateFinalForm(name);
  }
  final perLevel = L10n.current.celebrateMarkPerLevel;
  return '$perLevel ${PipForm.forRank(next).untilLine(name, levels)}';
}
