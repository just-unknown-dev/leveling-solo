import 'package:flutter/material.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_tokens.dart';
import 'pip_avatar.dart';

/// The player's Pip standing in a small lit box, like a character portrait
/// on a game status card. Pip reflects the player's level, strongest area
/// and worn accessories ([PipAvatar.me]).
class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait({
    super.key,
    this.size = 92,
    this.expression = PipExpression.neutral,
    this.semanticLabel,
  });

  /// The box's side; Pip is drawn at the largest multiple of 16 that fits
  /// with room for the ground.
  final double size;
  final PipExpression expression;

  /// Replaces Pip's default screen-reader label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final pip = ((size * 0.7) / 16).floorToDouble() * 16;
    final ground = (size * 0.13).roundToDouble();
    final backdrop = Color.lerp(t.surface, t.bg, t.isNight ? 0.4 : 0.2)!;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Color.lerp(t.line, t.bg, 0.2)!),
        color: backdrop,
        gradient: RadialGradient(
          center: const Alignment(0, 0.1),
          radius: 0.7,
          colors: [
            t.mana.withValues(alpha: t.isNight ? 0.2 : 0.14),
            t.mana.withValues(alpha: 0),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Two faint stars above Pip.
          Positioned(
            top: size * 0.13,
            left: size * 0.15,
            child: _Speck(color: t.reward.withValues(alpha: 0.7)),
          ),
          Positioned(
            top: size * 0.24,
            right: size * 0.17,
            child: _Speck(color: t.text.withValues(alpha: 0.45)),
          ),
          // The ground Pip stands on.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: ground,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.lerp(backdrop, t.mana, t.isNight ? 0.12 : 0.1),
                border: Border(
                  top: BorderSide(
                    color: Color.lerp(t.line, t.mana, 0.35)!,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: ground - 2,
            child: Center(
              child: PipAvatar.me(
                expression: expression,
                size: pip,
                semanticLabel: semanticLabel,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Speck extends StatelessWidget {
  const _Speck({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: 2, child: ColoredBox(color: color));
}
