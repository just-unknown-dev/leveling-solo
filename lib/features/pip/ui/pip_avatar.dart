import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../core/leveling/xp_engine.dart';
import '../../../core/settings/app_settings.dart';
import '../../../l10n/l10n.dart';
import '../../rewards/state/rewards_controller.dart';
import '../art/pip_art.dart';
import '../art/pip_composer.dart';
import '../art/pip_image_cache.dart';
import 'pip_labels.dart';

/// Pip, the pixel companion, drawn crisp at [size] logical pixels.
///
/// The first frame paints the pixel grid directly; once the cached 16×16
/// image is ready it is drawn instead (nearest-neighbour, so pixels stay
/// sharp). Night or Day colours follow the theme.
class PipAvatar extends StatelessWidget {
  const PipAvatar({
    super.key,
    required this.level,
    this.expression = PipExpression.neutral,
    this.size = 64,
    this.sashArea,
    this.accessories = const {},
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : _me = false;

  /// The user's own Pip: their level, strongest area and equipped shop
  /// accessories. Rebuilds when any of them change.
  const PipAvatar.me({
    super.key,
    this.expression = PipExpression.neutral,
    this.size = 64,
    this.semanticLabel,
    this.excludeFromSemantics = false,
  }) : level = 1,
       sashArea = null,
       accessories = const {},
       _me = true;

  /// Player level (sets the form and growth marks). Ignored by [PipAvatar.me].
  final int level;
  final PipExpression expression;

  /// Use multiples of 16 so each pixel maps to whole logical pixels.
  final double size;

  /// Colour of the sash mark. Ignored by [PipAvatar.me].
  final XpCategory? sashArea;

  /// Worn accessories, one per slot. Ignored by [PipAvatar.me].
  final Map<AccessorySlot, ShopItemId> accessories;

  /// Replaces the default label ("Pip, happy, Bud form").
  final String? semanticLabel;

  /// Hide Pip from screen readers (when a message next to it says enough).
  final bool excludeFromSemantics;

  final bool _me;

  static final PipImageCache _fallbackCache = PipImageCache();

  /// The app's image cache ([JustDi]), or a private one when none is
  /// registered.
  static PipImageCache get cache =>
      JustDi.getOrNull<PipImageCache>() ?? _fallbackCache;

  @override
  Widget build(BuildContext context) {
    if (_me) {
      return _MyPip(
        expression: expression,
        size: size,
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
      );
    }
    final spriteKey = PipSpriteKey(
      level: level,
      expression: expression,
      sashArea: sashArea,
      accessories: accessories,
      night: Theme.of(context).brightness == Brightness.dark,
    );
    final sprite = SizedBox.square(
      dimension: size,
      child: PipSprite(spriteKey: spriteKey),
    );
    if (excludeFromSemantics) return ExcludeSemantics(child: sprite);
    return Semantics(
      image: true,
      label: semanticLabel ?? _label(context),
      child: ExcludeSemantics(child: sprite),
    );
  }

  String _label(BuildContext context) {
    final l10n = context.l10n;
    final name =
        JustDi.getOrNull<AppSettings>()?.pipName.value ??
        AppSettings.defaultPipName;
    return l10n.pipSemantics(
      name,
      expression.label(l10n),
      PipLook.forLevel(level).form.label(l10n),
    );
  }
}

/// [PipAvatar.me]: follows the XP engine and the equipped accessories.
class _MyPip extends StatelessWidget {
  const _MyPip({
    required this.expression,
    required this.size,
    required this.semanticLabel,
    required this.excludeFromSemantics,
  });

  final PipExpression expression;
  final double size;
  final String? semanticLabel;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final xp = JustDi.getOrNull<XpEngine>();
    final rewards = JustDi.getOrNull<RewardsController>();
    final listenables = <ValueListenable<dynamic>>[
      ?xp?.progress,
      ?xp?.categoryXp,
      ?rewards?.equipped,
    ];
    return SignalConsumer(
      signals: listenables,
      builder: (context, _) {
        final categoryXp = <XpCategory, int>{
          for (final entry in (xp?.categoryXp.value ?? const {}).entries)
            ?XpCategory.tryParse(entry.key): entry.value,
        };
        return PipAvatar(
          level: xp?.progress.value.level ?? 1,
          expression: expression,
          size: size,
          sashArea: PipLook.topArea(categoryXp),
          accessories: rewards?.equipped.value ?? const {},
          semanticLabel: semanticLabel,
          excludeFromSemantics: excludeFromSemantics,
        );
      },
    );
  }
}

/// Draws the sprite for [spriteKey] filling its box: the cached image when
/// it is ready, else the composed pixels directly.
class PipSprite extends StatefulWidget {
  const PipSprite({super.key, required this.spriteKey});

  final PipSpriteKey spriteKey;

  @override
  State<PipSprite> createState() => _PipSpriteState();
}

class _PipSpriteState extends State<PipSprite> {
  PipSpriteKey? _requested;

  @override
  Widget build(BuildContext context) {
    final key = widget.spriteKey;
    final cache = PipAvatar.cache;
    final image = cache.cached(key);
    if (image == null && _requested != key) {
      _requested = key;
      cache.image(key).then((_) {
        if (mounted && widget.spriteKey == key) setState(() {});
      }).ignore();
    }
    return CustomPaint(
      painter: _PipPainter(
        image: image,
        colors: image == null ? PipComposer.colors(key) : null,
      ),
    );
  }
}

class _PipPainter extends CustomPainter {
  const _PipPainter({required this.image, required this.colors});

  final ui.Image? image;

  /// Cell colours, row by row, used until [image] exists.
  final List<Color?>? colors;

  @override
  void paint(Canvas canvas, Size size) {
    final image = this.image;
    if (image != null) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false,
      );
      return;
    }
    final colors = this.colors;
    if (colors == null) return;
    const n = PipArt.size;
    final cellW = size.width / n;
    final cellH = size.height / n;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final color = colors[y * n + x];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(x * cellW, y * cellH, cellW, cellH),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PipPainter oldDelegate) =>
      oldDelegate.image != image || !listEquals(oldDelegate.colors, colors);
}
