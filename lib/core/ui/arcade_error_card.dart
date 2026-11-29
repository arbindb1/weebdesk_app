import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_button.dart';
import 'arcade_tile.dart';

/// White outlined card: coral icon bubble, "OOPS!" title, message, retry.
class ArcadeErrorCard extends StatelessWidget {
  const ArcadeErrorCard({
    super.key,
    required this.message,
    required this.accent,
    this.onRetry,
    this.retryKey,
    this.title = 'Oops!',
    this.icon = Icons.cloud_off_rounded,
  });

  final String message;

  /// Retry button fill.
  final Color accent;
  final VoidCallback? onRetry;
  final Key? retryKey;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ArcadeTile(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: t.redFlag.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: t.ink, width: t.borderWidth),
              ),
              child: Icon(icon, size: 34, color: t.ink),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title.toUpperCase(),
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: text.bodyLarge),
          if (onRetry != null) ...[
            const SizedBox(height: 20),
            ArcadeButton(
              key: retryKey,
              label: 'Retry',
              icon: Icons.refresh_rounded,
              accent: accent,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

/// [ArcadeErrorCard] centered in the remaining space, scrollable when short.
class ArcadeErrorView extends StatelessWidget {
  const ArcadeErrorView({
    super.key,
    required this.message,
    required this.accent,
    required this.onRetry,
    this.retryKey,
  });

  final String message;
  final Color accent;
  final VoidCallback onRetry;
  final Key? retryKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(context.arcade.gutter),
        child: ArcadeErrorCard(
          message: message,
          accent: accent,
          onRetry: onRetry,
          retryKey: retryKey,
        ),
      ),
    );
  }
}
