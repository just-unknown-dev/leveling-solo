import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:leveling_core/leveling_core.dart' show MotePolicy;

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../l10n/l10n.dart';
import '../../grove/art/pixel_art.dart';
import '../../rewards/state/rewards_controller.dart';

/// A 44 px round icon button for game screens (back, pause, close).
class GameCircleButton extends StatelessWidget {
  const GameCircleButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.foreground,
    this.iconSize = 20,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: iconSize,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        backgroundColor: background ?? t.surface,
        foregroundColor: foreground ?? t.text2,
        shape: CircleBorder(side: BorderSide(color: t.line)),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

/// A 44 px tall pill button with a small leading icon, used for the grove
/// hotspots.
class GamePillButton extends StatelessWidget {
  const GamePillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.hint,
    this.borderColor,
  });

  final String label;
  final Widget icon;
  final VoidCallback onPressed;

  /// Extra screen reader description ("Play a hopping game at the pond").
  final String? hint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final shape = StadiumBorder(side: BorderSide(color: borderColor ?? t.line));
    return Semantics(
      button: true,
      hint: hint,
      child: Material(
        color: t.bg.withValues(alpha: 0.88),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(dimension: 16, child: icon),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        color: t.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A stroked 24×24 line icon drawn from [shape] (matching the mockups' SVG
/// icons, which Material lacks).
class LineIcon extends StatelessWidget {
  const LineIcon(this.shape, {super.key, required this.color, this.size = 16});

  final void Function(Path path) shape;
  final Color color;
  final double size;

  /// Waves with an up arrow (Pip Hop).
  static void hop(Path p) => p
    ..moveTo(4, 16)
    ..cubicTo(7, 16, 7, 14, 10, 14)
    ..cubicTo(13, 14, 13, 16, 16, 16)
    ..cubicTo(19, 16, 19, 14, 20, 14)
    ..moveTo(9, 9)
    ..lineTo(12, 5)
    ..lineTo(15, 9);

  /// Two rings (Breathe).
  static void breathe(Path p) => p
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8))
    ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3));

  /// A diagonal blade (Weekly Boss).
  static void boss(Path p) => p
    ..moveTo(5, 19)
    ..lineTo(19, 5)
    ..moveTo(14, 5)
    ..lineTo(19, 5)
    ..lineTo(19, 10)
    ..moveTo(5, 14)
    ..lineTo(10, 19);

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _LineIconPainter(shape, color),
  );
}

class _LineIconPainter extends CustomPainter {
  _LineIconPainter(this.shape, this.color);

  final void Function(Path path) shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    shape(path);
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LineIconPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.shape != shape;
}

/// The mote diamond.
class MoteIcon extends StatelessWidget {
  const MoteIcon({super.key, this.size = 12, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MotePainter(color ?? context.tokens.reward),
  );
}

class _MotePainter extends CustomPainter {
  _MotePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w / 2, 0)
        ..lineTo(w, h / 2)
        ..lineTo(w / 2, h)
        ..lineTo(0, h / 2)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MotePainter oldDelegate) => oldDelegate.color != color;
}

/// A motes count chip: diamond, number and (optionally) the word "motes".
class MotesChip extends StatelessWidget {
  const MotesChip({
    super.key,
    required this.count,
    this.showUnit = true,
    this.background,
  });

  final int count;
  final bool showUnit;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      label: l10n.groveMotesLabel(count),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: background ?? t.reward.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.reward.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MoteIcon(),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: context.textStyles.stat.copyWith(
                color: t.reward,
                fontSize: showUnit ? 14 : 15,
              ),
            ),
            if (showUnit) ...[
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  l10n.groveMotesUnit(count),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontSize: 12, color: t.text2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Pixel heart for the Pip Hop HUD.
class PixelHeart extends StatelessWidget {
  const PixelHeart({super.key, required this.full, this.pixel = 3});

  final bool full;
  final double pixel;

  static const List<String> _rows = [
    '.XX.XX.',
    'XXXXXXX',
    'XXXXXXX',
    '.XXXXX.',
    '..XXX..',
    '...X...',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final art = PixelArt.fromRows(_rows, {
      'X': full ? t.danger : const Color(0xFF3A4652),
    });
    return CustomPaint(
      size: Size(7 * pixel, 6 * pixel),
      painter: _ArtPainter(art, pixel),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art, this.pixel);

  final PixelArt art;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) => art.paint(canvas, scale: pixel);

  @override
  bool shouldRepaint(_ArtPainter oldDelegate) =>
      oldDelegate.art != art || oldDelegate.pixel != pixel;
}

/// The reward line of a finished play: saving, "+N motes", or why the play
/// was practice only.
class PlayRewardText extends StatelessWidget {
  const PlayRewardText({super.key, required this.result, this.policy});

  final Future<PlayResult>? result;
  final MotePolicy? policy;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final body = Theme.of(context).textTheme.bodyMedium;
    final pending = result;
    if (pending == null) {
      return Text(
        l10n.groveRewardPractice,
        style: body?.copyWith(color: t.text2),
      );
    }
    return FutureBuilder<PlayResult>(
      future: pending,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            l10n.commonSomethingWrong,
            style: body?.copyWith(color: t.danger),
          );
        }
        final played = snapshot.data;
        if (played == null) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: t.mana),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l10n.groveRewardSaving,
                  style: body?.copyWith(color: t.text2),
                ),
              ),
            ],
          );
        }
        if (played.rewarded) {
          return Semantics(
            liveRegion: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MoteIcon(size: 14),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.groveRewardEarned(played.motes),
                    style: body?.copyWith(
                      color: t.reward,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppTypography.sans,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final max = (policy ?? MotePolicy.v1).maxRewardedPlaysPerDay;
        return Semantics(
          liveRegion: true,
          child: Text(
            played.reason == UnrewardedReason.allUsed
                ? l10n.groveRewardAllUsed(max)
                : l10n.groveRewardPractice,
            style: body?.copyWith(color: t.text2),
          ),
        );
      },
    );
  }
}

/// What the player picked on the pause sheet.
enum GamePauseChoice { resume, restart, quit }

/// Shows the pause sheet: Resume, Start over, Back to grove. Closing it
/// any other way returns null (resume).
Future<GamePauseChoice?> showGamePauseSheet(BuildContext context) =>
    showModalBottomSheet<GamePauseChoice>(
      context: context,
      showDragHandle: true,
      builder: (_) => const _PauseSheet(),
    );

class _PauseSheet extends StatelessWidget {
  const _PauseSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.grovePaused,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(GamePauseChoice.resume),
              child: Text(l10n.groveResume),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pop(GamePauseChoice.restart),
              child: Text(l10n.groveStartOver),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.of(context).pop(GamePauseChoice.quit),
              child: Text(l10n.groveBackToGrove),
            ),
          ],
        ),
      ),
    );
  }
}

/// The motes balance as a small gold pill for status cards (Today,
/// Profile). The tap target is 44 px tall around the pill.
class MotesPill extends StatelessWidget {
  const MotesPill({
    super.key,
    required this.count,
    required this.onTap,
    required this.hint,
  });

  final int count;
  final VoidCallback onTap;

  /// What tapping does, for the tooltip and screen readers.
  final String hint;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final radius = BorderRadius.circular(10);
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: t.reward.withValues(alpha: 0.1),
        borderRadius: radius,
        border: Border.all(color: t.reward.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 10, 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MoteIcon(size: 10),
            const SizedBox(width: 6),
            Text(
              NumberFormat.decimalPattern(l10n.localeName).format(count),
              maxLines: 1,
              style: context.textStyles.stat.copyWith(
                fontSize: 12,
                color: t.reward,
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l10n.groveMotesUnit(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.sans,
                  fontSize: 11,
                  height: 1.3,
                  color: t.text2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    // Its own semantics node, so a card around it doesn't merge into one
    // big button.
    return Semantics(
      container: true,
      button: true,
      label: l10n.groveMotesLabel(count),
      hint: hint,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: hint,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              widthFactor: 1,
              child: pill,
            ),
          ),
        ),
      ),
    );
  }
}
