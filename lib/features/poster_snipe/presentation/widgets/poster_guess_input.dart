import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Status line, title field, and Skip / Guess.
class PosterGuessInput extends StatelessWidget {
  const PosterGuessInput({
    super.key,
    required this.controller,
    required this.enabled,
    required this.submitting,
    required this.status,
    required this.onChanged,
    required this.onGuess,
    required this.onSkip,
    this.error,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool submitting;
  final String status;
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onGuess;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final accent = t.posterSnipe;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (error != null) ...[
              Icon(Icons.error_outline, size: 16, color: t.ink),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                error ?? status,
                key: Key(error == null ? 'poster-status' : 'poster-error'),
                style: text.labelSmall!.tabular,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('poster-guess-input'),
          controller: controller,
          enabled: !submitting,
          textInputAction: TextInputAction.send,
          textCapitalization: TextCapitalization.words,
          maxLength: 120,
          onChanged: onChanged,
          onSubmitted: enabled ? (_) => onGuess() : null,
          decoration: const InputDecoration(
            hintText: 'Anime title',
            counterText: '',
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ArcadeButton(
                key: const Key('poster-skip-button'),
                label: 'Skip',
                icon: Icons.skip_next_rounded,
                accent: accent,
                variant: ArcadeButtonVariant.outline,
                onPressed: enabled ? onSkip : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ArcadeButton(
                key: const Key('poster-guess-button'),
                label: 'Guess',
                icon: Icons.check_rounded,
                accent: accent,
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
