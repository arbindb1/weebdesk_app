import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/character_wordle_controller.dart';
import 'character_picker_sheet.dart';
import 'hint_legend.dart';
import 'wordle_board_view.dart';

/// Playing state: status, the board, and the guess button.
class WordlePlayView extends ConsumerWidget {
  const WordlePlayView({super.key, required this.session});

  final WordleSession session;

  Future<void> _guess(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(characterWordleControllerProvider.notifier)
      ..clearError();
    final board = session.board;
    final picked = await showCharacterPicker(
      context,
      offline: session.puzzle!.isOffline,
      guessedIds: {for (final r in board.rows) r.guess.id},
      guessNumber: board.guessesUsed + 1,
    );
    if (picked == null || !context.mounted) return;
    // Resolved before the await: a finished round swaps in the result view.
    final fx = ArcadeFx.of(context);
    switch (await controller.guess(picked)) {
      case WordleOutcome.won:
        fx.celebrate(label: 'Got it!');
      case WordleOutcome.lost:
        fx.miss(label: 'Out of guesses');
      case WordleOutcome.warmer:
        fx.hit(label: 'Warmer!');
      case WordleOutcome.cold:
        fx.miss(label: 'Cold!');
      case WordleOutcome.duplicate:
        fx.miss(label: 'Already guessed');
      case WordleOutcome.failed || WordleOutcome.ignored:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusLine(
            guessesLeft: session.board.guessesLeft,
            error: session.error,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HintLegend(),
                  const SizedBox(height: 12),
                  WordleBoardView(board: session.board, animateLatest: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.only(right: t.offset, bottom: t.offset),
            child: ArcadeButton(
              key: const Key('wordle-guess'),
              label: 'Guess a character',
              icon: Icons.person_search_rounded,
              accent: t.characterWordle,
              loading: session.busy,
              onPressed: session.busy ? null : () => _guess(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.guessesLeft, this.error});

  final int guessesLeft;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final message = error ?? 'Name the mystery character.';

    return Row(
      children: [
        if (error != null) ...[
          Icon(Icons.error_outline, size: 16, color: t.ink),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            message,
            key: Key(error == null ? 'wordle-status' : 'wordle-error'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: t.characterWordle,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: t.ink, width: 2),
          ),
          child: Text(
            '$guessesLeft LEFT',
            key: const Key('wordle-guesses-left'),
            maxLines: 1,
            semanticsLabel: '$guessesLeft guesses left',
            style: text.labelMedium!.tabular,
          ),
        ),
      ],
    );
  }
}
