import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/app/theme/app_theme.dart';
import 'package:leveling_solo/app/theme/app_tokens.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const minimum = 4.5;

  for (final (name, t) in [
    ('Night', AppTokens.night),
    ('Day', AppTokens.day),
  ]) {
    group('$name contrast', () {
      final backgrounds = {
        'bg': t.bg,
        'surface': t.surface,
        'raised': t.raised,
      };
      final texts = {
        'text': t.text,
        'text2': t.text2,
        'muted': t.muted,
        'mana': t.mana,
        'reward': t.reward,
        'danger': t.danger,
        'positive': t.positive,
        'areaHabits': t.areaHabits,
        'areaHealth': t.areaHealth,
        'areaMoney': t.areaMoney,
        'areaQuests': t.areaQuests,
        for (final rank in PlayerRank.values)
          'gem ${rank.letter} letter': t.gem(rank).letter,
      };

      for (final text in texts.entries) {
        for (final background in backgrounds.entries) {
          test('${text.key} on ${background.key}', () {
            expect(
              contrast(text.value, background.value),
              greaterThanOrEqualTo(minimum),
            );
          });
        }
      }

      test('navigation labels on the bar', () {
        expect(contrast(t.mana, t.navBar), greaterThanOrEqualTo(minimum));
        expect(contrast(t.muted, t.navBar), greaterThanOrEqualTo(minimum));
      });

      test('onMana on mana', () {
        expect(contrast(t.onMana, t.mana), greaterThanOrEqualTo(minimum));
      });

      test('onError on danger (destructive buttons)', () {
        final scheme = AppTheme.fromTokens(t).colorScheme;
        expect(
          contrast(scheme.onError, scheme.error),
          greaterThanOrEqualTo(minimum),
        );
      });
    });
  }
}
