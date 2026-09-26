import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';

/// The standard card: surface fill, hairline border, radius 16.
///
/// Night has no shadow (depth comes from the surface colour); Day adds a
/// faint one. There is deliberately no backdrop blur: it would cost a save
/// layer per card and be invisible on the flat backgrounds.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.borderColor,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Gradient? gradient;

  static const double radius = 16;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: t.isNight
            ? null
            : [
                BoxShadow(
                  color: t.shadow.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              padding: padding,
              decoration: BoxDecoration(
                gradient: gradient,
                color: gradient == null ? t.surface : null,
                borderRadius: borderRadius,
                border: Border.all(color: borderColor ?? t.line),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
