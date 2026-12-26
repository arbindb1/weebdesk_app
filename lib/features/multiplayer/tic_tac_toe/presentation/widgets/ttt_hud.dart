import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/domain/mascot_models.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../data/reverb_client.dart';
import '../../../domain/multiplayer_models.dart';
import '../../domain/tic_tac_toe_models.dart';
import 'ttt_mark_badge.dart';

/// Me on the left, `T n` badge in the middle, opponent on the right.
class TttHud extends StatelessWidget {
  const TttHud({super.key, required this.s});

  final TicTacToeMatchState s;

  @override
  Widget build(BuildContext context) {
    final room = s.room!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Side(s: s, player: room.me, alignEnd: false),
        ),
        _Center(s: s, room: room),
        Expanded(
          child: _Side(s: s, player: room.opponent, alignEnd: true),
        ),
      ],
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.s, required this.room});

  final TicTacToeMatchState s;
  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final live = s.connection == ReverbConnectionState.connected;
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
                'T ${s.turnNumber.clamp(0, 99)}',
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

  final TicTacToeMatchState s;
  final GameRoomPlayer? player;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final id = player?.progressionId;
    final mark = s.markOf(id);
    final active =
        s.phase == TicTacToePhase.turnActive &&
        id != null &&
        id == s.activeProgressionId;
    final ring = tttMarkColor(mark);
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? ring : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: active
                ? [BoxShadow(color: ring.withValues(alpha: 0.7), blurRadius: 10)]
                : const [],
          ),
          child: MascotAvatar(
            loadout: player?.mascotLoadout ?? MascotLoadout.starter,
            size: 38,
            circular: true,
          ),
        ),
        Positioned(
          right: -4,
          bottom: -4,
          child: TttMarkBadge(mark: mark, size: 20),
        ),
      ],
    );
    final afk = s.consecutiveTimeouts[id] ?? 0;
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
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.pillRadius,
            border: Border.all(color: t.ink, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            child: Text(
              '${s.cellsOf(id)} sq · ${s.scores[id] ?? 0}',
              style: text.labelSmall!
                  .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                  .tabular,
            ),
          ),
        ),
      ],
    );
    final children = [
      avatar,
      const SizedBox(width: 8),
      Flexible(child: info),
    ];
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: alignEnd ? children.reversed.toList() : children,
        ),
        SizedBox(height: 8, child: afk > 0 ? _AfkDots(count: afk) : null),
      ],
    );
  }
}

/// `1/3`, `2/3` strikes toward an AFK forfeit.
class _AfkDots extends StatelessWidget {
  const _AfkDots({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Missed turns: $count/3',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < count
                    ? ArcadePalette.slashRed
                    : context.arcade.ink.withValues(alpha: 0.18),
              ),
            ),
        ],
      ),
    );
  }
}
