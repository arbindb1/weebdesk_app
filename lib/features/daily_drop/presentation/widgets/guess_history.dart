import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/daily_drop_round.dart';

/// Past guesses, each with a wrong/skipped icon and label.
class GuessHistory extends StatelessWidget {
  const GuessHistory({super.key, required this.guesses});

  final List<String> guesses;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, guess) in guesses.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${i + 1}',
                    style: text.labelMedium!
                        .copyWith(color: t.inkMuted)
                        .tabular,
                  ),
                ),
                Icon(
                  guess == kSkipGuess
                      ? Icons.skip_next_rounded
                      : Icons.close_rounded,
                  size: 18,
                  color: t.inkMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    guess == kSkipGuess ? 'Skipped' : guess,
                    style: guess == kSkipGuess
                        ? text.bodyMedium!.copyWith(color: t.inkMuted)
                        : text.bodyMedium!.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
