import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/domain/mascot_models.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../data/reverb_client.dart';
import '../../../domain/multiplayer_models.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../domain/the_floor_models.dart';

const int _amberMs = 15000;
const int _crimsonMs = 8000;

/// Tenths of a second, floored so `0.0s` only shows at true zero.
String floorClockLabel(int ms) =>
    '${((ms.clamp(0, 1 << 30) ~/ 100) / 10).toStringAsFixed(1)}s';

/// Dual chess-clock HUD: me left, opponent right, category badge between.
/// Rebuilds every frame so the running clock reads smoothly.
class FloorClockHud extends StatelessWidget {
  const FloorClockHud({super.key, required this.read});

  final TheFloorMatchState Function() read;

  @override
  Widget build(BuildContext context) {
    return FrameTicker(
      builder: (context) {
        final s = read();
        final room = s.room!;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _ClockPanel(s: s, player: room.me),
            ),
            _CenterBadge(s: s, room: room),
            Expanded(
              child: _ClockPanel(s: s, player: room.opponent),
            ),
          ],
        );
      },
    );
  }
}

class _ClockPanel extends StatelessWidget {
  const _ClockPanel({required this.s, required this.player});

  final TheFloorMatchState s;
  final GameRoomPlayer? player;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final id = player?.progressionId;
    final active = s.isDuel && id != null && id == s.activeProgressionId;
    final paused = s.isDuel && !active;
    final ms = s.displayClockMs(id);

    final Color clockColor;
    var glow = ArcadePalette.blindRank;
    if (!active) {
      clockColor = t.ink;
    } else if (ms < _crimsonMs) {
      final pulse =
          0.5 + 0.5 * math.sin(DateTime.now().millisecondsSinceEpoch / 110);
      glow = ArcadePalette.slashRed.withValues(alpha: 0.55 + 0.45 * pulse);
      clockColor = ArcadePalette.slashRed;
    } else if (ms < _amberMs) {
      glow = ArcadePalette.dailyDrop;
      clockColor = const Color(0xFFB36B00);
    } else {
      clockColor = t.ink;
    }

    final flashing =
        s.lastAction != null &&
        !s.lastAction!.isSolved &&
        s.lastAction!.progressionId == id;

    return Opacity(
      opacity: paused ? 0.72 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: t.borderRadius,
          border: Border.all(color: active ? glow : t.ink, width: 2.5),
          boxShadow: active
              ? [BoxShadow(color: glow.withValues(alpha: 0.6), blurRadius: 12)]
              : const [],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    MascotAvatar(
                      loadout: player?.mascotLoadout ?? MascotLoadout.starter,
                      size: 32,
                      circular: true,
                    ),
                    Flexible(
                      child: Text(
                        player?.displayName ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium!.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    floorClockLabel(ms),
                    style: text.headlineMedium!
                        .copyWith(
                          color: clockColor,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        )
                        .tabular,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    if (paused) const _PausedPill(),
                    Text(
                      '✓ ${s.scores[id] ?? 0}',
                      style: text.labelLarge!
                          .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                          .tabular,
                    ),
                  ],
                ),
              ],
            ),
            if (flashing)
              Positioned.fill(
                child: IgnorePointer(
                  child: _PenaltyBurst(
                    key: ValueKey(s.passPenaltyFlashNonce),
                    label: '-${(s.passPenaltyMs / 1000).toStringAsFixed(1)}s',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PausedPill extends StatelessWidget {
  const _PausedPill();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.inkMuted.withValues(alpha: 0.25),
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          'PAUSED',
          style: context.arcadeText.labelSmall!.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

/// Floating crimson `-3.0s` that rises and fades once.
class _PenaltyBurst extends StatelessWidget {
  const _PenaltyBurst({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOut,
      builder: (_, v, _) => Align(
        alignment: Alignment.center,
        child: Opacity(
          opacity: (1 - v).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -34 * v),
            child: Text(
              label,
              style: context.arcadeText.titleLarge!.copyWith(
                color: ArcadePalette.slashRed,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(color: context.arcade.surface, blurRadius: 6)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterBadge extends StatelessWidget {
  const _CenterBadge({required this.s, required this.room});

  final TheFloorMatchState s;
  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final live = s.connection == ReverbConnectionState.connected;
    final card = s.currentCard?.index;
    return Container(
      width: 62,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          Text(
            s.category?.label ?? 'The Floor',
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          if (card != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: ArcadePalette.dailyDrop,
                borderRadius: t.pillRadius,
                border: Border.all(color: t.ink, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                child: Text(
                  '#${card + 1}',
                  style: text.labelLarge!
                      .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                      .tabular,
                ),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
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
