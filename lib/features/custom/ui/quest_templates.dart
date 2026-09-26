import 'package:flutter/material.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/pixel_art.dart';

/// Ready-made starter quests offered on the empty Quests tab. Each one opens
/// the editor prefilled with its title and three level-1 milestones.
enum QuestTemplate {
  run10k,
  readBooks,
  emergencyFund;

  /// The template named by a route's `template` query parameter.
  static QuestTemplate? byId(String? id) {
    for (final template in values) {
      if (template.name == id) return template;
    }
    return null;
  }

  /// The quest editor, prefilled with this template.
  String get editorLocation => Uri(
    path: Routes.questNew,
    queryParameters: {'template': name},
  ).toString();

  String title(AppLocalizations l10n) => switch (this) {
    run10k => l10n.questsTemplateRunTitle,
    readBooks => l10n.questsTemplateReadTitle,
    emergencyFund => l10n.questsTemplateFundTitle,
  };

  /// The level-1 milestones.
  List<String> milestones(AppLocalizations l10n) => switch (this) {
    run10k => [
      l10n.questsTemplateRunStep1,
      l10n.questsTemplateRunStep2,
      l10n.questsTemplateRunStep3,
    ],
    readBooks => [
      l10n.questsTemplateReadStep1,
      l10n.questsTemplateReadStep2,
      l10n.questsTemplateReadStep3,
    ],
    emergencyFund => [
      l10n.questsTemplateFundStep1,
      l10n.questsTemplateFundStep2,
      l10n.questsTemplateFundStep3,
    ],
  };

  /// The pixel icon of the goal's life area.
  PixelGlyph get glyph => switch (this) {
    run10k => PixelGlyph.flag,
    readBooks => PixelGlyph.book,
    emergencyFund => PixelGlyph.coin,
  };

  /// The life area the goal belongs to, as an accent colour.
  Color color(AppTokens t) => switch (this) {
    run10k => t.areaQuests,
    readBooks => t.areaHabits,
    emergencyFund => t.areaMoney,
  };
}
