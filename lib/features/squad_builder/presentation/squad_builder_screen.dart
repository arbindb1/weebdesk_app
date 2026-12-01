import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/fx/arcade_fx.dart';
import '../application/squad_auction_controller.dart';
import '../domain/auction_models.dart';
import 'squad_battle_screen.dart';
import 'widgets/auction/auction_board.dart';
import 'widgets/auction/auction_lobby.dart';
import 'widgets/auction/auction_waiting.dart';

/// 1v1 blind-bid squad auction: lobby, wait room, then bidding.
class SquadBuilderScreen extends ConsumerWidget {
  const SquadBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(squadAuctionProvider.select((s) => s.reveal), (_, reveal) {
      if (reveal == null) return;
      final won = reveal.wonByYou;
      ref
          .read(arcadeSfxServiceProvider)
          .play(won ? ArcadeSound.win : ArcadeSound.lose);
      won ? ArcadeFx.hit(context) : ArcadeFx.miss(context);
    });
    ref.listen(squadAuctionProvider.select((s) => s.readyForBattle), (
      _,
      ready,
    ) async {
      if (!ready) return;
      final room = ref.read(squadAuctionProvider).room!;
      final controller = ref.read(squadAuctionProvider.notifier);
      final rematch = await Navigator.of(context).push(
        MaterialPageRoute<bool>(builder: (_) => SquadBattleScreen(room: room)),
      );
      if (!context.mounted) return;
      controller.leave();
      // A bot match restarts at once; a human rematch needs a new room code.
      if (rematch == true && room.isBotMatch) {
        controller.playBot(room.me.name ?? 'Player');
      }
    });

    final (status, code) = ref.watch(
      squadAuctionProvider.select((s) => (s.room?.status, s.room?.code)),
    );
    final leave = ref.read(squadAuctionProvider.notifier).leave;

    return PopScope(
      // System back leaves the match first, then the screen.
      canPop: status == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        body: SafeArea(
          child: switch (status) {
            null => const AuctionLobby(),
            AuctionStatus.waiting => AuctionWaiting(
              code: code!,
              onLeave: leave,
            ),
            _ => const AuctionBoard(),
          },
        ),
      ),
    );
  }
}
