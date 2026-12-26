import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/domain/mascot_models.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../data/reverb_client.dart';
import '../../../domain/multiplayer_models.dart';
import '../../../poster_snipe/domain/poster_snipe_models.dart';
import '../../../poster_snipe/presentation/widgets/pulse_badge.dart';
import '../../domain/anime_blitz_models.dart';

/// Me on the left, `Q n/N` pill in the middle, opponent on the right.
class BlitzHud extends StatelessWidget {
  const BlitzHud({super.key, required this.s});

  final AnimeBlitzMatchState s;

  @override
  Widget build(BuildContext context) {
    final room = s.room!;
    final me = room.me;
    final opp = room.opponent;
    final locked = s.opponentLocked && s.phase == PosterSnipePhase.roundActive;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Side(
            player: me,
            score: s.scores[me?.progressionId] ?? 0,
            streak: s.streaks[me?.progressionId] ?? 0,
            alignEnd: false,
          ),
        ),
        _Center(s: s, room: room),
        Expanded(
          child: _Side(
            player: opp,
            score: s.scores[opp?.progressionId] ?? 0,
            streak: s.streaks[opp?.progressionId] ?? 0,
            alignEnd: true,
            lockedIn: locked,
          ),
        ),
      ],
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.s, required this.room});

  final AnimeBlitzMatchState s;
  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final total = s.totalRounds;
    final q = (s.currentRound + 1).clamp(1, total == 0 ? 99 : total);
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
                total == 0 ? 'Q $q' : 'Q $q/$total',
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
  const _Side({
    required this.player,
    required this.score,
    required this.streak,
    required this.alignEnd,
    this.lockedIn = false,
  });

  final GameRoomPlayer? player;
  final int score;
  final int streak;
  final bool alignEnd;
  final bool lockedIn;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final avatar = MascotAvatar(
      loadout: player?.mascotLoadout ?? MascotLoadout.starter,
      size: 38,
      circular: true,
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
          tween: IntTween(end: score),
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
      spacing: 3,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: alignEnd ? children.reversed.toList() : children,
        ),
        SizedBox(
          height: 20,
          child: lockedIn
              ? PulseBadge(label: 'LOCKED IN', color: t.malClash)
              : streak >= 2
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: ArcadePalette.arena,
                    borderRadius: t.pillRadius,
                    border: Border.all(color: t.ink, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    child: Text(
                      '🔥 ${streak}x',
                      style: text.labelSmall!.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ],
    );
  }
}
