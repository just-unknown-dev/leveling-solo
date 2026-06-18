import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../state/health_controller.dart';

/// Set the daily calorie and protein targets used by the nutrition rings.
class HealthSettingsScreen extends StatefulWidget {
  const HealthSettingsScreen({super.key});

  @override
  State<HealthSettingsScreen> createState() => _HealthSettingsScreenState();
}

class _HealthSettingsScreenState extends State<HealthSettingsScreen> {
  final HealthController _controller = JustDi.get<HealthController>();

  late int _calories = _controller.calorieTarget.value;
  late int _protein = _controller.proteinTarget.value;

  Future<void> _save() async {
    await _controller.setTargets(calories: _calories, protein: _protein);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily targets')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _TargetSlider(
            label: 'Daily calories',
            value: _calories,
            min: 1200,
            max: 4000,
            step: 50,
            unit: 'kcal',
            color: AppColors.health,
            onChanged: (v) => setState(() => _calories = v),
          ),
          const SizedBox(height: AppSpacing.xl),
          _TargetSlider(
            label: 'Daily protein',
            value: _protein,
            min: 40,
            max: 250,
            step: 5,
            unit: 'g',
            color: AppColors.secondary,
            onChanged: (v) => setState(() => _protein = v),
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(onPressed: _save, child: const Text('Save targets')),
        ],
      ),
    );
  }
}

class _TargetSlider extends StatelessWidget {
  const _TargetSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.unit,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final String unit;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$value $unit',
              style: TextStyle(color: color, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        Slider(
          value: value.toDouble().clamp(min.toDouble(), max.toDouble()),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: ((max - min) / step).round(),
          label: '$value $unit',
          activeColor: color,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}
