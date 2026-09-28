import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/hud_label.dart';
import '../../domain/food/food_model.dart';
import '../../state/plate_draft.dart';
import 'food_format.dart';
import 'food_widgets.dart';

/// Opens the amount sheet for [item] (a library or custom food): pick a size
/// or measure, step the amount or type the grams, and see the values live.
///
/// [mode] sets the buttons ([purpose] plan drops "Log just this");
/// [canEditFood] adds an edit button for a food the user created. Returns
/// what was chosen, or null when dismissed.
Future<FoodSheetResult?> showFoodAmountSheet(
  BuildContext context, {
  required PlateItem item,
  required FoodSheetMode mode,
  bool canEditFood = false,
  FoodPurpose purpose = FoodPurpose.log,
}) {
  assert(item.food != null, 'quick items use the quick add sheet');
  return showFoodSheet<FoodSheetResult>(
    context,
    builder: (_) => FoodAmountSheet(
      item: item,
      mode: mode,
      canEditFood: canEditFood,
      purpose: purpose,
    ),
  );
}

class FoodAmountSheet extends StatefulWidget {
  const FoodAmountSheet({
    super.key,
    required this.item,
    required this.mode,
    this.canEditFood = false,
    this.purpose = FoodPurpose.log,
  });

  /// The starting food and amount.
  final PlateItem item;
  final FoodSheetMode mode;
  final bool canEditFood;
  final FoodPurpose purpose;

  @override
  State<FoodAmountSheet> createState() => _FoodAmountSheetState();
}

class _FoodAmountSheetState extends State<FoodAmountSheet> {
  late final FoodDef _food = widget.item.food!;
  late FoodUnit _unit = widget.item.unit;
  late double _qty = FoodAmounts.clamp(widget.item.unit, widget.item.qty);
  late final TextEditingController _grams = TextEditingController(
    text: _gramsText,
  );

  /// The grams field holds an amount (not empty or zero).
  bool _valid = true;

  FoodUnit get _base => baseUnitOf(_food);
  bool get _liquid => isLiquid(_food);

  PlateItem get _item => PlateItem.of(_food, unit: _unit, qty: _qty);

  String get _gramsText => '${(_unit.grams * _qty).round()}';

  List<FoodUnit> get _sizes => [
    for (final u in _food.units)
      if (u.kind.isSize) u,
  ];

  List<FoodUnit> get _measures => [
    for (final u in _food.units)
      if (!u.kind.isSize && !u.kind.isWeight) u,
  ];

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  void _pickUnit(FoodUnit unit) {
    if (unit == _unit && _valid) return;
    setState(() {
      final double qty;
      if (unit.kind.isWeight) {
        // Keep the weight: "1 medium (80 g)" becomes "80 g".
        qty = _valid ? (_unit.grams * _qty).roundToDouble() : 100;
      } else if (_unit.kind.isWeight || !_valid) {
        qty = 1;
      } else {
        // Keep the count: "1½ medium" becomes "1½ large".
        qty = _qty;
      }
      _unit = unit;
      _qty = FoodAmounts.clamp(unit, qty);
      _valid = true;
      _grams.text = _gramsText;
    });
  }

  void _step({required bool up}) {
    setState(() {
      _qty = up
          ? FoodAmounts.stepUp(_unit, _qty)
          : FoodAmounts.stepDown(_unit, _qty);
      _valid = true;
      _grams.text = _gramsText;
    });
  }

  /// Typing a weight measures the food in grams (or ml) from then on.
  void _typedGrams(String text) {
    final value = double.tryParse(text.trim());
    setState(() {
      if (value == null || value <= 0) {
        _valid = false;
        return;
      }
      _valid = true;
      _unit = _base;
      _qty = FoodAmounts.clamp(_base, value);
      if (_qty != value) {
        _grams
          ..text = _gramsText
          ..selection = TextSelection.collapsed(offset: _gramsText.length);
      }
    });
  }

  void _done(FoodSheetAction action) {
    Navigator.of(context).pop(
      FoodSheetResult(action, action == FoodSheetAction.remove ? null : _item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final sizes = _sizes;
    final measures = _measures;
    final baseChip = HealthChoiceChip(
      label: _liquid ? l10n.foodMlChip : l10n.foodGramsChip,
      selected: _unit.kind.isWeight,
      onSelected: () => _pickUnit(_base),
    );
    final adding = widget.mode == FoodSheetMode.add;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HudLabel(l10n.foodShelf(_food), color: healthNumberColor(t)),
                  const SizedBox(height: AppSpacing.xs),
                  FoodName(
                    name: _food.name,
                    food: _food,
                    maxLines: null,
                    dotSize: 14,
                    style: text.headlineSmall!.copyWith(color: t.text),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.foodPer100(_food),
                    style: text.bodySmall!.copyWith(color: t.text2),
                  ),
                ],
              ),
            ),
            if (widget.canEditFood) ...[
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                tooltip: l10n.foodEditFood,
                onPressed: () => _done(FoodSheetAction.editFood),
                style: IconButton.styleFrom(minimumSize: const Size.square(44)),
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
            ],
          ],
        ),
        if (sizes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _ChipGroup(
            label: l10n.foodSize,
            children: [
              for (final u in sizes) _unitChip(u),
              if (measures.isEmpty) baseChip,
            ],
          ),
        ],
        if (measures.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _ChipGroup(
            label: l10n.foodMeasure,
            children: [for (final u in measures) _unitChip(u), baseChip],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _amountRow(context),
        const SizedBox(height: AppSpacing.lg),
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.raised,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BigKcal(
                    kcal: _valid ? _item.nutrients.kcal : 0,
                    caption: l10n.foodKcalUnit,
                  ),
                  const SizedBox(height: 10),
                  NutrientGrid(
                    nutrients: _valid ? _item.nutrients : Nutrients.zero,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FoodSheetButtons(
          mode: widget.mode,
          purpose: widget.purpose,
          onPrimary: _valid
              ? () => _done(
                  adding ? FoodSheetAction.addToPlate : FoodSheetAction.save,
                )
              : null,
          onSecondary: adding
              ? (_valid ? () => _done(FoodSheetAction.logNow) : null)
              : () => _done(FoodSheetAction.remove),
        ),
      ],
    );
  }

  Widget _unitChip(FoodUnit unit) {
    final l10n = context.l10n;
    return HealthChoiceChip(
      label: l10n.foodUnitName(unit.kind),
      detail: l10n.foodWeight(unit.grams, liquid: _liquid),
      selected: _unit.kind == unit.kind,
      onSelected: () => _pickUnit(unit),
    );
  }

  /// The stepper, the unit word and the grams field.
  Widget _amountRow(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final weight = _unit.kind.isWeight;
    final step = weight
        ? l10n.foodAmountOf(_unit.kind, FoodAmounts.weightStep)
        : l10n.foodAmountOf(_unit.kind, FoodAmounts.countStep);
    final shown = weight ? _qty.roundToDouble() : _qty;

    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.raised,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: t.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                tooltip: l10n.healthStepDown(step),
                onPressed: FoodAmounts.canStepDown(_unit, _qty)
                    ? () => _step(up: false)
                    : null,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48),
                child: Text(
                  _valid ? l10n.foodQty(shown, _unit.kind) : '–',
                  textAlign: TextAlign.center,
                  style: context.textStyles.stat.copyWith(
                    fontSize: 22,
                    color: t.text,
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                tooltip: l10n.healthStepUp(step),
                onPressed: FoodAmounts.canStepUp(_unit, _qty)
                    ? () => _step(up: true)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.foodUnitWord(_unit.kind, _qty),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(fontSize: 14, color: t.text2),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 88,
          child: Semantics(
            label: l10n.foodTotalWeight,
            child: TextField(
              controller: _grams,
              onChanged: _typedGrams,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.end,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(
                  math.max(4, '${FoodAmounts.max(_base).round()}'.length),
                ),
              ],
              style: context.textStyles.stat.copyWith(
                fontSize: 16,
                color: t.text,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                suffixText: _liquid ? l10n.foodUnitMl : l10n.foodUnitGram,
                suffixStyle: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: t.muted),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: t.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: t.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: t.areaHealth, width: 1.5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small label over a wrap of chips.
class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge!.copyWith(
            fontSize: 13,
            color: context.tokens.text2,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: children,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        foregroundColor: t.text,
        disabledForegroundColor: t.muted.withValues(alpha: 0.5),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}
