import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Title field with Guess and Skip. [enabled] false while sending or before
/// the current clip has loaded.
class GuessInput extends StatelessWidget {
  const GuessInput({
    super.key,
    required this.controller,
    required this.enabled,
    required this.submitting,
    required this.status,
    required this.onGuess,
    required this.onSkip,
    this.error,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool submitting;

  /// e.g. "4 tries left · wrong unlocks 2s clip".
  final String status;
  final String? error;
  final VoidCallback onGuess;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error != null) ...[
          Row(
            children: [
              Icon(Icons.error_outline, size: 16, color: t.paper),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  error!,
                  key: const Key('guess-error'),
                  style: text.bodySmall!.copyWith(color: t.paper),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Text(
          status,
          style: text.labelSmall!.tabular,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('guess-input'),
          controller: controller,
          enabled: !submitting,
          textInputAction: TextInputAction.send,
          textCapitalization: TextCapitalization.words,
          maxLength: 120,
          onSubmitted: enabled ? (_) => onGuess() : null,
          decoration: const InputDecoration(
            hintText: 'Anime title',
            counterText: '',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ArcadeButton(
                key: const Key('skip-button'),
                label: 'Skip',
                icon: Icons.skip_next_rounded,
                accent: t.dailyDrop,
                variant: ArcadeButtonVariant.outline,
                onPressed: enabled ? onSkip : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ArcadeButton(
                key: const Key('guess-button'),
                label: 'Guess',
                icon: Icons.check_rounded,
                accent: t.dailyDrop,
                loading: submitting,
                onPressed: enabled ? onGuess : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
