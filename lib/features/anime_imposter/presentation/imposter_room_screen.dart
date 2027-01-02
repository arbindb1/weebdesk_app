import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../application/imposter_room_controller.dart';
import '../domain/imposter_models.dart';
import 'widgets/imposter_clue_board.dart';
import 'widgets/imposter_clue_input.dart';
import 'widgets/imposter_result_view.dart';
import 'widgets/imposter_secret_header.dart';
import 'widgets/imposter_share_card.dart';
import 'widgets/imposter_vote_grid.dart';

/// Online gameplay body: clues, voting and result. Shown by the lobby once
/// the host starts the game.
class ImposterRoomScreen extends ConsumerWidget {
  const ImposterRoomScreen({super.key, required this.room});

  final ImposterRoom room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(imposterRoomControllerProvider);
    final controller = ref.read(imposterRoomControllerProvider.notifier);

    return switch (room.phase) {
      ImposterPhase.voting => ImposterVoteGrid(
        room: room,
        onVote: controller.vote,
      ),
      ImposterPhase.result when room.result != null => _result(controller),
      _ => _CluePhase(room: room, busy: state.busy, error: state.error),
    };
  }

  Widget _result(ImposterRoomController controller) {
    final r = room.result!;
    // Cycle first, then speaking order.
    final ordered = [...room.clues]
      ..sort((a, b) {
        final byCycle = a.cycle.compareTo(b.cycle);
        if (byCycle != 0) return byCycle;
        return room.players
            .indexWhere((p) => p.id == a.playerId)
            .compareTo(room.players.indexWhere((p) => p.id == b.playerId));
      });
    return ImposterResultView(
      imposterName: r.imposterName ?? room.nameOf(r.imposterId),
      character: r.character,
      won: room.iWon,
      clues: [
        for (final c in ordered)
          ImposterClueEntry(
            player: c.playerName ?? room.nameOf(c.playerId),
            word: c.word,
            isImposter: c.playerId == r.imposterId,
          ),
      ],
      nextLabel: 'Next Round',
      onNext: room.isHost ? controller.nextRound : null,
    );
  }
}

class _CluePhase extends StatelessWidget {
  const _CluePhase({required this.room, required this.busy, this.error});

  final ImposterRoom room;
  final bool busy;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Consumer(
      builder: (context, ref, _) => Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
              children: [
                if (room.secret != null) ImposterSecretHeader(secret: room.secret!),
                const SizedBox(height: 12),
                ImposterClueBoard(room: room),
              ],
            ),
          ),
          if (error != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: t.gutter),
              child: Text(
                error!,
                textAlign: TextAlign.center,
                style: context.arcadeText.labelMedium!.copyWith(color: t.slashRed),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                t.gutter,
                8,
                t.gutter,
                MediaQuery.viewInsetsOf(context).bottom > 0 ? 8 : 16,
              ),
              child: ImposterClueInput(
                room: room,
                busy: busy,
                onSend: ref.read(imposterRoomControllerProvider.notifier).sendClue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
