import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../../app/theme/app_layout.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/area_buttons.dart';
import '../../../../shared/widgets/form_widgets.dart';
import '../../../../shared/widgets/readable_list_view.dart';
import '../../../../shared/widgets/undo_snackbar.dart';
import '../../data/user_foods_repository.dart';
import '../../domain/food/food_model.dart';
import '../../state/health_controller.dart';
import '../widgets/health_widgets.dart';
import 'food_format.dart';

/// Create or edit a food of the user's own: its name, values per 100 g and,
/// optionally, the weight of one piece (which becomes its usual measure).
///
/// Pops with the saved [FoodDef], so the caller can go on to log it.
class CustomFoodEditorScreen extends StatefulWidget {
  const CustomFoodEditorScreen({super.key, this.existing, this.initialName});

  /// The food being edited; null to create one.
  final FoodDef? existing;

  /// A name to start from (what was searched for).
  final String? initialName;

  @override
  State<CustomFoodEditorScreen> createState() => _CustomFoodEditorScreenState();
}

class _CustomFoodEditorScreenState extends State<CustomFoodEditorScreen> {
  final HealthController _health = JustDi.get<HealthController>();
  final _form = GlobalKey<FormState>();

  late final FoodDef? _food = widget.existing;
  late final TextEditingController _name = TextEditingController(
    text: _food?.name ?? widget.initialName?.trim() ?? '',
  );
  late final TextEditingController _kcal = _value((n) => n.kcal);
  late final TextEditingController _protein = _value((n) => n.protein);
  late final TextEditingController _carbs = _value((n) => n.carbs);
  late final TextEditingController _fat = _value((n) => n.fat);
  late final TextEditingController _fiber = _value((n) => n.fiber);
  late final TextEditingController _piece = TextEditingController(
    text: switch (_food?.unit(FoodUnitKind.piece)) {
      final piece? => _plain(piece.grams),
      null => '',
    },
  );

  bool _saving = false;

  TextEditingController _value(double Function(Nutrients n) of) {
    final food = _food;
    return TextEditingController(
      text: food == null ? '' : _plain(of(food.per100)),
    );
  }

  /// A stored number as typed: "12", "2.5".
  static String _plain(double value) {
    final rounded = (value * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? '${rounded.round()}'
        : '$rounded';
  }

  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    for (final c in [_name, _kcal, _protein, _carbs, _fat, _fiber, _piece]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final piece = _parse(_piece.text);
      // Measures other than pieces (none from this editor) are kept.
      final units = [
        for (final u in _food?.units ?? const <FoodUnit>[])
          if (!u.kind.isWeight && u.kind != FoodUnitKind.piece) u,
        if (piece != null && piece > 0) FoodUnit(FoodUnitKind.piece, piece),
      ];
      final hasPiece = piece != null && piece > 0;
      final saved = await _health.saveCustomFood(
        id: _food?.id,
        name: _name.text.trim(),
        per100: Nutrients(
          kcal: _parse(_kcal.text) ?? 0,
          protein: _parse(_protein.text) ?? 0,
          carbs: _parse(_carbs.text) ?? 0,
          fat: _parse(_fat.text) ?? 0,
          fiber: _parse(_fiber.text) ?? 0,
        ),
        units: units,
        defaultUnit: hasPiece ? FoodUnitKind.piece : FoodUnitKind.gram,
        defaultQty: hasPiece ? 1 : 100,
      );
      if (mounted) context.pop(saved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final food = _food;
    if (food == null) return;
    await _health.deleteCustomFood(food.id);
    if (!mounted) return;
    showUndoSnackBar(
      context,
      message: context.l10n.foodDeleted(food.name),
      onUndo: () => _health.restoreCustomFood(food.id),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final small = Theme.of(context).textTheme.bodySmall!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_food == null ? l10n.foodCreateFood : l10n.foodEditFood),
        actions: [
          if (_food != null)
            IconButton(
              tooltip: l10n.commonDelete,
              onPressed: _delete,
              style: IconButton.styleFrom(minimumSize: const Size.square(44)),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Form(
        key: _form,
        child: Column(
          children: [
            Expanded(
              child: ReadableListView(
                maxWidth: AppLayout.form,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                children: [
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        UserFoodsRepository.maxNameLength,
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.healthFoodName,
                      hintText: l10n.healthFoodNameHint,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.healthFoodNameRequired
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FieldLabel(l10n.foodEditorPer100),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.foodEditorPer100Hint,
                    style: small.copyWith(color: t.muted),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _NumberField(
                    controller: _kcal,
                    label: l10n.foodKcalLabel,
                    max: UserFoodsRepository.maxKcalPer100,
                    required: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _pair(
                    _NumberField(
                      controller: _protein,
                      label: l10n.healthProteinGrams,
                      max: UserFoodsRepository.maxMacroPer100,
                    ),
                    _NumberField(
                      controller: _carbs,
                      label: l10n.healthCarbsGrams,
                      max: UserFoodsRepository.maxMacroPer100,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _pair(
                    _NumberField(
                      controller: _fat,
                      label: l10n.healthFatGrams,
                      max: UserFoodsRepository.maxMacroPer100,
                    ),
                    _NumberField(
                      controller: _fiber,
                      label: l10n.foodFibreGrams,
                      max: UserFoodsRepository.maxMacroPer100,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _NumberField(
                    controller: _piece,
                    label: l10n.foodPieceWeight,
                    max: UserFoodsRepository.maxUnitGrams,
                    suffix: l10n.foodUnitGram,
                    helper: l10n.foodPieceWeightHelp,
                  ),
                ],
              ),
            ),
            HealthBottomBar(
              child: FilledButton(
                style: AreaButtons.filled(context, t.areaHealth),
                onPressed: _saving ? null : _save,
                child: Text(l10n.foodSaveFood),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pair(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: b),
    ],
  );
}

/// A number field accepting decimals ("2.5" or "2,5") up to [max].
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.max,
    this.required = false,
    this.suffix,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final double max;
  final bool required;
  final String? suffix;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        LengthLimitingTextInputFormatter(7),
      ],
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helper,
        helperMaxLines: 2,
      ),
      validator: (v) {
        final text = v?.trim() ?? '';
        if (text.isEmpty) return required ? l10n.foodKcalRequired : null;
        final value = _CustomFoodEditorScreenState._parse(text);
        if (value == null) return l10n.foodEnterNumber;
        if (value > max) return l10n.foodValueTooHigh(l10n.foodCount(max));
        return null;
      },
    );
  }
}
