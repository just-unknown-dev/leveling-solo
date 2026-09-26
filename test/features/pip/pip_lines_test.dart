import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_core/leveling_core.dart';
import 'package:leveling_solo/features/pip/pip_lines.dart';
import 'package:leveling_solo/l10n/l10n.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  PipLine line({
    int hour = 10,
    int done = 1,
    int total = 4,
    bool hasHabits = true,
    int habitsDue = 2,
    int streakLeft = 0,
    bool missed = false,
    bool mealOpen = false,
    int xpToNext = 150,
    int xpForLevel = 300,
    int? levelsToNextForm = 5,
  }) => PipLines.today(
    PipTodayFacts(
      hour: hour,
      questsDone: done,
      questsTotal: total,
      hasHabits: hasHabits,
      habitsDue: habitsDue,
      streakHabitsLeft: streakLeft,
      missedYesterday: missed,
      mealOpen: mealOpen,
      xpToNextLevel: xpToNext,
      xpForLevel: xpForLevel,
      nextLevel: 4,
      levelsToNextForm: levelsToNextForm,
    ),
    l10n,
  );

  test('all done wins, with a happy Pip', () {
    final all = line(done: 4, total: 4, streakLeft: 2, hour: 20);
    expect(all.text, 'All done for today. Nice work.');
    expect(all.expression, PipExpression.happy);
  });

  test('open streaks get a gentle evening nudge', () {
    expect(
      line(streakLeft: 2, hour: 19).text,
      '2 more habits today keep their streaks going.',
    );
    expect(
      line(streakLeft: 1, hour: 23).text,
      'One more habit today keeps its streak going.',
    );
    // Not in the morning.
    expect(line(streakLeft: 2).text, isNot(contains('streak')));
  });

  test('late at night, the rest can wait', () {
    final late = line(hour: 23);
    expect(late.text, "It's late. Whatever's left can wait for tomorrow.");
    expect(late.expression, PipExpression.sleepy);
  });

  test('a single miss is forgiven', () {
    expect(line(missed: true).text, startsWith('Missed yesterday?'));
  });

  test('an unlogged meal is suggested in the afternoon only', () {
    expect(line(mealOpen: true, hour: 15).expression, PipExpression.thinking);
    expect(line(mealOpen: true, hour: 15).text, contains('No meal logged'));
    expect(line(mealOpen: true).text, isNot(contains('meal')));
  });

  test('close to a level, then evolution soon', () {
    expect(line(xpToNext: 40).text, "40 XP to level 4. You're close.");
    expect(line(levelsToNextForm: 2).text, '2 levels until my next form.');
    expect(
      line(levelsToNextForm: 1).text,
      'One more level until my next form.',
    );
  });

  test('rest days and new users', () {
    expect(line(habitsDue: 0).text, 'No habits due today. Rest counts too.');
    final fresh = line(done: 0, total: 2, hasHabits: false, habitsDue: 0);
    expect(fresh.text, "Start with one small thing. I'll keep track.");
    expect(fresh.expression, PipExpression.thinking);
  });

  test('otherwise, how many are left', () {
    expect(line().text, '3 daily quests left. Small steps count.');
    expect(line(done: 3).text, 'One daily quest left. Small steps count.');
  });

  test('lines never scold', () {
    const words = ['fail', 'lazy', 'should have', 'broke', 'lost'];
    for (final hour in [8, 15, 19, 23]) {
      for (final missed in [true, false]) {
        final text = line(hour: hour, missed: missed, streakLeft: 1).text;
        for (final word in words) {
          expect(text.toLowerCase(), isNot(contains(word)));
        }
      }
    }
  });
}
