import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:just_di/just_di.dart';

import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import 'pip_walker.dart';

export 'pip_walker.dart';

/// Pip in the grove for Flutter: the shared [PipWalker] plus the taps,
/// strokes, sounds and haptics around it. Notifies listeners whenever Pip
/// looks different, so the fallback painter, the speech bubble and Pip's
/// screen reader node follow it.
///
/// The grove screen drives it with [tick]; the engine scene reads the same
/// [walker] each step.
class GrovePip extends ChangeNotifier {
  GrovePip({required int seed, required this.facts, this.onSay})
    : walker = PipWalker(seed: seed);

  final PipWalker walker;

  /// What Pip knows when it talks (time of day, plays left, motes, name).
  final GroveTalkFacts Function() facts;

  /// Called once for every new line Pip says (for screen reader
  /// announcements).
  ValueChanged<GroveLine>? onSay;

  int _seenRevision = -1;
  int _seenSerial = 0;

  SfxService? get _sfx => JustDi.getOrNull<SfxService>();
  HapticsService? get _haptics => JustDi.getOrNull<HapticsService>();

  /// Runs Pip for [dt] seconds.
  void tick(double dt) {
    walker.advance(dt);
    _sync();
  }

  /// Stops walking, hops and floating things (they pick up on the next
  /// tick).
  set reduceMotion(bool value) => walker.reduceMotion = value;

  /// The hotspot buttons' rectangles in grid units (from the hotspot
  /// layout). Safe to call during layout: it notifies nobody.
  void setBlocked(List<Rect> grid) => walker.blocked = [
    for (final r in grid) GridRect(r.left, r.top, r.width, r.height),
  ];

  /// Whether [grid] (a point in grid units) is on Pip, with [slop] to
  /// spare.
  bool hits(Offset grid, {double slop = 0}) =>
      walker.hits(GridPoint(grid.dx, grid.dy), slop: slop);

  /// A tap on Pip: a hop, a new face and a line (or waking it up).
  void tapPip() {
    final result = walker.tapPip(facts());
    final hop = result == PipTapResult.talk && !walker.reduceMotion;
    _play(hop ? Sfx.hop : Sfx.tap);
    _haptics?.selection();
    _sync();
  }

  /// A tap on the grove away from Pip: Pip walks there (or wakes up).
  /// True when it walks.
  bool tapGround(Offset grid) {
    final dozing = walker.mode == PipMode.doze;
    final walks = walker.tapGround(GridPoint(grid.dx, grid.dy));
    if (dozing) {
      _play(Sfx.tap);
      _haptics?.selection();
    }
    _sync();
    return walks;
  }

  /// One pet (a stroke across Pip, or the screen reader action).
  void pet() {
    final dozing = walker.mode == PipMode.doze;
    walker.pet();
    _play(dozing ? Sfx.tap : Sfx.mote);
    _haptics?.light();
    _sync();
  }

  /// Pip's card opened: company, but nothing to say.
  void touch() {
    walker.touch();
    _sync();
  }

  void _play(Sfx sfx) {
    final service = _sfx;
    if (service != null) unawaited(service.play(sfx));
  }

  void _sync() {
    final bubble = walker.bubble;
    if (bubble != null && bubble.serial != _seenSerial) {
      _seenSerial = bubble.serial;
      onSay?.call(bubble.line);
    }
    if (walker.revision != _seenRevision) {
      _seenRevision = walker.revision;
      notifyListeners();
    }
  }
}
