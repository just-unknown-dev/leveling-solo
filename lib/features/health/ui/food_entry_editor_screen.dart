import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/food_entry.dart';
import '../domain/food_library.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';

enum _FoodInputMode { library, manual }

/// Add a food entry either by picking from the curated [FoodLibrary] or by
/// typing custom macros.
class FoodEntryEditorScreen extends StatefulWidget {
  const FoodEntryEditorScreen({super.key});

  @override
  State<FoodEntryEditorScreen> createState() => _FoodEntryEditorScreenState();
}

class _FoodEntryEditorScreenState extends State<FoodEntryEditorScreen> {
  final HealthController _controller = JustDi.get<HealthController>();
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _search = TextEditingController();

  _FoodInputMode _mode = _FoodInputMode.library;
  MealType _meal = MealType.breakfast;
  FoodRegion? _region;
  String? _selectedName;

  @override
  void dispose() {
    _name.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    _search.dispose();
    super.dispose();
  }

  void _selectItem(FoodItem item) {
    setState(() {
      _selectedName = item.name;
      _name.text = item.name;
      _calories.text = item.calories.toString();
      _protein.text = item.protein.toString();
      _carbs.text = item.carbs.toString();
      _fat.text = item.fat.toString();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final entry = FoodEntry(
      name: _name.text.trim(),
      calories: int.tryParse(_calories.text.trim()) ?? 0,
      protein: int.tryParse(_protein.text.trim()) ?? 0,
      carbs: int.tryParse(_carbs.text.trim()) ?? 0,
      fat: int.tryParse(_fat.text.trim()) ?? 0,
      mealType: _meal,
    );
    await _controller.addFood(entry);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add food')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            96,
          ),
          children: [
            SegmentedButton<_FoodInputMode>(
              segments: const [
                ButtonSegment(
                  value: _FoodInputMode.library,
                  label: Text('From library'),
                  icon: Icon(Icons.menu_book_rounded),
                ),
                ButtonSegment(
                  value: _FoodInputMode.manual,
                  label: Text('Manual'),
                  icon: Icon(Icons.edit_rounded),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_mode == _FoodInputMode.library) ..._libraryInputs(),
            if (_mode == _FoodInputMode.manual) ..._manualInputs(),
            const SizedBox(height: AppSpacing.lg),
            const _Label('Meal'),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final m in MealType.values)
                  ChoiceChip(
                    label: Text(m.title),
                    avatar: Icon(m.icon, size: 16),
                    selected: _meal == m,
                    onSelected: (_) => setState(() => _meal = m),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: _save, child: const Text('Add to log')),
          ],
        ),
      ),
    );
  }

  List<Widget> _libraryInputs() {
    final results = FoodLibrary.search(
      _search.text,
    ).where((f) => _region == null || f.region == _region).toList();
    return [
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          labelText: 'Search foods',
          prefixIcon: Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: _region == null,
            onSelected: (_) => setState(() => _region = null),
          ),
          for (final r in FoodRegion.values)
            ChoiceChip(
              label: Text(r.title),
              selected: _region == r,
              onSelected: (_) => setState(() => _region = r),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      if (results.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Text(
            'No matches. Switch to Manual to add a custom item.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      for (final item in results)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: GlassCard(
            onTap: () => _selectItem(item),
            borderColor: _selectedName == item.name
                ? AppColors.health.withValues(alpha: 0.6)
                : null,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.calories} kcal · ${item.protein}g protein · ${item.serving}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_selectedName == item.name)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.health,
                  ),
              ],
            ),
          ),
        ),
      // Hidden field to surface validation when nothing is selected.
      Offstage(
        child: TextFormField(
          controller: _name,
          validator: (_) => _name.text.trim().isEmpty
              ? 'Pick a food or use Manual entry'
              : null,
        ),
      ),
    ];
  }

  List<Widget> _manualInputs() {
    return [
      TextFormField(
        controller: _name,
        decoration: const InputDecoration(
          labelText: 'Food name',
          hintText: 'e.g. Grilled chicken bowl',
        ),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Give it a name' : null,
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: [
          Expanded(
            child: _NumberField(controller: _calories, label: 'Calories'),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _NumberField(controller: _protein, label: 'Protein (g)'),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: [
          Expanded(
            child: _NumberField(controller: _carbs, label: 'Carbs (g)'),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _NumberField(controller: _fat, label: 'Fat (g)'),
          ),
        ],
      ),
    ];
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({required this.controller, required this.label});
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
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
