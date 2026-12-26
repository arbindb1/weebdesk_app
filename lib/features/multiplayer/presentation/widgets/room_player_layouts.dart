import 'package:flutter/material.dart';

import '../../domain/multiplayer_models.dart';
import 'arena_player_card.dart';
import 'vs_badge.dart';

/// Side-by-side VS cards for `pvp_1v1`.
class DuelLayout extends StatelessWidget {
  const DuelLayout({super.key, required this.room});

  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final me = room.me;
    final opp = room.opponent;
    final host = room.players.where((p) => p.isHost).firstOrNull;
    // Host on the left for everyone is confusing; show "me" first.
    final left = me ?? host ?? room.players.firstOrNull;
    final right = left == null
        ? null
        : room.players.where((p) => p != left).firstOrNull ?? opp;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 8,
      children: [
        Expanded(
          child: left == null
              ? const WaitingSlot()
              : ArenaPlayerCard(player: left),
        ),
        const VsBadge(),
        Expanded(
          child: right == null
              ? const WaitingSlot()
              : ArenaPlayerCard(player: right),
        ),
      ],
    );
  }
}

/// Two-column grid of up to `maxPlayers` seats.
class PartyLayout extends StatelessWidget {
  const PartyLayout({super.key, required this.room});

  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final seats = room.maxPlayers.clamp(1, 8);
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.05,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < seats; i++)
          i < room.players.length
              ? ArenaPlayerCard(
                  player: room.players[i],
                  avatarSize: 56,
                  compact: true,
                )
              : const WaitingSlot(label: 'Open seat'),
      ],
    );
  }
}
