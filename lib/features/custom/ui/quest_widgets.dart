import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';

/// Segmented HUD progress: one block per step, the first [done] filled.
///
/// With no steps it shows a single empty track.
class QuestSegments extends StatelessWidget {
  const QuestSegments({
    super.key,
    required this.total,
    required this.done,
    this.color,
    this.height = 5,
    this.semanticsLabel,
  });

  final int total;
  final int done;

  /// Fill colour; defaults to the Quests area colour.
  final Color? color;
  final double height;

  /// What the segments measure, for screen readers.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fill = color ?? t.areaQuests;
    final count = math.max(total, 1);
    final radius = BorderRadius.circular(2);
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) SizedBox(width: count > 10 ? 2 : 3),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i < done ? fill : t.line,
                      borderRadius: radius,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
