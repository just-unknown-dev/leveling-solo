import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../../core/settings/app_settings.dart';
import '../../../l10n/l10n.dart';
import '../art/grove_art.dart';
import 'grove_pip.dart';

/// The grove's touch layer for Pip, laid over the scene and under the
/// hotspot buttons (so their taps win).
///
/// Tap Pip to talk, tap anywhere else to send it strolling there, long-press
/// Pip for its card and stroke a finger across it to pet it. Only touches
/// that start on Pip are claimed for long-presses and strokes, so the page
/// still scrolls. For screen readers Pip is a button (tap to talk,
/// long-press for the card) with a "Pet" action.
class GrovePipLayer extends StatefulWidget {
  const GrovePipLayer({super.key, required this.pip, required this.onCard});

  final GrovePip pip;

  /// Opens Pip's card.
  final VoidCallback onCard;

  /// Key of Pip's screen reader node, which follows Pip around.
  static const Key pipKey = ValueKey('grove.pip');

  /// Pip's touch target grows by this many logical pixels each way.
  static const double slop = 6;

  /// Pip's touch target is at least this big (logical pixels).
  static const double minTarget = 48;

  @override
  State<GrovePipLayer> createState() => _GrovePipLayerState();
}

class _GrovePipLayerState extends State<GrovePipLayer> {
  final PetStroke _stroke = PetStroke();

  GrovePip get _pip => widget.pip;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / GroveArt.width;
        if (!scale.isFinite || scale <= 0) return const SizedBox.expand();
        Offset toGrid(Offset local) => local / scale;
        // Generous: the sprite plus a margin, never under 48 px square.
        final side = GroveArt.pipSize * scale;
        final extra =
            GrovePipLayer.slop +
            ((GrovePipLayer.minTarget - side) / 2).clamp(0.0, double.infinity);
        bool onPip(Offset local) =>
            _pip.hits(toGrid(local), slop: extra / scale);

        return Stack(
          fit: StackFit.expand,
          children: [
            RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              gestures: {
                TapGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                      () => TapGestureRecognizer(debugOwner: this),
                      (r) => r.onTapUp = (details) {
                        final local = details.localPosition;
                        if (onPip(local)) {
                          _pip.tapPip();
                        } else {
                          _pip.tapGround(toGrid(local));
                        }
                      },
                    ),
                _PipLongPress:
                    GestureRecognizerFactoryWithHandlers<_PipLongPress>(
                      () => _PipLongPress(onPip: onPip, debugOwner: this),
                      (r) => r
                        ..onPip = onPip
                        ..onLongPress = _openCard,
                    ),
                _PipStroke: GestureRecognizerFactoryWithHandlers<_PipStroke>(
                  () => _PipStroke(onPip: onPip, debugOwner: this),
                  (r) => r
                    ..onPip = onPip
                    ..onStart = ((_) => _stroke.reset())
                    ..onUpdate = (details) {
                      if (_stroke.move(details.delta.dx)) _pip.pet();
                    },
                ),
              },
              child: const SizedBox.expand(),
            ),
            _PipNode(pip: _pip, scale: scale, onCard: _openCard),
          ],
        );
      },
    );
  }

  void _openCard() {
    _pip.touch();
    widget.onCard();
  }
}

/// Pip's screen reader button, placed over the sprite as it moves. It
/// takes no touches itself (the layer below handles them).
class _PipNode extends StatelessWidget {
  const _PipNode({
    required this.pip,
    required this.scale,
    required this.onCard,
  });

  final GrovePip pip;
  final double scale;
  final VoidCallback onCard;

  /// The name when no settings are registered.
  static final Signal<String> _defaultName = Signal<String>(
    AppSettings.defaultPipName,
  );

  @override
  Widget build(BuildContext context) {
    final settings = JustDi.getOrNull<AppSettings>();
    return ListenableBuilder(
      listenable: pip,
      builder: (context, _) {
        final r = pip.walker.spriteRect;
        return Positioned(
          key: GrovePipLayer.pipKey,
          left: r.left * scale,
          top: r.top * scale,
          width: r.width * scale,
          height: r.height * scale,
          child: SignalBuilder<String>(
            signal: settings?.pipName ?? _defaultName,
            builder: (context, name, _) {
              final l10n = context.l10n;
              return Semantics(
                button: true,
                label: l10n.grovePipLabel(name),
                onTap: pip.tapPip,
                onLongPress: onCard,
                customSemanticsActions: {
                  CustomSemanticsAction(label: l10n.grovePipPetAction(name)):
                      pip.pet,
                },
                child: const SizedBox.expand(),
              );
            },
          ),
        );
      },
    );
  }
}

/// A long-press that only starts on Pip.
class _PipLongPress extends LongPressGestureRecognizer {
  _PipLongPress({required this.onPip, super.debugOwner});

  bool Function(Offset local) onPip;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      onPip(event.localPosition) && super.isPointerAllowed(event);
}

/// A horizontal stroke that only starts on Pip.
class _PipStroke extends HorizontalDragGestureRecognizer {
  _PipStroke({required this.onPip, super.debugOwner});

  bool Function(Offset local) onPip;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      onPip(event.localPosition) && super.isPointerAllowed(event);
}
