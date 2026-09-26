import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/form_widgets.dart';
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
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthDailyTargets)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          TargetSlider(
            label: l10n.healthDailyCalories,
            value: _calories.toDouble(),
            min: 1200,
            max: 4000,
            step: 50,
            format: (v) => l10n.commonKcal(v.round()),
            color: AppColors.health,
            onChanged: (v) => setState(() => _calories = v.round()),
          ),
          const SizedBox(height: AppSpacing.xl),
          TargetSlider(
            label: l10n.healthDailyProtein,
            value: _protein.toDouble(),
            min: 40,
            max: 250,
            step: 5,
            format: (v) => l10n.commonGrams(v.round()),
            color: AppColors.secondary,
            onChanged: (v) => setState(() => _protein = v.round()),
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(onPressed: _save, child: Text(l10n.healthSaveTargets)),
        ],
      ),
    );
  }
}
