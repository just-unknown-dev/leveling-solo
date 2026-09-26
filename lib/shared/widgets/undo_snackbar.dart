import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Shows [message] with an Undo action for five seconds, replacing any
/// snack bar already on screen.
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required Future<void> Function() onUndo,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 5),
        // Snack bars with an action stay up by default; this one times out.
        persist: false,
        action: SnackBarAction(
          label: context.l10n.undoAction,
          onPressed: () => unawaited(onUndo()),
        ),
      ),
    );
}
