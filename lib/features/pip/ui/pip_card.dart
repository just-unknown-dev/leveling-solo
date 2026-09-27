import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/leveling/xp_engine.dart';
import '../../../core/settings/app_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/hud_label.dart';
import '../../../shared/widgets/rank_gem.dart';
import '../../rewards/state/rewards_controller.dart';
import '../../settings/settings_screen.dart';
import '../../shop/shop_labels.dart';
import 'pip_avatar.dart';
import 'pip_labels.dart';

/// Opens Pip's card as a bottom sheet.
Future<void> showPipCard(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const PipCard(),
);

/// Pip's card: Pip large with its name (and a Rename button), its form and
/// rank, its growth marks, how far the next form is, what it wears, and the
/// way to the shop.
class PipCard extends StatelessWidget {
  const PipCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = JustDi.getOrNull<AppSettings>();
    final xp = JustDi.getOrNull<XpEngine>();
    final rewards = JustDi.getOrNull<RewardsController>();
    return SignalConsumer(
      signals: [?settings?.pipName, ?xp?.progress, ?rewards?.equipped],
      builder: (context, _) {
        final name = settings?.pipName.value ?? AppSettings.defaultPipName;
        final look = PipLook.forLevel(xp?.progress.value.level ?? 1);
        final worn = rewards?.equipped.value ?? const {};
        return _build(context, name, look, worn);
      },
    );
  }

  Widget _build(
    BuildContext context,
    String name,
    PipLook look,
    Map<AccessorySlot, ShopItemId> worn,
  ) {
    final t = context.tokens;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final items = [
      for (final slot in AccessorySlot.values)
        if (worn[slot] case final item?) shopItemName(l10n, item),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const PipAvatar.me(expression: PipExpression.happy, size: 96),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleLarge,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          IconButton(
                            tooltip: l10n.grovePipRenameTitle(name),
                            onPressed: () => unawaited(_rename(context, name)),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            style: IconButton.styleFrom(
                              foregroundColor: t.mana,
                              minimumSize: const Size.square(44),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      MergeSemantics(
                        child: Row(
                          children: [
                            RankGem(rank: look.rank, size: 32),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                l10n.grovePipCardForm(look.form.label(l10n)),
                                style: text.titleSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.commonLevel(look.level),
                        style: text.bodySmall?.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Marks(look: look),
            const SizedBox(height: 8),
            Text(
              _growthLine(l10n, look, name),
              style: text.bodyMedium?.copyWith(color: t.text2),
            ),
            const SizedBox(height: 16),
            HudLabel(l10n.shopStateWearing),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(
                l10n.grovePipCardWearingNone,
                style: text.bodyMedium?.copyWith(color: t.text2),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final item in items) _Worn(label: item)],
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                unawaited(router.push(Routes.shop));
              },
              icon: const Icon(Icons.storefront_outlined, size: 20),
              label: Text(l10n.groveShop),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonClose),
            ),
          ],
        ),
      ),
    );
  }

  /// How far the next form is; the final form and fully grown say so.
  static String _growthLine(AppLocalizations l10n, PipLook look, String name) {
    if (look.fullyGrown) return l10n.celebrateFullyGrown(name);
    final levels = look.levelsToNextForm;
    final next = look.rank.next;
    if (levels == null || next == null) return l10n.celebrateFinalForm(name);
    final letter = next.letter;
    return switch (PipForm.forRank(next)) {
      PipForm.sprout ||
      PipForm.twoLeaves => l10n.celebrateUntilTwoLeaves(name, levels, letter),
      PipForm.bud => l10n.celebrateUntilBud(name, levels, letter),
      PipForm.bloom => l10n.celebrateUntilBloom(name, levels, letter),
      PipForm.leafCrown => l10n.celebrateUntilLeafCrown(name, levels, letter),
      PipForm.crown => l10n.celebrateUntilCrown(name, levels, letter),
    };
  }

  static Future<void> _rename(BuildContext context, String current) async {
    final settings = JustDi.getOrNull<AppSettings>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(current: current),
    );
    if (name == null || settings == null) return;
    await settings.setPipName(name);
  }
}

/// "7 of 15 growth marks" over a row of small cells, one per mark.
class _Marks extends StatelessWidget {
  const _Marks({required this.look});

  final PipLook look;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final total = PipMark.values.length;
    final earned = look.marks.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.grovePipCardMarks(earned, total),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Wrap(
            spacing: 3,
            runSpacing: 3,
            children: [
              for (var i = 0; i < total; i++)
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i < earned ? t.reward : t.raised,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(
                      color: i < earned
                          ? t.reward.withValues(alpha: 0.6)
                          : t.line,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A worn accessory as a small chip.
class _Worn extends StatelessWidget {
  const _Worn({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.raised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: t.text),
        ),
      ),
    );
  }
}

/// Asks for Pip's new name: trimmed, not empty, at most
/// [SettingsScreen.maxPipName] characters. Pops with the name, or null.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.current});

  final String current;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.current,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.grovePipRenameTitle(widget.current)),
      content: TextField(
        key: const ValueKey('pipCard.name'),
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          LengthLimitingTextInputFormatter(SettingsScreen.maxPipName),
        ],
        decoration: InputDecoration(labelText: l10n.settingsPipName),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _name,
          builder: (context, value, _) => FilledButton(
            onPressed: value.text.trim().isEmpty ? null : _save,
            child: Text(l10n.commonSave),
          ),
        ),
      ],
    );
  }
}
