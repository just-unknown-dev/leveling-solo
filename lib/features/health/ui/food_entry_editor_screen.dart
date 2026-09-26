import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/pixel_art.dart';
import '../data/food_entry.dart';
import '../domain/food_library.dart';
import '../domain/health_framework.dart';
import '../state/health_controller.dart';
import 'widgets/health_widgets.dart';

enum _FoodInputMode { library, manual }

/// Add a food entry by picking a recent food or one from the curated
/// [FoodLibrary], or by typing custom macros.
///
/// The meal, the portion and the Add button sit in a bar that stays on
/// screen while the list scrolls.
class FoodEntryEditorScreen extends StatefulWidget {
  const FoodEntryEditorScreen({super.key});

  @override
  State<FoodEntryEditorScreen> createState() => _FoodEntryEditorScreenState();
}

class _FoodEntryEditorScreenState extends State<FoodEntryEditorScreen> {
  bool _saving = false;
  final HealthController _controller = JustDi.get<HealthController>();
  final _formKey = GlobalKey<FormState>();
  final _libraryPickKey = GlobalKey<FormFieldState<String>>();

  final _name = TextEditingController();
  final _calories = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  final _search = TextEditingController();

  _FoodInputMode _mode = _FoodInputMode.library;
  MealType _meal = MealType.forTime(JustDi.get<Clock>().now());
  FoodPortion _portion = FoodPortion.one;
  FoodRegion? _region;

  /// The picked row: `recent:<name>` or `library:<name>`.
  String? _selectedKey;
  List<FoodEntry> _recent = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadRecent());
  }

  Future<void> _loadRecent() async {
    final recent = await _controller.recentFoods();
    if (mounted) setState(() => _recent = recent);
  }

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

  bool get _isLibrary => _mode == _FoodInputMode.library;

  void _pick({
    required String key,
    required String name,
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
  }) {
    setState(() {
      _selectedKey = key;
      _name.text = name;
      _calories.text = '$calories';
      _protein.text = '$protein';
      _carbs.text = '$carbs';
      _fat.text = '$fat';
    });
    // Clear a previous "pick a food" error once a food is chosen.
    if (_libraryPickKey.currentState?.hasError ?? false) {
      _libraryPickKey.currentState!.validate();
    }
  }

  void _pickItem(FoodItem item) => _pick(
    key: 'library:${item.name}',
    name: item.name,
    calories: item.calories,
    protein: item.protein,
    carbs: item.carbs,
    fat: item.fat,
  );

  void _pickRecent(FoodEntry entry) => _pick(
    key: 'recent:${entry.name}',
    name: entry.name,
    calories: entry.calories,
    protein: entry.protein,
    carbs: entry.carbs,
    fat: entry.fat,
  );

  /// The portion applied on save: library picks can be scaled, manual
  /// entries are logged as typed.
  FoodPortion get _effectivePortion => _isLibrary ? _portion : FoodPortion.one;

  int _read(TextEditingController field) =>
      _effectivePortion.apply(int.tryParse(field.text.trim()) ?? 0);

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _submit();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await _controller.addFood(
      name: _name.text.trim(),
      calories: _read(_calories),
      protein: _read(_protein),
      carbs: _read(_carbs),
      fat: _read(_fat),
      mealType: _meal,
    );
    JustDi.get<HapticsService>().light();
    unawaited(JustDi.get<SfxService>().play(Sfx.questDone));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthAddFood)),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                children: [
                  SegmentedButton<_FoodInputMode>(
                    segments: [
                      ButtonSegment(
                        value: _FoodInputMode.library,
                        label: Text(l10n.healthFoodFromLibrary),
                        icon: const Icon(Icons.menu_book_rounded),
                      ),
                      ButtonSegment(
                        value: _FoodInputMode.manual,
                        label: Text(l10n.healthFoodManual),
                        icon: const Icon(Icons.edit_rounded),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) => setState(() => _mode = s.first),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_isLibrary) ..._libraryInputs(context),
                  if (!_isLibrary) ..._manualInputs(context),
                ],
              ),
            ),
            _bottomBar(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _libraryInputs(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final language = Localizations.localeOf(context).languageCode;
    final query = _search.text.trim().toLowerCase();
    final results = FoodLibrary.browse(
      query: query,
      region: _region,
      languageCode: language,
    );
    final recent = _region != null
        ? const <FoodEntry>[]
        : _recent.where((e) => e.name.toLowerCase().contains(query)).toList();
    final summaryStyle = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(color: t.text2);

    return [
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: l10n.healthSearchFoods,
          prefixIcon: const Icon(Icons.search_rounded),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _ChipRow(
        children: [
          AppChoiceChip(
            label: l10n.healthRegionAll,
            selected: _region == null,
            onSelected: () => setState(() => _region = null),
          ),
          for (final r in FoodLibrary.regionOrder(language))
            AppChoiceChip(
              label: r.title,
              selected: _region == r,
              onSelected: () => setState(() => _region = r),
            ),
        ],
      ),
      if (recent.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        HudLabel(l10n.healthRecentFoods, color: t.areaHealth),
        const SizedBox(height: AppSpacing.sm),
        TileList(
          children: [
            for (final entry in recent)
              _FoodRow(
                key: ValueKey('recent:${entry.name}'),
                title: entry.name,
                subtitle: Text(
                  l10n.healthFoodEntrySummary(entry.calories, entry.protein),
                  style: summaryStyle,
                ),
                selected: _selectedKey == 'recent:${entry.name}',
                onTap: () => _pickRecent(entry),
              ),
          ],
        ),
      ],
      const SizedBox(height: AppSpacing.lg),
      HudLabel(l10n.healthFoodLibrary, color: t.areaHealth),
      const SizedBox(height: AppSpacing.sm),
      if (results.isEmpty)
        MutedHint(l10n.healthFoodNoMatches)
      else
        TileList(
          children: [
            for (final item in results)
              _FoodRow(
                key: ValueKey('library:${item.name}'),
                title: item.name,
                subtitle: Text(
                  l10n.healthFoodItemSummary(
                    item.calories,
                    item.protein,
                    item.serving,
                  ),
                  style: summaryStyle,
                ),
                selected: _selectedKey == 'library:${item.name}',
                onTap: () => _pickItem(item),
              ),
          ],
        ),
    ];
  }

  List<Widget> _manualInputs(BuildContext context) {
    final l10n = context.l10n;
    return [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.healthFoodName,
          hintText: l10n.healthFoodNameHint,
        ),
        validator: (v) => (v == null || v.trim().isEmpty)
            ? l10n.healthFoodNameRequired
            : null,
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: [
          Expanded(
            child: _NumberField(
              controller: _calories,
              label: l10n.healthCalories,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _NumberField(
              controller: _protein,
              label: l10n.healthProteinGrams,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      Row(
        children: [
          Expanded(
            child: _NumberField(
              controller: _carbs,
              label: l10n.healthCarbsGrams,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: _NumberField(controller: _fat, label: l10n.healthFatGrams),
          ),
        ],
      ),
    ];
  }

  /// Meal, portion and the Add button. While the keyboard is up only the
  /// button stays, so the list keeps room to scroll.
  Widget _bottomBar(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final text = Theme.of(context).textTheme;

    return HealthBottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!keyboardOpen) ...[
            _ChipRow(
              children: [
                for (final m in MealType.values)
                  AppChoiceChip(
                    label: m.title,
                    icon: m.icon,
                    selected: _meal == m,
                    onSelected: () => setState(() => _meal = m),
                  ),
              ],
            ),
            if (_isLibrary) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Text(
                    l10n.healthPortion,
                    style: text.labelLarge!.copyWith(color: t.text2),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _ChipRow(
                      children: [
                        for (final p in FoodPortion.values)
                          AppChoiceChip(
                            label: p.label,
                            selected: _portion == p,
                            onSelected: () => setState(() => _portion = p),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
          if (_isLibrary)
            FormField<String>(
              key: _libraryPickKey,
              validator: (_) => _name.text.trim().isEmpty
                  ? l10n.healthFoodPickRequired
                  : null,
              builder: (field) => _PickStatus(
                error: field.errorText,
                name: _selectedKey == null ? null : _name.text.trim(),
                summary: _selectedKey == null
                    ? null
                    : l10n.healthFoodEntrySummary(
                        _read(_calories),
                        _read(_protein),
                      ),
              ),
            ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.healthAddToLog),
          ),
        ],
      ),
    );
  }
}

/// Above the Add button: the "pick a food" error, or what will be logged
/// (the picked food scaled to the portion) after a pixel tick.
class _PickStatus extends StatelessWidget {
  const _PickStatus({this.error, this.name, this.summary});

  final String? error;
  final String? name;
  final String? summary;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final small = Theme.of(context).textTheme.bodySmall!;
    final Widget? content;
    if (error != null) {
      content = Text(error!, style: small.copyWith(color: t.danger));
    } else if (name != null && summary != null) {
      content = Row(
        children: [
          PixelIcon(PixelGlyph.tick, color: t.areaHealth, size: 16),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: name,
                    style: TextStyle(
                      color: t.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(text: '   '),
                  TextSpan(text: summary),
                ],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: small.copyWith(color: t.text2),
            ),
          ),
        ],
      );
    } else {
      content = null;
    }
    if (content == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: content,
    );
  }
}

/// A horizontally scrolling row of chips.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A pickable food in the recent or library list: a tile, lifted with a
/// health-coloured edge and tick once picked.
class _FoodRow extends StatelessWidget {
  const _FoodRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final Widget subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      selected: selected,
      button: true,
      child: GameTile(
        state: selected ? GameTileState.active : GameTileState.plain,
        accent: t.areaHealth,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: AppSpacing.sm,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: t.text,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    subtitle,
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.check_circle_rounded, color: t.areaHealth),
              ],
            ],
          ),
        ),
      ),
    );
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
