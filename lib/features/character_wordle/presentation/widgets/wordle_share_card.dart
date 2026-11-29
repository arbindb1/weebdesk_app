import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/wordle_puzzle.dart';
import 'guess_row.dart';
import 'wordle_board_view.dart';

/// 9:16 spoiler-free result: colored tiles only, no names or values. Pure;
/// wrap in a [ShareCardFrame] for preview or export.
class WordleShareCard extends StatelessWidget {
  const WordleShareCard({
    super.key,
    required this.board,
    required this.puzzleNumber,
    required this.dateKey,
    required this.streak,
  });

  final WordleBoard board;
  final int puzzleNumber;
  final String dateKey;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final number = puzzleNumber > 0 ? '#$puzzleNumber' : dateKey;

    return Padding(
      key: const Key('wordle-share-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('CHARACTER WORDLE', style: text.displayMedium),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text(number, style: text.labelMedium!.tabular)),
              _MeterPill(board: board),
            ],
          ),
          const SizedBox(height: 16),
          AttributeHeaderRow(style: text.labelSmall!.copyWith(fontSize: 10)),
          const SizedBox(height: 6),
          Expanded(
            child: Semantics(
              label: board.emojiGrid,
              child: LayoutBuilder(
                builder: (context, c) {
                  final rows = board.maxGuesses;
                  final h = (c.maxHeight - kWordleGap * (rows - 1)) / rows;
                  return Column(
                    spacing: kWordleGap,
                    children: [
                      for (var i = 0; i < rows; i++)
                        GuessTiles(
                          row: i < board.rows.length ? board.rows[i] : null,
                          height: h,
                          compact: true,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: t.borderRadius,
              border: t.outline,
            ),
            child: Text(
              'STREAK $streak',
              key: const Key('wordle-card-streak'),
              textAlign: TextAlign.center,
              style: text.headlineSmall!.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _MeterPill extends StatelessWidget {
  const _MeterPill({required this.board});

  final WordleBoard board;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: t.characterWordle,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            board.won ? Icons.verified_rounded : Icons.cancel_rounded,
            size: 16,
            color: t.ink,
          ),
          const SizedBox(width: 4),
          Text(board.meter, style: text.titleLarge!.tabular),
        ],
      ),
    );
  }
}
