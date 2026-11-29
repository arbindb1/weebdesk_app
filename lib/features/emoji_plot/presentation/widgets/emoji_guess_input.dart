import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Status line, title field, and Guess.
class EmojiGuessInput extends StatelessWidget {
  const EmojiGuessInput({
    super.key,
    required this.controller,
    required this.submitting,
    required this.status,
    required this.onChanged,
    required this.onGuess,
    this.error,
  });

  final TextEditingController controller;
  final bool submitting;
  final String status;
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onGuess;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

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
                key: Key(error == null ? 'emoji-status' : 'emoji-error'),
                style: context.arcadeText.labelSmall!.tabular,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('emoji-guess-input'),
          controller: controller,
          enabled: !submitting,
          textInputAction: TextInputAction.send,
          textCapitalization: TextCapitalization.words,
          maxLength: 120,
          onChanged: onChanged,
          onSubmitted: (_) => onGuess(),
          decoration: const InputDecoration(
            hintText: 'Search anime title',
            counterText: '',
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        ArcadeButton(
          key: const Key('emoji-guess-button'),
          label: 'Guess',
          icon: Icons.check_rounded,
          accent: t.emojiPlot,
          loading: submitting,
          onPressed: submitting ? null : onGuess,
        ),
      ],
    );
  }
}
