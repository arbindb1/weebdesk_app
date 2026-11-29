import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_error_card.dart';

class ArenaLoadError extends StatelessWidget {
  const ArenaLoadError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ArcadeErrorView(
      message: message,
      accent: context.arcade.arena,
      onRetry: onRetry,
      retryKey: const Key('arena-retry'),
    );
  }
}
