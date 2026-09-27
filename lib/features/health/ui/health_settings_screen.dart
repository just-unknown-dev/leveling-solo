import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../state/health_controller.dart';
import 'widgets/health_widgets.dart';

/// Set the daily calorie, protein and fibre targets used by the nutrition
/// panel.
class HealthSettingsScreen extends StatefulWidget {
  const HealthSettingsScreen({super.key});

  @override
  State<HealthSettingsScreen> createState() => _HealthSettingsScreenState();
}

class _HealthSettingsScreenState extends State<HealthSettingsScreen> {
  static const int _minCalories = 1200;
  static const int _maxCalories = 4000;
  static const int _calorieStep = 50;
  static const int _minProtein = 40;
  static const int _maxProtein = 250;
  static const int _proteinStep = 5;
  static const int _minFiber = 10;
  static const int _maxFiber = 60;
  static const int _fiberStep = 1;

  final HealthController _controller = JustDi.get<HealthController>();

  late int _calories = _controller.calorieTarget.value.clamp(
    _minCalories,
    _maxCalories,
  );
  late int _protein = _controller.proteinTarget.value.clamp(
    _minProtein,
    _maxProtein,
  );
  late int _fiber = _controller.fiberTarget.value.clamp(_minFiber, _maxFiber);

  Future<void> _save() async {
    await _controller.setTargets(
      calories: _calories,
      protein: _protein,
      fiber: _fiber,
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthDailyTargets)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                TargetStepper(
                  label: l10n.healthDailyCalories,
                  value: _calories,
                  min: _minCalories,
                  max: _maxCalories,
                  step: _calorieStep,
                  format: l10n.commonKcal,
                  color: t.areaHealth,
                  glyph: PixelGlyph.heart,
                  onChanged: (v) => setState(() => _calories = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                TargetStepper(
                  label: l10n.healthDailyProtein,
                  value: _protein,
                  min: _minProtein,
                  max: _maxProtein,
                  step: _proteinStep,
                  format: l10n.commonGrams,
                  glyph: PixelGlyph.bolt,
                  onChanged: (v) => setState(() => _protein = v),
                ),
                const SizedBox(height: AppSpacing.xl),
                TargetStepper(
                  label: l10n.healthDailyFibre,
                  value: _fiber,
                  min: _minFiber,
                  max: _maxFiber,
                  step: _fiberStep,
                  format: l10n.commonGrams,
                  color: t.areaHealth,
                  glyph: PixelGlyph.leaf,
                  onChanged: (v) => setState(() => _fiber = v),
                ),
              ],
            ),
          ),
          HealthBottomBar(
            child: FilledButton(
              onPressed: _save,
              child: Text(l10n.healthSaveTargets),
            ),
          ),
        ],
      ),
    );
  }
}
