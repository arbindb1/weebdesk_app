import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/auth_controller.dart';
import 'auth_bottom_sheet.dart';

/// Gates a post/vote/comment action behind sign-in. Returns true once the
/// caller is authenticated, prompting with [AuthBottomSheet] if needed.
Future<bool> ensureAuthenticated(
  BuildContext context,
  WidgetRef ref, {
  String? message,
}) async {
  if (ref.read(authControllerProvider).isAuthenticated) return true;

  final signedIn = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AuthBottomSheet(message: message),
  );
  return signedIn ?? false;
}
