import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';

/// Button styles in an area's colour, so a tab's actions match the frame
/// around them (amber on Money, green on Health…). Mana stays the accent of
/// Today and the app shell.
abstract final class AreaButtons {
  /// A filled main action: the area colour with the on-accent text colour
  /// (dark in Night, white in Day; both ≥4.5:1 on the area colours).
  static ButtonStyle filled(BuildContext context, Color area) {
    final t = context.tokens;
    return FilledButton.styleFrom(
      backgroundColor: area,
      foregroundColor: t.onMana,
      iconColor: t.onMana,
    );
  }

  /// A secondary action: an outline and icon in the area colour.
  static ButtonStyle outlined(BuildContext context, Color area) {
    final t = context.tokens;
    return OutlinedButton.styleFrom(
      foregroundColor: t.text,
      iconColor: area,
      side: BorderSide(color: area.withValues(alpha: t.isNight ? 0.5 : 0.6)),
    );
  }
}
