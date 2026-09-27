import '../../../l10n/l10n.dart';
import 'grove_talk.dart';

/// The name of [game], as on its hotspot.
String groveGameName(AppLocalizations l10n, GroveGame game) => switch (game) {
  GroveGame.hop => l10n.groveHop,
  GroveGame.breathe => l10n.groveBreathe,
  GroveGame.firefly => l10n.fireflyTitle,
  GroveGame.glide => l10n.glideTitle,
  GroveGame.lantern => l10n.lanternTitle,
};

/// What Pip says for [line].
String groveLineText(AppLocalizations l10n, GroveLine line) =>
    switch (line.kind) {
      GroveLineKind.greetMorning => l10n.grovePipGreetMorning,
      GroveLineKind.greetAfternoon => l10n.grovePipGreetAfternoon,
      GroveLineKind.greetEvening => l10n.grovePipGreetEvening,
      GroveLineKind.greetName => l10n.grovePipGreetName(line.name ?? ''),
      GroveLineKind.nudge => l10n.grovePipNudge(
        line.count,
        groveGameName(l10n, line.game ?? GroveGame.hop),
      ),
      GroveLineKind.motes => l10n.grovePipMotes(line.count),
      GroveLineKind.motesNone => l10n.grovePipMotesNone,
      GroveLineKind.idleFireflies => l10n.grovePipIdleFireflies,
      GroveLineKind.idlePollen => l10n.grovePipIdlePollen,
      GroveLineKind.idleHere => l10n.grovePipIdleHere,
      GroveLineKind.idlePond => l10n.grovePipIdlePond,
      GroveLineKind.idleTree => l10n.grovePipIdleTree,
      GroveLineKind.tickles => l10n.grovePipTickles,
      GroveLineKind.wake => l10n.grovePipWake,
    };
