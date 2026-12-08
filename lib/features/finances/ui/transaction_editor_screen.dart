import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/theme/app_layout.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/game/haptics_service.dart';
import '../../../core/game/sfx_service.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_choice_chip.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/game_tile.dart';
import '../../../shared/widgets/readable_list_view.dart';
import '../domain/finance_framework.dart';
import '../state/finances_controller.dart';

/// Add income, an expense, or a transfer into savings / investments.
///
/// The amount comes first (focused on open), then the kind and category,
/// the date (today by default, up to a week back), and an optional,
/// collapsed "Tags & note" section.
class TransactionEditorScreen extends StatefulWidget {
  const TransactionEditorScreen({super.key});

  @override
  State<TransactionEditorScreen> createState() =>
      _TransactionEditorScreenState();
}

class _TransactionEditorScreenState extends State<TransactionEditorScreen> {
  bool _saving = false;
  final FinancesController _controller = JustDi.get<FinancesController>();
  final _formKey = GlobalKey<FormState>();

  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _customTag = TextEditingController();

  TransactionKind _kind = TransactionKind.expense;
  FinanceCategory _category = FinanceCategory.food;
  String? _subcategory;
  final Set<String> _selectedTags = <String>{};
  bool _kindInitialized = false;
  late LocalDate _date = _controller.today;

  String get _currency => _controller.currencyCode.value;

  @override
  void initState() {
    super.initState();
    _applyKind(_kind);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize the kind from the route query (?kind=income|expense|transfer).
    if (!_kindInitialized) {
      _kindInitialized = true;
      final param = GoRouterState.of(context).uri.queryParameters['kind'];
      final kind = TransactionKind.tryParse(param);
      if (kind != null) _applyKind(kind);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _customTag.dispose();
    super.dispose();
  }

  /// Switches the kind and resets the category to the kind's first one, so
  /// an income is never saved under an expense category.
  void _applyKind(TransactionKind kind) {
    _kind = kind;
    final categories = FinanceCategory.forKind(kind);
    if (!categories.contains(_category)) _category = categories.first;
    _syncSelectionForCategory();
  }

  void _selectCategory(FinanceCategory category) => setState(() {
    _category = category;
    _syncSelectionForCategory();
  });

  void _syncSelectionForCategory() {
    final subcategories = _controller.subcategoriesFor(_category);
    if (subcategories.isEmpty) {
      _subcategory = null;
    } else if (_subcategory == null || !subcategories.contains(_subcategory)) {
      _subcategory = subcategories.first;
    }
  }

  void _toggleTag(String tag) => setState(() {
    if (!_selectedTags.remove(tag)) _selectedTags.add(tag);
  });

  void _addCustomTag() {
    final tag = _customTag.text.trim().replaceAll('#', '');
    if (tag.isEmpty) return;
    setState(() {
      _selectedTags.add(tag);
      _customTag.clear();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.toDateTime(),
      firstDate: _controller.earliestLogDate.toDateTime(),
      lastDate: _controller.today.toDateTime(),
      helpText: context.l10n.financeDatePickerHelp(
        FinancesController.maxBackdateDays,
      ),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _date = _controller.clampLogDate(LocalDate.fromDateTime(picked)),
    );
  }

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
    final amount = Money.tryParse(_amount.text, _currency)!;
    final wouldExceedCap =
        _kind == TransactionKind.expense &&
        _controller.wouldExceedCap(_category, amount, on: _date);

    // Soft guard: logging is always allowed, but say when it breaks a cap.
    if (wouldExceedCap) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) =>
            _CapWarningDialog(controller: _controller, category: _category),
      );
      if (proceed != true) return;
    }

    await _controller.addTransaction(
      category: _category,
      amount: amount,
      subcategory: _subcategory ?? '',
      tags: _selectedTags.toList(growable: false),
      note: _note.text.trim(),
      date: _date,
    );
    JustDi.get<HapticsService>().light();
    unawaited(JustDi.get<SfxService>().play(Sfx.questDone));
    if (mounted) context.pop();
  }

  String? _validateAmount(String? value) {
    final l10n = context.l10n;
    final digits = CurrencyUnits.minorDigits(_currency);
    final money = Money.tryParse(value ?? '', _currency);
    if (money == null) {
      return digits == 0
          ? l10n.financeAmountWholeError
          : l10n.financeAmountDecimalsError(digits);
    }
    if (!money.isPositive) return l10n.financeAmountPositiveError;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final categories = FinanceCategory.forKind(_kind);
    final subcategories = _controller.subcategoriesFor(_category);
    final digits = CurrencyUnits.minorDigits(_currency);
    final amountStyle = context.textStyles.statLarge;
    return Scaffold(
      appBar: CustomAppBar(title: l10n.financeAddTransactionTitle),
      body: Form(
        key: _formKey,
        child: ReadableListView(
          maxWidth: AppLayout.form,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _amount,
              autofocus: true,
              style: amountStyle,
              keyboardType: TextInputType.numberWithOptions(
                decimal: digits > 0,
              ),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.financeAmountLabel,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                prefixText: '${_controller.currencySymbol} ',
                prefixStyle: amountStyle.copyWith(color: t.muted),
                hintText: '0',
                hintStyle: amountStyle.copyWith(color: t.muted),
                helperText: _currency,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 18,
                ),
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final kind in TransactionKind.values)
                  AppChoiceChip(
                    label: kind.title,
                    icon: kind.icon,
                    selected: _kind == kind,
                    onSelected: () => setState(() => _applyKind(kind)),
                  ),
              ],
            ),
            if (_kind == TransactionKind.transfer) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.financeTransferExplainer,
                style: Theme.of(context).textTheme.bodySmall!
                    .copyWith(color: t.muted),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FieldLabel(l10n.financeCategoryLabel),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final c in categories)
                  AppChoiceChip(
                    label: c.title,
                    icon: c.icon,
                    selected: _category == c,
                    onSelected: () => _selectCategory(c),
                  ),
              ],
            ),
            if (subcategories.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                key: ValueKey(_category),
                initialValue: _subcategory,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.financeSubcategoryLabel,
                ),
                items: [
                  for (final sub in subcategories)
                    DropdownMenuItem(
                      value: sub,
                      child: Text(sub, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() => _subcategory = value),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FieldLabel(l10n.financeDateLabel),
            const SizedBox(height: AppSpacing.sm),
            _DatePicker(
              date: _date,
              today: _controller.today,
              onSelected: (date) => setState(() => _date = date),
              onPickEarlier: _pickDate,
            ),
            const SizedBox(height: AppSpacing.lg),
            _TagsAndNote(
              popularTags: _controller.popularTagsFor(_category),
              selectedTags: _selectedTags,
              customTag: _customTag,
              note: _note,
              onToggleTag: _toggleTag,
              onAddCustomTag: _addCustomTag,
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(switch (_kind) {
                TransactionKind.income => l10n.financeAddIncome,
                TransactionKind.expense => l10n.financeAddExpense,
                TransactionKind.transfer => l10n.financeAddSavings,
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today, yesterday, or an earlier day of the last week (date picker).
class _DatePicker extends StatelessWidget {
  const _DatePicker({
    required this.date,
    required this.today,
    required this.onSelected,
    required this.onPickEarlier,
  });

  final LocalDate date;
  final LocalDate today;
  final ValueChanged<LocalDate> onSelected;
  final VoidCallback onPickEarlier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final yesterday = today.addDays(-1);
    final earlier = date.isBefore(yesterday);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppChoiceChip(
          label: l10n.commonToday,
          selected: date == today,
          onSelected: () => onSelected(today),
        ),
        AppChoiceChip(
          label: l10n.commonYesterday,
          selected: date == yesterday,
          onSelected: () => onSelected(yesterday),
        ),
        AppChoiceChip(
          label: earlier
              ? DateFormat.MMMEd().format(date.toDateTime())
              : l10n.financeDateEarlier,
          icon: Icons.calendar_today_rounded,
          selected: earlier,
          onSelected: onPickEarlier,
        ),
      ],
    );
  }
}

/// The optional extras in a tile, collapsed by default: tags and a note.
class _TagsAndNote extends StatelessWidget {
  const _TagsAndNote({
    required this.popularTags,
    required this.selectedTags,
    required this.customTag,
    required this.note,
    required this.onToggleTag,
    required this.onAddCustomTag,
  });

  final List<String> popularTags;
  final Set<String> selectedTags;
  final TextEditingController customTag;
  final TextEditingController note;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onAddCustomTag;

  // Rebuilt as the note changes, so the collapsed summary stays current.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: note,
    builder: (context, _) => _tile(context),
  );

  Widget _tile(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    // Custom tags (not in the suggestions) are shown as removable chips.
    final customTags = [
      for (final tag in selectedTags)
        if (!popularTags.contains(tag)) tag,
    ];
    final summary = [
      for (final tag in selectedTags) '#$tag',
      if (note.text.trim().isNotEmpty) note.text.trim(),
    ].join(' · ');
    return GameTile(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 8, 0),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: t.text2,
          collapsedIconColor: t.text2,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          childrenPadding: const EdgeInsetsDirectional.only(
            end: 6,
            bottom: AppSpacing.md,
          ),
          title: Text(
            l10n.financeTagsAndNote,
            style: text.labelLarge!.copyWith(color: t.text2),
          ),
          subtitle: summary.isEmpty
              ? null
              : Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall!.copyWith(color: t.muted),
                ),
          children: [
            if (popularTags.isNotEmpty) ...[
              FieldLabel(l10n.financePopularTags),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final tag in popularTags)
                    AppChoiceChip(
                      label: tag,
                      selected: selectedTags.contains(tag),
                      onSelected: () => onToggleTag(tag),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: customTag,
                    maxLength: 24,
                    decoration: InputDecoration(
                      labelText: l10n.financeCustomTagLabel,
                      hintText: l10n.financeCustomTagHint,
                      counterText: '',
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => onAddCustomTag(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: onAddCustomTag,
                  child: Text(l10n.commonAdd),
                ),
              ],
            ),
            if (customTags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final tag in customTags)
                    InputChip(
                      label: Text(tag),
                      onDeleted: () => onToggleTag(tag),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: note,
              decoration: InputDecoration(
                labelText: l10n.financeNoteLabel,
                hintText: l10n.financeNoteHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logging is always allowed; this says when an expense breaks its cap.
class _CapWarningDialog extends StatelessWidget {
  const _CapWarningDialog({required this.controller, required this.category});

  final FinancesController controller;
  final FinanceCategory category;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final cap = controller.capFor(category);
    return AlertDialog(
      icon: Icon(Icons.info_outline_rounded, color: t.reward),
      title: Text(l10n.financeCapReachedTitle),
      content: Text(
        l10n.financeCapReachedBody(
          category.title,
          cap == null ? '—' : controller.format(cap, compact: true),
          controller.financeLevel.value,
        ),
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: t.text2),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.financeCapReview),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.financeCapLogAnyway),
        ),
      ],
    );
  }
}
