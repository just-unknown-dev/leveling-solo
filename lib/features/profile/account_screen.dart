import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:just_di/just_di.dart';
import 'package:just_signals/just_signals.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/account/account_service.dart';
import '../../core/data/sync/sync_service.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/game_tile.dart';
import '../../shared/widgets/hud_label.dart';
import '../../shared/widgets/pixel_stars.dart';
import '../auth/app_user.dart';
import '../auth/auth_controller.dart';

/// Account & sync: who is signed in, sync status, sign-in / sign-out and
/// account deletion.
///
/// Also served at `/account/delete` (with [focusDeletion]) as the public
/// account-deletion page Google Play requires.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, this.focusDeletion = false});

  final bool focusDeletion;

  @override
  Widget build(BuildContext context) {
    final auth = JustDi.get<AuthController>();
    final sync = JustDi.get<SyncService>();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          focusDeletion ? l10n.accountDeleteTitle : l10n.accountTitle,
        ),
        flexibleSpace: const PixelStars(child: SizedBox.expand()),
      ),
      body: SignalBuilder<AppUser?>(
        signal: auth.currentUser,
        builder: (context, user, _) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                HudLabel(l10n.accountStatus),
                const SizedBox(height: AppSpacing.sm),
                _IdentityCard(auth: auth, user: user),
                const SizedBox(height: AppSpacing.lg),
                HudLabel(l10n.accountSync),
                const SizedBox(height: AppSpacing.sm),
                _SyncCard(sync: sync),
                const SizedBox(height: AppSpacing.lg),
                if (!auth.hasAccount && auth.cloudAvailable && !focusDeletion)
                  FilledButton.icon(
                    onPressed: () => context.push(Routes.auth),
                    icon: const Icon(Icons.login_rounded),
                    label: Text(l10n.accountSignInOrCreate),
                  ),
                if (auth.hasAccount && !focusDeletion)
                  OutlinedButton.icon(
                    onPressed: () => _confirmSignOut(context),
                    icon: const Icon(Icons.logout_rounded),
                    label: Text(l10n.accountSignOut),
                  ),
                const SizedBox(height: AppSpacing.xl),
                _DeleteSection(auth: auth, emphasised: focusDeletion),
                const SizedBox(height: AppSpacing.xl),
                TextButton.icon(
                  onPressed: () => context.push(Routes.privacy),
                  icon: const Icon(Icons.privacy_tip_outlined),
                  label: Text(l10n.privacyTitle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirmDialog(
      context,
      title: l10n.accountSignOutConfirmTitle,
      body: l10n.accountSignOutConfirmBody,
      confirmLabel: l10n.accountSignOut,
    );
    if (!confirmed) return;
    await JustDi.get<AccountService>().signOut();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.accountSignedOut)));
    }
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.auth, required this.user});

  final AuthController auth;
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final String title;
    final String subtitle;
    if (auth.hasAccount) {
      title = user?.email ?? user?.displayName ?? l10n.accountSignedIn;
      subtitle = l10n.accountBackedUpToAccount;
    } else if (auth.hasCloudSession) {
      title = l10n.accountGuest;
      subtitle = l10n.accountGuestCloudBody;
    } else {
      title = l10n.accountGuestLocalTitle;
      subtitle = l10n.accountGuestLocalBody;
    }
    return GameTile(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          AreaIconTile.icon(
            icon: auth.hasAccount
                ? Icons.verified_user_rounded
                : Icons.person_outline_rounded,
            color: t.mana,
            size: 44,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: text.bodySmall!.copyWith(color: t.text2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.sync});

  final SyncService sync;

  @override
  Widget build(BuildContext context) {
    return SignalBuilder2<SyncState, DateTime?>(
      signal1: sync.state,
      signal2: sync.lastSyncedAt,
      builder: (context, state, lastSynced, _) {
        final l10n = context.l10n;
        final t = context.tokens;
        final (icon, color, label) = switch (state) {
          SyncState.off => (
            Icons.cloud_off_rounded,
            t.muted,
            l10n.accountSyncOff,
          ),
          SyncState.offline => (
            Icons.cloud_queue_rounded,
            t.reward,
            l10n.accountSyncOffline,
          ),
          SyncState.syncing => (
            Icons.sync_rounded,
            t.mana,
            l10n.accountSyncing,
          ),
          SyncState.idle => (
            Icons.cloud_done_rounded,
            t.positive,
            lastSynced == null
                ? l10n.accountUpToDate
                : l10n.accountUpToDateAt(DateFormat.jm().format(lastSynced)),
          ),
          SyncState.error => (
            Icons.cloud_sync_rounded,
            t.danger,
            l10n.accountSyncError,
          ),
        };
        return GameTile(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
          child: Row(
            children: [
              AreaIconTile.icon(icon: icon, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: t.text2),
                ),
              ),
              if (state == SyncState.error || state == SyncState.idle)
                IconButton(
                  tooltip: l10n.accountSyncNow,
                  onPressed: sync.pushAll,
                  icon: const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DeleteSection extends StatelessWidget {
  const _DeleteSection({required this.auth, required this.emphasised});

  final AuthController auth;
  final bool emphasised;

  Future<void> _delete(BuildContext context) async {
    final passwordController = TextEditingController();
    final needsPassword = auth.usesPassword;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(l10n.accountDeleteConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.accountDeleteConfirmBody),
              if (auth.hasAccount && !needsPassword) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.accountDeleteGoogleReauth,
                  style: TextStyle(color: context.tokens.text2),
                ),
              ],
              if (needsPassword) ...[
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.accountConfirmPassword,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.accountDeleteForever),
            ),
          ],
        );
      },
    );
    final password = passwordController.text;
    passwordController.dispose();
    if (confirmed != true) return;

    final ok = await JustDi.get<AccountService>().deleteAccount(
      password: needsPassword ? password : null,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? context.l10n.accountDeleted
              : auth.errorMessage.value ?? context.l10n.accountDeleteFailed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return GameTile(
      state: emphasised ? GameTileState.active : GameTileState.plain,
      accent: t.danger,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.accountDeleteTitle,
            style: text.titleSmall!.copyWith(color: t.danger),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.accountDeleteDescription,
            style: text.bodySmall!.copyWith(color: t.text2),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: t.danger,
              side: BorderSide(color: t.danger.withValues(alpha: 0.6)),
            ),
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete_forever_rounded),
            label: Text(l10n.accountDeleteButton),
          ),
        ],
      ),
    );
  }
}
