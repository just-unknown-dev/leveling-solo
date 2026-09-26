import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_typography.dart';
import 'pixel_art.dart';
import 'xp_bar.dart';

/// One attribute of the character card, e.g. "HEALTH  1,240 kcal" over a
/// thin bar in the area's colour.
///
/// With a null [fraction] the bar is a dashed empty track: the area isn't
/// set up yet, and [value] reads as an invitation ("Set up").
class AttributeRow extends StatelessWidget {
  const AttributeRow({
    super.key,
    required this.glyph,
    required this.color,
    required this.label,
    required this.value,
    this.fraction,
    this.onTap,
    this.semanticsLabel,
  });

  final PixelGlyph glyph;
  final Color color;
  final String label;
  final String value;
  final double? fraction;
  final VoidCallback? onTap;

  /// What a screen reader says, e.g. "Health: 1,240 kcal".
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final styles = context.textStyles;
    // Area colours lifted toward the text colour stay readable at 13 px.
    final valueColor = t.isNight ? Color.lerp(color, t.text, 0.35)! : color;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The value keeps its natural width (up to two thirds of the row);
        // the label gives way with an ellipsis.
        LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              PixelIcon(glyph, color: color, size: 12),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: styles.hud.copyWith(color: t.text2, fontSize: 11),
                ),
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 2 / 3),
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: fraction == null
                      ? TextStyle(
                          fontFamily: AppTypography.sans,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: valueColor,
                        )
                      : styles.stat.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: valueColor,
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (fraction == null)
          SizedBox(height: 4, child: CustomPaint(painter: _DashedTrack(t.line)))
        else
          XpBar(fraction: fraction!, height: 4, color: color),
      ],
    );
    return Semantics(
      label: semanticsLabel ?? '$label: $value',
      button: onTap != null,
      excludeSemantics: true,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: content,
              ),
            ),
    );
  }
}

class _DashedTrack extends CustomPainter {
  const _DashedTrack(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, 6, size.height),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedTrack oldDelegate) => oldDelegate.color != color;
}
