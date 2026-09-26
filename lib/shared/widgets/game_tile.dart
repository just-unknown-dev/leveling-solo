import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import 'pixel_art.dart';

/// How a [GameTile] reads.
enum GameTileState {
  /// A normal row.
  plain,

  /// Finished: a step quieter than the rest.
  done,

  /// The thing to do next: lifted, with an edge in its [GameTile.accent].
  active,

  /// An invitation to set something up: a dashed edge in its accent.
  invite,
}

/// One row of the character-card look: a rounded tile that a quest, habit
/// or entry sits in. Tiles stack with an 8 px gap instead of dividers.
class GameTile extends StatelessWidget {
  const GameTile({
    super.key,
    required this.child,
    this.state = GameTileState.plain,
    this.accent,
    this.onTap,
    this.padding = const EdgeInsetsDirectional.fromSTEB(10, 8, 4, 8),
  });

  final Widget child;
  final GameTileState state;

  /// The area colour for [GameTileState.active] and
  /// [GameTileState.invite] edges; defaults to mana.
  final Color? accent;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  static const double radius = 14;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final edge = accent ?? t.mana;
    final (Color fill, Color border) = switch (state) {
      GameTileState.plain => (t.surface, t.line),
      GameTileState.done => (
        Color.lerp(t.surface, t.bg, 0.45)!,
        Color.lerp(t.line, t.bg, 0.3)!,
      ),
      GameTileState.active => (
        Color.lerp(t.surface, t.raised, 0.6)!,
        edge.withValues(alpha: t.isNight ? 0.4 : 0.5),
      ),
      GameTileState.invite => (t.surface, edge.withValues(alpha: 0.5)),
    };
    final shape = BorderRadius.circular(radius);
    Widget tile = Material(
      color: fill,
      borderRadius: shape,
      child: InkWell(
        onTap: onTap,
        borderRadius: shape,
        child: Padding(padding: padding, child: child),
      ),
    );
    tile = state == GameTileState.invite
        ? CustomPaint(
            foregroundPainter: _DashedBorderPainter(border, radius),
            child: tile,
          )
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: shape,
              border: Border.all(color: border),
            ),
            child: tile,
          );
    return tile;
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          Radius.circular(radius),
        ),
      );
    const dash = 5.0;
    const gap = 4.0;
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// A tinted square holding a [PixelGlyph], e.g. the heart of a health quest.
class AreaIconTile extends StatelessWidget {
  const AreaIconTile({
    super.key,
    required PixelGlyph this.glyph,
    required this.color,
    this.size = 36,
    this.dim = false,
  }) : icon = null;

  /// The same tile holding an ordinary icon, for items inside an area
  /// (a meal type, a spending category).
  const AreaIconTile.icon({
    super.key,
    required IconData this.icon,
    required this.color,
    this.size = 36,
    this.dim = false,
  }) : glyph = null;

  final PixelGlyph? glyph;
  final IconData? icon;
  final Color color;
  final double size;

  /// Quieter, for finished rows.
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final night = context.tokens.isNight;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: dim ? 0.08 : (night ? 0.16 : 0.12)),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: glyph != null
          ? PixelIcon(
              glyph!,
              color: dim ? color.withValues(alpha: 0.7) : color,
              size: (size * 0.45 / 8).roundToDouble() * 8,
            )
          : Icon(
              icon,
              size: size * 0.5,
              color: dim ? color.withValues(alpha: 0.7) : color,
            ),
    );
  }
}

/// The 44 px round check of a quest or habit: a ring in the area colour,
/// filled with a tick once done.
class GameCheckButton extends StatelessWidget {
  const GameCheckButton({
    super.key,
    required this.done,
    required this.color,
    required this.semanticLabel,
    this.onPressed,
    this.tooltip,
  });

  final bool done;
  final Color color;
  final String semanticLabel;
  final String? tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip ?? semanticLabel,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        padding: EdgeInsets.zero,
      ),
      icon: Semantics(
        label: semanticLabel,
        button: true,
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : Colors.transparent,
            border: done ? null : Border.all(color: color, width: 2),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 16, color: t.onMana)
              : null,
        ),
      ),
    );
  }
}
