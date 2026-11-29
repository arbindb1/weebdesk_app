import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/arcade_fx.dart';
import '../../application/anigrid_controller.dart';
import '../../domain/anigrid_board.dart';
import 'anigrid_board_view.dart';
import 'anime_picker_sheet.dart';
import 'grid_corner_stat.dart';

/// Playing state: status line and the tappable board.
class AniGridPlayView extends ConsumerWidget {
  const AniGridPlayView({super.key, required this.session});

  final AniGridSession session;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    int row,
    int col,
  ) async {
    final controller = ref.read(aniGridControllerProvider.notifier)
      ..clearError();
    final picked = await showAnimePicker(
      context,
      puzzle: session.puzzle!,
      row: row,
      col: col,
      placedIds: session.board.placedIds,
    );
    if (picked == null || !context.mounted) return;
    // Resolved before the await: a finished board swaps in the result view.
    final fx = ArcadeFx.of(context);
    switch (await controller.place(row, col, picked)) {
      case GridOutcome.correct:
        final placed = ref
            .read(aniGridControllerProvider)
            .valueOrNull
            ?.board
            .at(row, col);
        fx.hit(label: placed?.rarityLabel ?? 'Nailed it!');
      case GridOutcome.wrong:
        fx.miss(label: 'Nope!');
      case GridOutcome.duplicate:
        fx.miss(label: 'Already used');
      case GridOutcome.completed:
        fx.celebrate(label: 'Grid done!');
      case GridOutcome.failed || GridOutcome.ignored:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final board = session.board;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusLine(board: board, error: session.error),
          const SizedBox(height: 12),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: AniGridBoardView(
                puzzle: session.puzzle!,
                board: board,
                accent: t.aniGrid,
                busyCell: session.busyCell,
                corner: GridCornerStat(
                  key: const Key('anigrid-guesses-left'),
                  value: '${board.guessesLeft}',
                  caption: 'left',
                  semanticLabel: '${board.guessesLeft} guesses left',
                ),
                onCellTap: (r, c) => _open(context, ref, r, c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.board, this.error});

  final AniGridBoard board;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final message = error ?? 'Tap a cell. Rarer picks score more.';

    return Row(
      children: [
        if (error != null) ...[
          Icon(Icons.error_outline, size: 16, color: t.ink),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            message,
            key: Key(error == null ? 'anigrid-status' : 'anigrid-error'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: t.aniGrid,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: t.ink, width: 2),
          ),
          child: Text(
            'SCORE ${board.rarityScoreRounded}',
            key: const Key('anigrid-live-score'),
            maxLines: 1,
            style: text.labelMedium!.tabular,
          ),
        ),
      ],
    );
  }
}
