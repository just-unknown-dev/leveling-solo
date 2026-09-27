import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../art/grove_art.dart';
import 'grove_lines.dart';
import 'grove_pip.dart';

/// Pip's line as a speech bubble over its head, kept inside the scene. It
/// fades in, stays for [PipWalker.bubbleLife] seconds and fades out (it
/// just appears and goes with reduced motion); a new line replaces it.
///
/// It takes no touches. On Android it is a live region, so TalkBack reads
/// each new line; elsewhere the grove announces lines itself.
class GrovePipBubble extends StatelessWidget {
  const GrovePipBubble({super.key, required this.pip});

  final GrovePip pip;

  /// Space kept free between the bubble and the scene's edges.
  static const double margin = 8;

  /// Widest bubble (logical pixels).
  static const double maxWidth = 208;

  static const double _fadeIn = 0.15;
  static const double _fadeOut = 0.4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / GroveArt.width;
        return ListenableBuilder(
          listenable: pip,
          builder: (context, _) {
            final walker = pip.walker;
            final bubble = walker.bubble;
            if (bubble == null || !scale.isFinite) {
              return const SizedBox.shrink();
            }
            final head = walker.head;
            // Just above the leaves on Pip's head.
            final anchor = Offset(head.x * scale, (head.y + 2) * scale);
            final age = bubble.age;
            final opacity = walker.reduceMotion
                ? 1.0
                : [
                    age / _fadeIn,
                    (PipWalker.bubbleLife - age) / _fadeOut,
                    1.0,
                  ].reduce((a, b) => a < b ? a : b).clamp(0.0, 1.0);
            return IgnorePointer(
              child: Opacity(
                opacity: opacity,
                child: CustomMultiChildLayout(
                  delegate: _BubbleLayout(
                    anchor: anchor,
                    // Keep clear of the game buttons where possible.
                    avoid: [
                      for (final r in walker.blocked)
                        Rect.fromLTWH(
                          r.left * scale,
                          r.top * scale,
                          r.width * scale,
                          r.height * scale,
                        ).inflate(4),
                    ],
                  ),
                  children: [
                    LayoutId(
                      id: _Part.body,
                      child: _BubbleBody(
                        text: groveLineText(context.l10n, bubble.line),
                        serial: bubble.serial,
                      ),
                    ),
                    LayoutId(id: _Part.tail, child: const _BubbleTail()),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

enum _Part { body, tail }

/// Places the bubble over [anchor] (its tail's tip), inside the box with
/// [GrovePipBubble.margin] to spare; the tail stays over Pip. Centred when
/// that is clear of [avoid] (the game buttons); otherwise extending left
/// or right, whichever covers the least of them.
class _BubbleLayout extends MultiChildLayoutDelegate {
  _BubbleLayout({required this.anchor, this.avoid = const []});

  final Offset anchor;
  final List<Rect> avoid;

  /// The narrowest a bubble squeezed between buttons may get.
  static const double _minWidth = 140;

  /// A bubble this tall at most sits over Pip's head (three lines at large
  /// text); buttons in this band limit its width.
  static const double _band = 96;

  double _covered(Rect bubble) {
    var area = 0.0;
    for (final r in avoid) {
      final overlap = bubble.intersect(r);
      if (overlap.width > 0 && overlap.height > 0) {
        area += overlap.width * overlap.height;
      }
    }
    return area;
  }

  @override
  void performLayout(Size size) {
    const margin = GrovePipBubble.margin;
    // The clear stretch around the tail between the buttons in the band
    // over Pip's head; the bubble wraps to fit it when it is wide enough.
    var lo = margin;
    var hi = size.width - margin;
    final bandTop = anchor.dy - _band;
    for (final r in avoid) {
      if (r.bottom <= bandTop || r.top >= anchor.dy) continue;
      if (r.right <= anchor.dx) {
        lo = math.max(lo, r.right);
      } else if (r.left >= anchor.dx) {
        hi = math.min(hi, r.left);
      }
    }
    final squeezed = hi - lo >= _minWidth;
    final maxWidth = (squeezed ? hi - lo : size.width - 2 * margin).clamp(
      0.0,
      GrovePipBubble.maxWidth,
    );
    final body = layoutChild(
      _Part.body,
      BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: (size.height - 2 * margin).clamp(0.0, double.infinity),
      ),
    );
    final tail = layoutChild(_Part.tail, BoxConstraints.loose(size));
    final maxLeft = (size.width - margin - body.width).clamp(
      margin,
      double.infinity,
    );
    final top = (anchor.dy - tail.height - body.height + 1).clamp(
      margin,
      (size.height - margin - body.height).clamp(margin, double.infinity),
    );
    // Centred, then reaching left, then reaching right of the tail.
    const inset = _BubbleTail.width * 1.5;
    final lowest = squeezed ? lo : margin;
    final highest = squeezed
        ? (hi - body.width).clamp(lowest, maxLeft)
        : maxLeft;
    var left = (anchor.dx - body.width / 2).clamp(lowest, highest);
    var best = _covered(Offset(left, top) & body);
    for (final candidate in [
      anchor.dx + inset - body.width,
      anchor.dx - inset,
    ]) {
      if (best == 0) break;
      final x = candidate.clamp(lowest, highest);
      final covered = _covered(Offset(x, top) & body);
      if (covered < best) {
        best = covered;
        left = x;
      }
    }
    positionChild(_Part.body, Offset(left, top));
    final tailX = anchor.dx.clamp(
      left + _BubbleTail.width,
      (left + body.width - _BubbleTail.width).clamp(
        left + _BubbleTail.width,
        double.infinity,
      ),
    );
    positionChild(
      _Part.tail,
      Offset(tailX - tail.width / 2, top + body.height - 1),
    );
  }

  @override
  bool shouldRelayout(_BubbleLayout oldDelegate) =>
      oldDelegate.anchor != anchor || !listEquals(oldDelegate.avoid, avoid);
}

/// The bubble's colours, as Today's speech bubble: a raised surface, a
/// line border and the accent mixed toward the text colour.
({Color fill, Color edge, Color text}) _colors(AppTokens t) => (
  fill: t.raised,
  edge: Color.lerp(t.line, t.muted, 0.12)!,
  text: t.isNight
      ? Color.lerp(t.mana, Colors.white, 0.65)!
      : Color.lerp(t.mana, t.text, 0.3)!,
);

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({required this.text, required this.serial});

  final String text;

  /// Alternates the (invisible) announcement so the same text said again
  /// is still a change for the live region.
  final int serial;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final colors = _colors(t);
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return Semantics(
      container: true,
      liveRegion: android,
      label: serial.isEven ? text : '$text​',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.edge),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Text(
            text,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: colors.text),
          ),
        ),
      ),
    );
  }
}

/// The bubble's tail: a small triangle pointing down at Pip, bordered on
/// its slanted sides so it joins the bubble's border.
class _BubbleTail extends StatelessWidget {
  const _BubbleTail();

  static const double width = 14;
  static const double height = 8;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context.tokens);
    return CustomPaint(
      size: const Size(width, height),
      painter: _TailPainter(fill: colors.fill, edge: colors.edge),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter({required this.fill, required this.edge});

  final Color fill;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w / 2, h)
        ..close(),
      Paint()..color = fill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0.5)
        ..lineTo(w / 2, h)
        ..lineTo(w, 0.5),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.edge != edge;
}
