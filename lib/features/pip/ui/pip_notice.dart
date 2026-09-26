import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/settings/app_settings.dart';
import '../../../l10n/l10n.dart';
import '../pip_lines.dart';
import 'pip_avatar.dart';
import 'pip_mood.dart';

/// A one-line message from Pip with a small Pip beside it. Tapping it opens
/// Pip's grove.
///
/// Hidden entirely while the companion is turned off in settings.
class PipNotice extends StatelessWidget {
  const PipNotice({
    super.key,
    required this.message,
    this.expression = PipExpression.happy,
    this.mood,
    this.onTap,
  });

  /// Pip saying [line].
  PipNotice.line(PipLine line, {Key? key, PipMood? mood, VoidCallback? onTap})
    : this(
        key: key,
        message: line.text,
        expression: line.expression,
        mood: mood,
        onTap: onTap,
      );

  final String message;
  final PipExpression expression;

  /// Lets a screen flash Pip's expression (a cheer after a quest).
  final PipMood? mood;

  /// Defaults to opening the grove.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final settings = JustDi.getOrNull<AppSettings>();
    if (settings == null) return _build(context, AppSettings.defaultPipName);
    return SignalBuilder2<bool, String>(
      signal1: settings.companion,
      signal2: settings.pipName,
      builder: (context, on, name, _) =>
          on ? _build(context, name) : const SizedBox.shrink(),
    );
  }

  Widget _build(BuildContext context, String pipName) {
    final t = context.tokens;
    final radius = BorderRadius.circular(12);
    // The accent mixed toward the text colour: readable on the tint.
    final textColor = t.isNight
        ? Color.lerp(t.mana, Colors.white, 0.65)!
        : Color.lerp(t.mana, t.text, 0.3)!;
    final mood = this.mood;

    Widget pip(PipExpression expression) => PipAvatar.me(
      expression: expression,
      size: 32,
      excludeFromSemantics: true,
    );

    return Semantics(
      button: true,
      label: message,
      hint: context.l10n.pipNoticeHint(pipName),
      excludeSemantics: true,
      child: Material(
        color: Color.alphaBlend(
          t.mana.withValues(alpha: t.isNight ? 0.08 : 0.07),
          t.bg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: t.mana.withValues(alpha: 0.24)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap ?? () => context.push(Routes.grove),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
              child: Row(
                children: [
                  if (mood == null)
                    pip(expression)
                  else
                    ValueListenableBuilder<PipExpression?>(
                      valueListenable: mood,
                      builder: (context, _, _) => pip(mood.resolve(expression)),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(color: textColor),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, size: 18, color: t.mana),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
