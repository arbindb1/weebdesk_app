import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/wordle_character.dart';
import '../../domain/wordle_puzzle.dart';

/// Accent block: solved or not, guesses used, and the revealed answer.
class WordleResultHero extends StatelessWidget {
  const WordleResultHero({super.key, required this.board, this.answer});

  final WordleBoard board;
  final WordleCharacter? answer;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final answer = this.answer;

    return Container(
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: t.characterWordle,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                board.won ? Icons.verified_rounded : Icons.cancel_rounded,
                size: 20,
                color: t.ink,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  board.won ? 'SOLVED' : 'OUT OF GUESSES',
                  key: const Key('wordle-result-label'),
                  maxLines: 1,
                  style: text.titleLarge,
                ),
              ),
              Text(
                board.meter,
                key: const Key('wordle-meter'),
                semanticsLabel: board.won
                    ? 'Solved in ${board.guessesUsed} of ${board.maxGuesses}'
                    : 'Not solved in ${board.maxGuesses} guesses',
                style: text.displaySmall!.tabular,
              ),
            ],
          ),
          if (answer != null) ...[
            const SizedBox(height: 8),
            Text('IT WAS', style: text.labelMedium),
            Text(
              answer.name,
              key: const Key('wordle-answer'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.headlineSmall,
            ),
            Text(
              answer.series,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium,
            ),
          ],
        ],
      ),
    );
  }
}
