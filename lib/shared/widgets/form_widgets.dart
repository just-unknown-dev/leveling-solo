import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';

/// A small bold label above a form field or control.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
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
      child: Text(text, style: const TextStyle(color: AppColors.textMuted)),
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
            Text(
              target == null
                  ? value
                  : context.l10n.sharedValueOfTarget(value, target!),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 9,
            backgroundColor: AppColors.surfaceHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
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
            Text(
              format(clamped),
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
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
