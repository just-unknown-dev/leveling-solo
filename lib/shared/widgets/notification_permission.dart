import 'package:flutter/material.dart';
import 'package:just_di/just_di.dart';

import '../../core/services/notification_service.dart';
import '../../l10n/l10n.dart';

/// Makes sure reminders can be shown, explaining why before the system
/// prompt appears. Returns whether notifications are allowed.
///
/// Call it when the user sets a reminder, never at startup (Play policy and
/// Android 13+ best practice).
Future<bool> ensureNotificationPermission(BuildContext context) async {
  final notifications = JustDi.get<NotificationService>();
  if (!notifications.isSupported) return false;
  if (await notifications.areEnabled()) return true;
  if (!context.mounted) return false;

  final allow = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return AlertDialog(
        icon: const Icon(Icons.notifications_active_rounded),
        title: Text(l10n.notifyAllowRemindersTitle),
        content: Text(l10n.notifyAllowRemindersBody(l10n.appTitle)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonAllow),
          ),
        ],
      );
    },
  );
  if (allow != true) return false;

  final granted = await notifications.requestPermission();
  if (!granted && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.notifyPermissionDenied)),
    );
  }
  return granted;
}
