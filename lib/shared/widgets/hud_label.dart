import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// A small uppercase HUD label ("LEVEL", "DAILY QUESTS") in Space Grotesk.
///
/// Screen readers get [text] as written, not spelled out in capitals.
class HudLabel extends StatelessWidget {
  const HudLabel(this.text, {super.key, this.color});

  final String text;

  /// Defaults to the muted text colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      semanticsLabel: text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.textStyles.hud.copyWith(color: color),
    );
  }
}
