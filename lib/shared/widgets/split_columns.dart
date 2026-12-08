import 'package:flutter/widgets.dart';

import '../../app/theme/app_layout.dart';

/// Two columns side by side, top aligned: [start]'s children over each
/// other on the leading side, [end]'s on the trailing side.
///
/// Wide windows use it where a phone stacks the same children in one column.
class SplitColumns extends StatelessWidget {
  const SplitColumns({
    super.key,
    required this.start,
    required this.end,
    this.startFlex = 1,
    this.endFlex = 1,
  });

  final List<Widget> start;
  final List<Widget> end;
  final int startFlex;
  final int endFlex;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: startFlex,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: start,
          ),
        ),
        const SizedBox(width: AppLayout.columnGap),
        Expanded(
          flex: endFlex,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: end,
          ),
        ),
      ],
    );
  }
}

/// [children] in rows of [columns], top aligned, [spacing] apart both ways.
///
/// A row that is not full keeps its cells the same width as the others.
class CardGrid extends StatelessWidget {
  const CardGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.spacing = 8,
    this.columnSpacing = AppLayout.columnGap / 2,
  });

  final List<Widget> children;
  final int columns;

  /// Between rows.
  final double spacing;

  /// Between cells of a row.
  final double columnSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row * columns < children.length; row++) ...[
          if (row > 0) SizedBox(height: spacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) SizedBox(width: columnSpacing),
                Expanded(
                  child: row * columns + column < children.length
                      ? children[row * columns + column]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
