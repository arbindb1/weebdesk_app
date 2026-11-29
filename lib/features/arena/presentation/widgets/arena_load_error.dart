import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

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
    final t = context.arcade;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(t.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.arcadeText.bodyMedium,
            ),
            const SizedBox(height: 16),
            ArcadeButton(
              key: const Key('arena-retry'),
              label: 'Retry',
              icon: Icons.refresh_rounded,
              accent: t.arena,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
