import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';
import 'package:leveling_core/leveling_core.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/settings/app_settings.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/form_widgets.dart';
import '../../shared/widgets/game_tile.dart';
import '../../shared/widgets/hud_label.dart';
import '../../shared/widgets/pixel_stars.dart';
import '../pip/ui/character_portrait.dart';
import '../profile/link_tile.dart';

/// App preferences: theme, sound and haptics, the companion, and links to
/// account and privacy. Everything is stored through [AppSettings].
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.soundSupported = !kIsWeb});

  /// Whether sound effects can play here (not on the web yet).
  final bool soundSupported;

  /// Longest companion name accepted.
  static const int maxPipName = 20;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final AppSettings _settings = JustDi.get<AppSettings>();
  late final TextEditingController _name = TextEditingController(
    text: _settings.pipName.value,
  );
  final FocusNode _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(_onNameFocus);
  }

  @override
  void dispose() {
    _nameFocus
      ..removeListener(_onNameFocus)
      ..dispose();
    _name.dispose();
    super.dispose();
  }

  void _onNameFocus() {
    if (!_nameFocus.hasFocus) unawaited(_saveName(announce: false));
  }

  /// Stores the typed name (blank restores the default).
  Future<void> _saveName({required bool announce}) async {
    final typed = _name.text.trim();
    if (typed == _settings.pipName.value) return;
    await _settings.setPipName(typed);
    if (!mounted) return;
    final saved = _settings.pipName.value;
    if (_name.text != saved) _name.text = saved;
    if (announce) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.settingsPipNameSaved(saved))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        flexibleSpace: const PixelStars(child: SizedBox.expand()),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _Section(
                label: l10n.settingsAppearance,
                child: GameTile(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _ThemePicker(settings: _settings),
                ),
              ),
              _Section(
                label: l10n.settingsFeedback,
                child: GameTile(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: _FeedbackSwitches(
                    settings: _settings,
                    soundSupported: widget.soundSupported,
                  ),
                ),
              ),
              _Section(
                label: l10n.settingsCompanion,
                child: GameTile(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            _CompanionPortrait(settings: _settings),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(child: _nameField(context)),
                          ],
                        ),
                      ),
                      _CompanionSwitch(settings: _settings),
                    ],
                  ),
                ),
              ),
              _Section(
                label: l10n.settingsAccountSection,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LinkTile(
                      icon: Icons.manage_accounts_rounded,
                      title: l10n.accountTitle,
                      onTap: () => context.push(Routes.account),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LinkTile(
                      icon: Icons.privacy_tip_outlined,
                      title: l10n.privacyTitle,
                      onTap: () => context.push(Routes.privacy),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The companion's name; saved on submit and when focus leaves.
  Widget _nameField(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      key: const ValueKey('settings.pipName'),
      controller: _name,
      focusNode: _nameFocus,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      inputFormatters: [
        LengthLimitingTextInputFormatter(SettingsScreen.maxPipName),
      ],
      decoration: InputDecoration(
        labelText: l10n.settingsPipName,
        helperText: l10n.settingsPipNameHelper,
        helperMaxLines: 2,
      ),
      onSubmitted: (_) => _saveName(announce: true),
    );
  }
}

/// A HUD label over a group of settings.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: HudLabel(label)),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l10n.settingsTheme),
        const SizedBox(height: AppSpacing.sm),
        SignalBuilder<AppThemeMode>(
          signal: settings.themeMode,
          builder: (context, mode, _) => SegmentedButton<AppThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                label: Text(l10n.settingsThemeSystem),
              ),
              ButtonSegment(
                value: AppThemeMode.night,
                label: Text(l10n.settingsThemeNight),
              ),
              ButtonSegment(
                value: AppThemeMode.day,
                label: Text(l10n.settingsThemeDay),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (selection) =>
                settings.setThemeMode(selection.first),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.settingsThemeHint,
          style: Theme.of(
            context,
          ).textTheme.bodySmall!.copyWith(color: t.muted),
        ),
      ],
    );
  }
}

class _FeedbackSwitches extends StatelessWidget {
  const _FeedbackSwitches({
    required this.settings,
    required this.soundSupported,
  });

  final AppSettings settings;
  final bool soundSupported;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        SignalBuilder<bool>(
          signal: settings.sound,
          builder: (context, on, _) => SwitchListTile(
            key: const ValueKey('settings.sound'),
            title: Text(l10n.settingsSound),
            subtitle: Text(
              soundSupported
                  ? l10n.settingsSoundHint
                  : l10n.settingsSoundWebNote,
            ),
            value: soundSupported && on,
            onChanged: soundSupported ? settings.setSound : null,
          ),
        ),
        Divider(height: 1, color: context.tokens.line),
        SignalBuilder<bool>(
          signal: settings.haptics,
          builder: (context, on, _) => SwitchListTile(
            key: const ValueKey('settings.haptics'),
            title: Text(l10n.settingsHaptics),
            subtitle: Text(l10n.settingsHapticsHint),
            value: on,
            onChanged: settings.setHaptics,
          ),
        ),
      ],
    );
  }
}

/// The player's Pip in its portrait box: awake while the companion is shown,
/// asleep and dimmed while it is hidden. Decorative (the switch says it).
class _CompanionPortrait extends StatelessWidget {
  const _CompanionPortrait({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return SignalBuilder<bool>(
      signal: settings.companion,
      builder: (context, on, _) => ExcludeSemantics(
        child: Opacity(
          opacity: on ? 1 : 0.55,
          child: CharacterPortrait(
            size: 72,
            expression: on ? PipExpression.happy : PipExpression.sleepy,
          ),
        ),
      ),
    );
  }
}

class _CompanionSwitch extends StatelessWidget {
  const _CompanionSwitch({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([settings.companion, settings.pipName]),
      builder: (context, _) {
        final on = settings.companion.value;
        final name = settings.pipName.value;
        return SwitchListTile(
          key: const ValueKey('settings.companion'),
          title: Text(l10n.settingsCompanionShow(name)),
          subtitle: Text(l10n.settingsCompanionHint(name)),
          value: on,
          onChanged: settings.setCompanion,
        );
      },
    );
  }
}
