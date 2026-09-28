import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../data/health_repository.dart';
import '../../domain/food/food_model.dart';
import 'food_format.dart';
import 'food_widgets.dart';

/// Opens the quick add sheet: a name and typed-in values, no library food.
/// [item] (a quick item) fills the fields when changing one; [purpose] plan
/// drops "Log just this".
Future<FoodSheetResult?> showQuickAddSheet(
  BuildContext context, {
  PlateItem? item,
  FoodSheetMode mode = FoodSheetMode.add,
  FoodPurpose purpose = FoodPurpose.log,
}) => showFoodSheet<FoodSheetResult>(
  context,
  builder: (_) => QuickAddSheet(item: item, mode: mode, purpose: purpose),
);

class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({
    super.key,
    this.item,
    required this.mode,
    this.purpose = FoodPurpose.log,
  });

  final PlateItem? item;
  final FoodSheetMode mode;
  final FoodPurpose purpose;

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  static const int _maxKcal = 9999;
  static const int _maxGrams = 999;

  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.item?.name ?? '',
  );
  late final TextEditingController _kcal = _field((n) => n.kcal);
  late final TextEditingController _protein = _field((n) => n.protein);
  late final TextEditingController _fiber = _field((n) => n.fiber);
  late final TextEditingController _carbs = _field((n) => n.carbs);
  late final TextEditingController _fat = _field((n) => n.fat);

  TextEditingController _field(double Function(Nutrients n) of) {
    final item = widget.item;
    return TextEditingController(
      text: item == null ? '' : '${of(item.nutrients).round()}',
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _kcal, _protein, _fiber, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  double _read(TextEditingController c) =>
      (int.tryParse(c.text.trim()) ?? 0).toDouble();

  void _done(FoodSheetAction action) {
    if (action != FoodSheetAction.remove && !_form.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      FoodSheetResult(
        action,
        action == FoodSheetAction.remove
            ? null
            : PlateItem.quick(
                name: _name.text.trim(),
                nutrients: Nutrients(
                  kcal: _read(_kcal),
                  protein: _read(_protein),
                  carbs: _read(_carbs),
                  fat: _read(_fat),
                  fiber: _read(_fiber),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final adding = widget.mode == FoodSheetMode.add;

    Widget number(
      TextEditingController controller,
      String label, {
      int max = _maxGrams,
      bool required = false,
    }) => TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter('$max'.length),
      ],
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final value = int.tryParse(v?.trim() ?? '');
        if (value == null) return required ? l10n.foodKcalRequired : null;
        return value > max ? l10n.foodValueTooHigh(l10n.foodCount(max)) : null;
      },
    );

    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: b),
      ],
    );

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.foodQuickAdd,
            style: text.headlineSmall!.copyWith(color: t.text),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.foodQuickAddBody,
            style: text.bodySmall!.copyWith(color: t.text2),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              LengthLimitingTextInputFormatter(HealthRepository.maxNameLength),
            ],
            decoration: InputDecoration(
              labelText: l10n.healthFoodName,
              hintText: l10n.healthFoodNameHint,
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.healthFoodNameRequired
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          number(_kcal, l10n.foodKcalLabel, max: _maxKcal, required: true),
          const SizedBox(height: AppSpacing.md),
          pair(
            number(_protein, l10n.healthProteinGrams),
            number(_fiber, l10n.foodFibreGrams),
          ),
          const SizedBox(height: AppSpacing.md),
          pair(
            number(_carbs, l10n.healthCarbsGrams),
            number(_fat, l10n.healthFatGrams),
          ),
          const SizedBox(height: AppSpacing.xl),
          FoodSheetButtons(
            mode: widget.mode,
            purpose: widget.purpose,
            onPrimary: () => _done(
              adding ? FoodSheetAction.addToPlate : FoodSheetAction.save,
            ),
            onSecondary: () =>
                _done(adding ? FoodSheetAction.logNow : FoodSheetAction.remove),
          ),
        ],
      ),
    );
  }
}
