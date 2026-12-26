import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/room_controller.dart';
import '../domain/multiplayer_models.dart';
import '../anime_blitz/presentation/anime_blitz_pvp_screen.dart';
import '../anime_fibbage/presentation/anime_fibbage_party_screen.dart';
import '../anime_chain/presentation/anime_chain_pvp_screen.dart';
import '../poster_snipe/presentation/poster_snipe_pvp_screen.dart';
import '../the_floor/presentation/the_floor_pvp_screen.dart';
import '../tic_tac_toe/presentation/anime_tic_tac_toe_pvp_screen.dart';
import 'live_match_arena_placeholder_screen.dart';

/// Picks the live arena for a started room by game type. Unknown games keep
/// the placeholder until their phase ships.
class MatchArenaScreen extends ConsumerWidget {
  const MatchArenaScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(roomControllerProvider(code)).room;
    if (room == null) {
      // Same cold-start path the placeholder used; it shows its own state.
      return LiveMatchArenaPlaceholderScreen(code: code);
    }
    return switch (room.gameType) {
      MultiplayerGame.posterSnipe1v1 => PosterSnipePvpScreen(roomCode: code),
      MultiplayerGame.animeBlitzDuel => AnimeBlitzPvpScreen(roomCode: code),
      MultiplayerGame.animeChain => AnimeChainPvpScreen(roomCode: code),
      MultiplayerGame.ticTacToe => AnimeTicTacToePvpScreen(roomCode: code),
      MultiplayerGame.animeFibbage => AnimeFibbagePartyScreen(roomCode: code),
      MultiplayerGame.theFloor => TheFloorPvpScreen(roomCode: code),
      _ => LiveMatchArenaPlaceholderScreen(code: code),
    };
  }
}
