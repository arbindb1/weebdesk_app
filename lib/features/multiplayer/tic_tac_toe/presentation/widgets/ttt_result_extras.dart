import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../domain/tic_tac_toe_models.dart';
import 'ttt_board.dart';
import 'ttt_mark_badge.dart';

/// Banner chip text for the settlement reason, from my point of view.
String? tttReasonLabel(TicTacToeMatchState s, {required bool iWon}) {
  final st = s.settlement;
  return switch (st?.reason) {
    TicTacToeReason.threeInARow => '3-in-a-Row Victory',
    TicTacToeReason.boardFull =>
      st!.isDraw || st.winnerProgressionId == null
          ? 'Board Full — Draw'
          : 'Board Full — Majority Win',
    TicTacToeReason.afkTimeout =>
      iWon ? 'Opponent AFK Timeout' : 'AFK Timeout — 3 Missed Turns',
    TicTacToeReason.forfeit => null, // the shared view words the forfeit note
    _ => null,
  };
}

/// Both players' marks and squares claimed, plus the final-board review.
class TttResultExtras extends StatelessWidget {
  const TttResultExtras({super.key, required this.s});

  final TicTacToeMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final room = s.room!;
    final st = s.settlement;
    Widget side(String name, int? id) {
      final p = st?.players[id];
      final mark = p?.mark ?? s.markOf(id);
      final cells = p?.cellsClaimed ?? s.cellsOf(id);
      return Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            TttMarkBadge(mark: mark, size: 22),
            Flexible(
              child: Text(
                '$cells sq',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.arcadeText.labelLarge!
                    .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                    .tabular,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      spacing: 10,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.borderRadius,
            border: t.outline,
          ),
          child: Row(
            children: [
              side(room.me?.displayName ?? 'You', room.me?.progressionId),
              Text(
                'VS',
                style: context.arcadeText.labelMedium!.copyWith(
                  color: t.inkMuted,
                  fontWeight: FontWeight.w900,
                ),
              ),
              side(
                room.opponent?.displayName ?? 'Opponent',
                room.opponent?.progressionId,
              ),
            ],
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ArcadeButton(
            label: 'Review Final Board',
            icon: Icons.grid_view_rounded,
            accent: ArcadePalette.malClash,
            variant: ArcadeButtonVariant.outline,
            onPressed: () => showTttBoardReview(context, s),
          ),
        ),
      ],
    );
  }
}

/// Read-only look at the completed 3x3 grid.
Future<void> showTttBoardReview(BuildContext context, TicTacToeMatchState s) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(context.arcade.gutter, 0, context.arcade.gutter, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Text(
                'Final Board',
                style: ctx.arcadeText.titleLarge!.copyWith(
                  color: ctx.arcade.ink,
                ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(ctx).height * 0.55,
                child: TttBoard(s: s),
              ),
            ],
          ),
        ),
      ),
    );
