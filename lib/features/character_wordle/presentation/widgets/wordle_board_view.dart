import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/attribute_hint.dart';
import '../../domain/wordle_puzzle.dart';
import 'guess_row.dart';

/// Attribute headers over every guess row, used and unused.
class WordleBoardView extends StatelessWidget {
  const WordleBoardView({
    super.key,
    required this.board,
    this.animateLatest = false,
  });

  final WordleBoard board;

  /// Flip in the most recent row (it was just revealed).
  final bool animateLatest;

  @override
  Widget build(BuildContext context) {
    // Two lines of tile text need more room at large text scales.
    final tileHeight = MediaQuery.textScalerOf(
      context,
    ).scale(56).clamp(56.0, 76.0);

    return Column(
      key: const Key('wordle-board'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AttributeHeaderRow(),
        for (var i = 0; i < board.maxGuesses; i++) ...[
          const SizedBox(height: 10),
          GuessRow(
            key: Key('wordle-row-$i'),
            index: i,
            row: i < board.rows.length ? board.rows[i] : null,
            tileHeight: tileHeight,
            animate: animateLatest && i == board.rows.length - 1,
          ),
        ],
      ],
    );
  }
}

/// SERIES · YEAR · ROLE · FAV TIER, aligned with the tile columns.
class AttributeHeaderRow extends StatelessWidget {
  const AttributeHeaderRow({super.key, this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final s = style ?? context.arcadeText.labelSmall;
    return ExcludeSemantics(
      child: Row(
        spacing: kWordleGap,
        children: [
          for (final a in WordleAttribute.values)
            Expanded(
              child: Text(
                a.shortLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: s,
              ),
            ),
        ],
      ),
    );
  }
}
