import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../l10n/l10n.dart';
import 'xp_bar.dart';

/// A small bold label above a form field or control.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelLarge!.copyWith(color: context.tokens.text2),
    );
  }
}

/// Quiet helper text, e.g. for an empty list.
class MutedHint extends StatelessWidget {
  const MutedHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: context.tokens.muted),
      ),
    );
  }
}

/// A labelled progress bar with a right-aligned "[value] / [target]".
class LabeledProgressBar extends StatelessWidget {
  const LabeledProgressBar({
    super.key,
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
    this.target,
  });

  final String label;
  final String value;
  final String? target;
  final double fraction;

  /// The bar's fill colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: FieldLabel(label)),
            const SizedBox(width: AppSpacing.sm),
            // Long amounts at large text sizes shrink instead of overflowing.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  target == null
                      ? value
                      : context.l10n.sharedValueOfTarget(value, target!),
                  style: context.textStyles.stat.copyWith(fontSize: 13),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        XpBar(
          fraction: fraction,
          height: 8,
          color: color,
          semanticsLabel: label,
        ),
      ],
    );
  }
}

/// A slider for a numeric target, snapping to [step], with the formatted
/// value shown next to its label.
class TargetSlider extends StatelessWidget {
  const TargetSlider({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.step,
    required this.format,
    required this.color,
    required this.onChanged,
    this.min = 0,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final String Function(double value) format;

  /// The slider's active colour.
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(min, max).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: FieldLabel(label)),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(format(clamped), style: context.textStyles.stat),
              ),
            ),
          ],
        ),
        Slider(
          value: clamped,
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          label: format(clamped),
          activeColor: color,
          onChanged: (v) => onChanged(min + ((v - min) / step).round() * step),
        ),
      ],
    );
  }
}
