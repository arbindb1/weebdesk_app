import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Retryable "no image" state. Never names the anime.
class PosterLoadError extends StatelessWidget {
  const PosterLoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 200,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.broken_image_rounded, size: 48, color: t.ink),
                const SizedBox(height: 8),
                Text(
                  'Poster did not load',
                  textAlign: TextAlign.center,
                  style: context.arcadeText.titleMedium,
                ),
                const SizedBox(height: 12),
                ArcadeButton(
                  key: const Key('poster-image-retry'),
                  label: 'Retry',
                  icon: Icons.refresh_rounded,
                  accent: t.posterSnipe,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
