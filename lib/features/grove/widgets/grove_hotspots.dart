import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../games/widgets/game_widgets.dart';
import '../art/grove_art.dart';

enum _Spot { breathe, boss, hop, firefly, glide, lantern }

/// The grove's buttons over the scene: Pip Hop at the pond, Breathe at the
/// tree, the Weekly Boss at the notice board, Firefly Catch on the meadow,
/// Leaf Glide over the tree's crown and Lantern Echo high in the sky on the
/// left. (The Shop is not a game: it sits in the grove's header.)
///
/// Buttons sit at their grid anchors scaled to the scene; when large text
/// makes two overlap, the later one moves to the nearest free place below
/// (or above) the others. [onPlaced] hears where they ended up, so Pip never
/// stops under one.
class GroveHotspots extends StatelessWidget {
  const GroveHotspots({
    super.key,
    required this.onHop,
    required this.onBreathe,
    required this.onBoss,
    required this.onFirefly,
    required this.onGlide,
    required this.onLantern,
    this.onPlaced,
  });

  final VoidCallback onHop;
  final VoidCallback onBreathe;
  final VoidCallback onBoss;
  final VoidCallback onFirefly;
  final VoidCallback onGlide;
  final VoidCallback onLantern;

  /// Called on every layout with the buttons' rectangles in grove grid
  /// units ([GroveArt.size]). It runs during layout: it must not rebuild or
  /// notify anyone.
  final ValueChanged<List<Rect>>? onPlaced;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomMultiChildLayout(
      delegate: _HotspotLayout(onPlaced),
      children: [
        for (final game in _games(
          context,
          onHop: onHop,
          onBreathe: onBreathe,
          onBoss: onBoss,
          onFirefly: onFirefly,
          onGlide: onGlide,
          onLantern: onLantern,
        ))
          LayoutId(
            id: game.spot,
            child: GamePillButton(
              label: game.label,
              hint: game.hint,
              icon: game.icon(16),
              borderColor: game.spot == _Spot.boss
                  ? t.danger.withValues(alpha: 0.45)
                  : null,
              onPressed: game.onPressed,
            ),
          ),
      ],
    );
  }
}

/// The grove's games and the Weekly Boss as a list, each with what it is:
/// large screens show it beside the scene, as well as the hotspots in it.
class GroveGameList extends StatelessWidget {
  const GroveGameList({
    super.key,
    required this.onHop,
    required this.onBreathe,
    required this.onBoss,
    required this.onFirefly,
    required this.onGlide,
    required this.onLantern,
  });

  final VoidCallback onHop;
  final VoidCallback onBreathe;
  final VoidCallback onBoss;
  final VoidCallback onFirefly;
  final VoidCallback onGlide;
  final VoidCallback onLantern;

  /// The games first, the boss last.
  static const List<_Spot> _order = [
    _Spot.hop,
    _Spot.breathe,
    _Spot.firefly,
    _Spot.glide,
    _Spot.lantern,
    _Spot.boss,
  ];

  @override
  Widget build(BuildContext context) {
    final games = {
      for (final game in _games(
        context,
        onHop: onHop,
        onBreathe: onBreathe,
        onBoss: onBoss,
        onFirefly: onFirefly,
        onGlide: onGlide,
        onLantern: onLantern,
      ))
        game.spot: game,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HudLabel(context.l10n.groveGames),
        const SizedBox(height: 10),
        for (final (i, spot) in _order.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          _GameRow(game: games[spot]!),
        ],
      ],
    );
  }
}

/// A game's icon in a tinted circle, its name over what it is, and a
/// chevron.
class _GameRow extends StatelessWidget {
  const _GameRow({required this.game});

  final _Game game;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: GameTile(
        onTap: game.onPressed,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: game.color.withValues(alpha: 0.12),
              ),
              child: game.icon(18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.label,
                    style: text.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    game.hint,
                    style: text.bodySmall!.copyWith(color: t.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            ExcludeSemantics(
              child: Icon(Icons.chevron_right_rounded, color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the grove's games, or the Weekly Boss.
typedef _Game = ({
  _Spot spot,
  String label,
  String hint,
  Color color,
  Widget Function(double size) icon,
  VoidCallback onPressed,
});

/// The hotspots' order: when large text makes two overlap, the later one
/// moves.
List<_Game> _games(
  BuildContext context, {
  required VoidCallback onHop,
  required VoidCallback onBreathe,
  required VoidCallback onBoss,
  required VoidCallback onFirefly,
  required VoidCallback onGlide,
  required VoidCallback onLantern,
}) {
  final t = context.tokens;
  final l10n = context.l10n;
  _Game line(
    _Spot spot,
    String label,
    String hint,
    Color color,
    void Function(Path path) shape,
    VoidCallback onPressed,
  ) => (
    spot: spot,
    label: label,
    hint: hint,
    color: color,
    icon: (size) => LineIcon(shape, color: color, size: size),
    onPressed: onPressed,
  );
  return [
    line(
      _Spot.breathe,
      l10n.groveBreathe,
      l10n.groveBreatheHint,
      t.mana,
      LineIcon.breathe,
      onBreathe,
    ),
    line(
      _Spot.boss,
      l10n.groveBoss,
      l10n.groveBossHint,
      t.danger,
      LineIcon.boss,
      onBoss,
    ),
    line(
      _Spot.hop,
      l10n.groveHop,
      l10n.groveHopHint,
      t.areaHealth,
      LineIcon.hop,
      onHop,
    ),
    (
      spot: _Spot.firefly,
      label: l10n.fireflyTitle,
      hint: l10n.fireflyHotspotHint,
      color: t.reward,
      icon: (size) => _JarIcon(color: t.reward, size: size),
      onPressed: onFirefly,
    ),
    line(
      _Spot.glide,
      l10n.glideTitle,
      l10n.glideHotspotHint,
      t.areaMoney,
      _leaf,
      onGlide,
    ),
    line(
      _Spot.lantern,
      l10n.lanternTitle,
      l10n.lanternHotspotHint,
      t.areaHabits,
      _lantern,
      onLantern,
    ),
  ];
}

/// A falling leaf with a breath of wind under it (Leaf Glide), drawn like
/// the other 24×24 line icons.
void _leaf(Path p) => p
  // The leaf, tilted, and its vein.
  ..moveTo(5, 13)
  ..cubicTo(8, 7, 14, 5, 20, 6)
  ..cubicTo(18, 12, 12, 15, 5, 13)
  ..moveTo(5, 13)
  ..lineTo(14, 9.5)
  // The wind.
  ..moveTo(4, 18)
  ..lineTo(11, 18)
  ..moveTo(14, 18)
  ..lineTo(17, 18);

/// A hanging paper lantern (Lantern Echo), drawn like the other 24×24 line
/// icons.
void _lantern(Path p) => p
  // The string and the top cap.
  ..moveTo(12, 1.5)
  ..lineTo(12, 4)
  ..moveTo(8.5, 4)
  ..lineTo(15.5, 4)
  // The paper body and its two ribs.
  ..addRRect(RRect.fromLTRBR(5, 6.5, 19, 18, const Radius.circular(5)))
  ..moveTo(9.5, 7)
  ..cubicTo(8.5, 10, 8.5, 14.5, 9.5, 17.5)
  ..moveTo(14.5, 7)
  ..cubicTo(15.5, 10, 15.5, 14.5, 14.5, 17.5)
  // The bottom cap.
  ..moveTo(8.5, 20.5)
  ..lineTo(15.5, 20.5);

/// A glass jar with a firefly in it (Firefly Catch), drawn like the other
/// 24×24 line icons.
class _JarIcon extends StatelessWidget {
  const _JarIcon({required this.color, this.size = 16});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _JarIconPainter(color));
}

class _JarIconPainter extends CustomPainter {
  _JarIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      // Lid.
      ..drawLine(const Offset(8, 4), const Offset(16, 4), stroke)
      // Glass.
      ..drawRRect(
        RRect.fromLTRBR(6, 7, 18, 20, const Radius.circular(3)),
        stroke,
      )
      // The firefly and its glow.
      ..drawCircle(const Offset(12, 14), 1.8, Paint()..color = color)
      ..drawLine(const Offset(12, 10), const Offset(12, 10.5), stroke)
      ..drawLine(const Offset(15.5, 14), const Offset(15, 14), stroke)
      ..drawLine(const Offset(8.5, 14), const Offset(9, 14), stroke)
      ..restore();
  }

  @override
  bool shouldRepaint(_JarIconPainter oldDelegate) => oldDelegate.color != color;
}

class _HotspotLayout extends MultiChildLayoutDelegate {
  _HotspotLayout(this.onPlaced);

  final ValueChanged<List<Rect>>? onPlaced;

  static const double _margin = 6;
  static const double _gap = 6;

  static Offset _anchor(_Spot spot) => switch (spot) {
    _Spot.breathe => GroveArt.hotspotAnchor(GroveHotspot.breathe),
    _Spot.boss => GroveArt.hotspotAnchor(GroveHotspot.boss),
    _Spot.hop => GroveArt.hotspotAnchor(GroveHotspot.hop),
    _Spot.firefly => GroveArt.hotspotAnchor(GroveHotspot.firefly),
    _Spot.glide => GroveArt.hotspotAnchor(GroveHotspot.glide),
    _Spot.lantern => GroveArt.hotspotAnchor(GroveHotspot.lantern),
  };

  @override
  void performLayout(Size size) {
    final scale = size.width / GroveArt.width;
    final placed = <Rect>[];
    final maxWidth = (size.width - 2 * _margin).clamp(0.0, double.infinity);
    for (final spot in _Spot.values) {
      if (!hasChild(spot)) continue;
      final child = layoutChild(
        spot,
        BoxConstraints(maxWidth: maxWidth, maxHeight: size.height),
      );
      final anchor = _anchor(spot) * scale;
      double clampX(double x) => x.clamp(
        _margin,
        (size.width - child.width - _margin).clamp(_margin, double.infinity),
      );
      double clampY(double y) => y.clamp(
        _margin,
        (size.height - child.height - _margin).clamp(_margin, double.infinity),
      );
      bool free(Rect rect) =>
          !placed.any((r) => r.inflate(_gap / 2).overlaps(rect));

      final wanted = Offset(clampX(anchor.dx), clampY(anchor.dy)) & child;
      var rect = wanted;
      if (!free(rect)) {
        // The nearest free place right below or above a placed button
        // (moving past several buttons if need be).
        final candidates =
            [
              for (final r in placed) ...[
                Offset(wanted.left, clampY(r.bottom + _gap)) & child,
                Offset(wanted.left, clampY(r.top - _gap - child.height)) &
                    child,
              ],
            ]..sort(
              (a, b) => (a.top - wanted.top).abs().compareTo(
                (b.top - wanted.top).abs(),
              ),
            );
        final spotFree = candidates.where(free).firstOrNull;
        if (spotFree != null) {
          rect = spotFree;
        } else {
          // Nowhere free (a tiny scene): below the first button it hits.
          final hit = placed.firstWhere(
            (r) => r.inflate(_gap / 2).overlaps(rect),
          );
          rect = Offset(rect.left, clampY(hit.bottom + _gap)) & child;
        }
      }
      positionChild(spot, rect.topLeft);
      placed.add(rect);
    }
    final report = onPlaced;
    if (report != null && scale > 0) {
      report([
        for (final r in placed)
          Rect.fromLTRB(
            r.left / scale,
            r.top / scale,
            r.right / scale,
            r.bottom / scale,
          ),
      ]);
    }
  }

  @override
  bool shouldRelayout(_HotspotLayout oldDelegate) =>
      oldDelegate.onPlaced != onPlaced;
}
