import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/auth/presentation/auth_gate.dart';
import '../../../core/network/api_error.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_sheet.dart';

/// Runs a Community write behind the auth gate, reporting failures in a
/// snackbar. Returns true when [action] succeeded.
Future<bool> runCommunityWrite(
  BuildContext context,
  WidgetRef ref, {
  required String signInMessage,
  required Future<void> Function() action,
}) async {
  final authed = await ensureAuthenticated(
    context,
    ref,
    message: signInMessage,
  );
  if (!authed || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error))));
    return false;
  }
}

Future<bool> confirmDelete(BuildContext context, String what) async {
  final confirmed = await showArcadeSheet<bool>(
    context,
    Builder(
      builder: (context) {
        final accent = context.arcade.tierList;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'DELETE THIS ${what.toUpperCase()}?',
              style: context.arcadeText.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('This cannot be undone.'),
            const SizedBox(height: 16),
            ArcadeButton(
              key: const Key('confirm-delete-button'),
              label: 'Delete',
              icon: Icons.delete_outline,
              accent: accent,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 12),
            ArcadeButton(
              label: 'Keep it',
              accent: accent,
              variant: ArcadeButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        );
      },
    ),
  );
  return confirmed ?? false;
}
