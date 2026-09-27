import 'dart:math' as math;

import 'package:leveling_core/leveling_core.dart' show PipExpression;

/// Everything Pip may say in the grove. The text lives in the ARB files
/// (`grovePip…`); this is plain data so the choice of line is easy to test.
enum GroveLineKind {
  greetMorning,
  greetAfternoon,
  greetEvening,

  /// "Hi, {name}." Only when the user gave their name.
  greetName,

  /// "{count} rewarded plays left. {game}?"
  nudge,

  /// "{count} motes saved so far."
  motes,
  motesNone,

  /// Idle thoughts: fireflies by night, pollen by day.
  idleFireflies,
  idlePollen,
  idleHere,
  idlePond,
  idleTree,

  /// After three pets in a row.
  tickles,

  /// Woken from a doze.
  wake,
}

/// The games Pip suggests, in the grove's order.
enum GroveGame { hop, breathe, firefly, glide, lantern }

/// What Pip knows when it talks. Plain data.
class GroveTalkFacts {
  const GroveTalkFacts({
    required this.hour,
    this.night = true,
    this.playsLeft = 0,
    this.motes = 0,
    this.name,
  });

  /// Local hour of day (0–23).
  final int hour;

  /// The Night theme (fireflies) rather than Day (pollen).
  final bool night;

  /// Rewarded plays unlocked and not used yet today.
  final int playsLeft;

  /// Spendable motes.
  final int motes;

  /// What Pip calls the user; null when they gave no name.
  final String? name;
}

/// One thing Pip says, with the numbers and names it needs.
class GroveLine {
  const GroveLine(this.kind, {this.count = 0, this.game, this.name});

  final GroveLineKind kind;

  /// Plays left ([GroveLineKind.nudge]) or motes ([GroveLineKind.motes]).
  final int count;

  /// The suggested game ([GroveLineKind.nudge]).
  final GroveGame? game;

  /// The user's name ([GroveLineKind.greetName]).
  final String? name;

  /// The face Pip makes saying it.
  PipExpression get expression => switch (kind) {
    GroveLineKind.greetMorning ||
    GroveLineKind.greetAfternoon ||
    GroveLineKind.greetEvening ||
    GroveLineKind.greetName ||
    GroveLineKind.idleHere ||
    GroveLineKind.motes ||
    GroveLineKind.tickles => PipExpression.cheer,
    GroveLineKind.nudge || GroveLineKind.idleTree => PipExpression.thinking,
    GroveLineKind.motesNone ||
    GroveLineKind.idleFireflies ||
    GroveLineKind.idlePollen ||
    GroveLineKind.idlePond => PipExpression.neutral,
    GroveLineKind.wake => PipExpression.happy,
  };

  @override
  bool operator ==(Object other) =>
      other is GroveLine &&
      other.kind == kind &&
      other.count == count &&
      other.game == game &&
      other.name == name;

  @override
  int get hashCode => Object.hash(kind, count, game, name);

  @override
  String toString() =>
      'GroveLine(${kind.name}${count != 0 ? ' $count' : ''}'
      '${game != null ? ' ${game!.name}' : ''})';
}

enum _Topic { greeting, nudge, idle, motes }

/// Chooses what Pip says when tapped: a greeting first, then it rotates
/// through a game suggestion (only while rewarded plays are left), an idle
/// thought, the motes balance and another idle thought. The same line never
/// comes twice in a row. Deterministic for a seed.
class GroveTalk {
  GroveTalk({int seed = 0}) : _rng = math.Random(seed) {
    _game = _rng.nextInt(GroveGame.values.length);
  }

  final math.Random _rng;

  static const List<_Topic> _cycle = [
    _Topic.greeting,
    _Topic.nudge,
    _Topic.idle,
    _Topic.motes,
    _Topic.idle,
  ];

  int _position = 0;
  late int _game;
  bool _namedNext = false;
  final List<GroveLineKind> _idleDeck = [];
  GroveLineKind? _lastIdle;
  GroveLine? _last;

  /// The line Pip said last.
  GroveLine? get last => _last;

  /// The next line for [facts].
  GroveLine next(GroveTalkFacts facts) {
    for (var tries = 0; tries <= _cycle.length; tries++) {
      final topic = _cycle[_position % _cycle.length];
      _position++;
      final line = _line(topic, facts);
      if (line == null || line == _last) continue;
      return _last = line;
    }
    // Unreachable in practice (idle thoughts always differ); keep talking.
    return _last = _line(_Topic.idle, facts)!;
  }

  GroveLine? _line(_Topic topic, GroveTalkFacts facts) {
    switch (topic) {
      case _Topic.greeting:
        final name = facts.name?.trim();
        final named = name != null && name.isNotEmpty;
        final useName = named && _namedNext;
        _namedNext = named && !_namedNext;
        if (useName) return GroveLine(GroveLineKind.greetName, name: name);
        return GroveLine(greetingFor(facts.hour));
      case _Topic.nudge:
        if (facts.playsLeft <= 0) return null;
        final game = GroveGame.values[_game % GroveGame.values.length];
        _game++;
        return GroveLine(
          GroveLineKind.nudge,
          count: facts.playsLeft,
          game: game,
        );
      case _Topic.motes:
        return facts.motes > 0
            ? GroveLine(GroveLineKind.motes, count: facts.motes)
            : const GroveLine(GroveLineKind.motesNone);
      case _Topic.idle:
        return GroveLine(_nextIdle(facts.night));
    }
  }

  GroveLineKind _nextIdle(bool night) {
    final options = [
      if (night) GroveLineKind.idleFireflies else GroveLineKind.idlePollen,
      GroveLineKind.idleHere,
      GroveLineKind.idlePond,
      GroveLineKind.idleTree,
    ];
    _idleDeck.removeWhere((kind) => !options.contains(kind));
    var i = _idleDeck.indexWhere((kind) => kind != _lastIdle);
    if (i < 0) {
      _idleDeck
        ..clear()
        ..addAll(options)
        ..shuffle(_rng);
      i = _idleDeck.indexWhere((kind) => kind != _lastIdle);
    }
    return _lastIdle = _idleDeck.removeAt(i);
  }

  /// The greeting for [hour]: morning from 5, afternoon from 12, evening
  /// from 18 (and through the night), like Today's greeting.
  static GroveLineKind greetingFor(int hour) {
    if (hour >= 5 && hour < 12) return GroveLineKind.greetMorning;
    if (hour >= 12 && hour < 18) return GroveLineKind.greetAfternoon;
    return GroveLineKind.greetEvening;
  }
}
