import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../domain/multiplayer_models.dart';
import 'arena_player_card.dart';
import 'vs_badge.dart';

/// Side-by-side VS cards for `pvp_1v1`.
class DuelLayout extends StatelessWidget {
  const DuelLayout({super.key, required this.room, this.onKick});

  final GameRoom room;

  /// Host-only remove action; shown on every card but the host's own.
  final ValueChanged<GameRoomPlayer>? onKick;

  Widget _card(GameRoomPlayer p) {
    final card = ArenaPlayerCard(player: p);
    if (onKick == null || p.isMe || p.isHost) return card;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          top: -6,
          left: -6,
          child: KickButton(player: p, onKick: onKick!),
        ),
      ],
    );
  }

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
        Expanded(child: left == null ? const WaitingSlot() : _card(left)),
        const VsBadge(),
        Expanded(child: right == null ? const WaitingSlot() : _card(right)),
      ],
    );
  }
}

/// Compact list of 3-8 seats for party rooms: avatar, name, host crown and
/// ready check per row, plus open seats.
class PartyLayout extends StatelessWidget {
  const PartyLayout({super.key, required this.room, this.onKick});

  final GameRoom room;
  final ValueChanged<GameRoomPlayer>? onKick;

  @override
  Widget build(BuildContext context) {
    final seats = room.maxPlayers.clamp(1, 8);
    final open = (seats - room.players.length).clamp(0, 8);
    return Column(
      spacing: 8,
      children: [
        for (final p in room.players)
          _PartySeat(player: p, onKick: p.isMe || p.isHost ? null : onKick),
        for (var i = 0; i < open; i++) const _OpenSeat(),
      ],
    );
  }
}

class _PartySeat extends StatelessWidget {
  const _PartySeat({required this.player, this.onKick});

  final GameRoomPlayer player;
  final ValueChanged<GameRoomPlayer>? onKick;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final ready = player.isReady || player.isHost;
    return Semantics(
      label:
          '${player.displayName}${player.isHost ? ', host' : ''}, '
          '${ready ? 'ready' : 'not ready'}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(t.radius),
          border: Border.all(color: t.ink, width: t.borderWidth),
        ),
        child: Row(
          spacing: 10,
          children: [
            MascotAvatar(
              loadout: player.mascotLoadout,
              size: 40,
              circular: true,
            ),
            Expanded(
              child: Text(
                player.isMe
                    ? '${player.displayName} (You)'
                    : player.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall!.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (player.isHost)
              Icon(
                Icons.workspace_premium_rounded,
                color: t.dailyDrop,
                size: 22,
                semanticLabel: 'Host',
              ),
            Icon(
              ready
                  ? Icons.check_circle_rounded
                  : Icons.hourglass_empty_rounded,
              color: ready ? ArcadePalette.blindRank : t.inkMuted,
              size: 22,
            ),
            if (onKick != null) KickButton(player: player, onKick: onKick!),
          ],
        ),
      ),
    );
  }
}

/// Small remove-player icon shown to the host on other players' cards.
class KickButton extends StatelessWidget {
  const KickButton({super.key, required this.player, required this.onKick});

  final GameRoomPlayer player;
  final ValueChanged<GameRoomPlayer> onKick;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      button: true,
      label: 'Remove ${player.displayName}',
      child: InkResponse(
        onTap: () => onKick(player),
        radius: 22,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.surface,
            shape: BoxShape.circle,
            border: Border.all(color: t.ink, width: 2),
          ),
          child: Icon(
            Icons.person_remove_rounded,
            size: 16,
            color: ArcadePalette.redFlag,
          ),
        ),
      ),
    );
  }
}

class _OpenSeat extends StatelessWidget {
  const _OpenSeat();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(color: t.divider, width: 2),
      ),
      child: Text(
        'Open seat',
        style: context.arcadeText.labelLarge!.copyWith(color: t.inkMuted),
      ),
    );
  }
}

/// "Need at least 3 players to start (2/3)" / "3/8 players ready".
class PartyStatusBar extends StatelessWidget {
  const PartyStatusBar({super.key, required this.room});

  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final joined = room.players.length;
    final need = room.minPlayers < 3 ? 3 : room.minPlayers;
    final ready = room.players.where((p) => p.isReady || p.isHost).length;
    final ok = joined >= need;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: ok ? ArcadePalette.blindRank : t.dailyDrop,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Text(
        ok
            ? '$ready/${room.maxPlayers} players ready'
            : 'Need at least $need players to start ($joined/$need)',
        textAlign: TextAlign.center,
        style: context.arcadeText.labelLarge!.copyWith(
          color: t.ink,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
