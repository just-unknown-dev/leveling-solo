import 'package:leveling_core/leveling_core.dart';

import '../../../l10n/l10n.dart';

/// Display names of Pip's forms ("Sprout" … "Crown").
extension PipFormLabel on PipForm {
  String label(AppLocalizations l10n) => switch (this) {
    PipForm.sprout => l10n.pipFormSprout,
    PipForm.twoLeaves => l10n.pipFormTwoLeaves,
    PipForm.bud => l10n.pipFormBud,
    PipForm.bloom => l10n.pipFormBloom,
    PipForm.leafCrown => l10n.pipFormLeafCrown,
    PipForm.crown => l10n.pipFormCrown,
  };
}

/// Words for Pip's expressions, for screen readers ("happy", "sleepy").
extension PipExpressionLabel on PipExpression {
  String label(AppLocalizations l10n) => switch (this) {
    PipExpression.neutral => l10n.pipMoodNeutral,
    PipExpression.happy => l10n.pipMoodHappy,
    PipExpression.cheer => l10n.pipMoodCheer,
    PipExpression.thinking => l10n.pipMoodThinking,
    PipExpression.sleepy => l10n.pipMoodSleepy,
  };
}
