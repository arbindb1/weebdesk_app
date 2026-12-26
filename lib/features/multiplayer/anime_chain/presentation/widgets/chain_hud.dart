import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/domain/mascot_models.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../data/reverb_client.dart';
import '../../../domain/multiplayer_models.dart';
import '../../domain/anime_chain_models.dart';

/// Hearts per player; the server may send a different total.
const int kChainMaxLives = 3;

/// Row of hearts: filled red for lives left, dim outline for lives lost.
class ChainHearts extends StatelessWidget {
  const ChainHearts({super.key, required this.lives, this.size = 14});

  final int lives;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < kChainMaxLives; i++)
          Icon(
            i < lives ? Icons.favorite : Icons.favorite_border,
            size: size,
            color: i < lives
                ? ArcadePalette.slashRed
                : context.arcade.ink.withValues(alpha: 0.28),
          ),
      ],
    );
  }
}

/// Me on the left, `T n/N` pill in the middle, opponent on the right.
class ChainHud extends StatelessWidget {
  const ChainHud({super.key, required this.s});

  final AnimeChainMatchState s;

  @override
  Widget build(BuildContext context) {
    final room = s.room!;
    final me = room.me;
    final opp = room.opponent;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Side(s: s, player: me, alignEnd: false),
        ),
        _Center(s: s, room: room),
        Expanded(
          child: _Side(s: s, player: opp, alignEnd: true),
        ),
      ],
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.s, required this.room});

  final AnimeChainMatchState s;
  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final live = s.connection == ReverbConnectionState.connected;
    final turn = s.turnNumber.clamp(0, 999);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: ArcadePalette.dailyDrop,
              borderRadius: t.pillRadius,
              border: Border.all(color: t.ink, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              child: Text(
                'T $turn/${s.maxTurns}',
                style: text.labelLarge!
                    .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                    .tabular,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              if (room.isRanked)
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 14,
                  color: ArcadePalette.connections,
                ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: live
                      ? ArcadePalette.blindRank
                      : s.connection == ReverbConnectionState.disconnected
                      ? ArcadePalette.slashRed
                      : ArcadePalette.dailyDrop,
                  border: Border.all(color: t.ink, width: 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.s, required this.player, required this.alignEnd});

  final AnimeChainMatchState s;
  final GameRoomPlayer? player;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final id = player?.progressionId;
    final active =
        s.phase == AnimeChainPhase.turnActive &&
        id != null &&
        id == s.activeProgressionId;
    final avatar = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: active ? ArcadePalette.blindRank : Colors.transparent,
          width: 2.5,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: ArcadePalette.blindRank.withValues(alpha: 0.7),
                  blurRadius: 10,
                ),
              ]
            : const [],
      ),
      child: MascotAvatar(
        loadout: player?.mascotLoadout ?? MascotLoadout.starter,
        size: 36,
        circular: true,
      ),
    );
    final info = Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          player?.displayName ?? '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelMedium!.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        TweenAnimationBuilder<int>(
          tween: IntTween(end: s.scores[id] ?? 0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => Text(
            '$v',
            style: text.titleMedium!
                .copyWith(color: t.ink, fontWeight: FontWeight.w900)
                .tabular,
          ),
        ),
      ],
    );
    final children = [avatar, const SizedBox(width: 6), Flexible(child: info)];
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: alignEnd ? children.reversed.toList() : children,
        ),
        ChainHearts(lives: s.lives[id] ?? kChainMaxLives),
      ],
    );
  }
}
