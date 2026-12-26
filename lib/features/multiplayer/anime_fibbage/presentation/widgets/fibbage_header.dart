import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../data/reverb_client.dart';
import '../../../domain/multiplayer_models.dart';
import '../../domain/anime_fibbage_models.dart';
import 'fibbage_common.dart';

/// `R 3/5`, glowing final-round badge, socket dot and Leave.
class FibbageTopBar extends StatelessWidget {
  const FibbageTopBar({super.key, required this.s, required this.onLeave});

  final FibbageMatchState s;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final live = s.connection == ReverbConnectionState.connected;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: t.gutter, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          FibbagePill(
            label: 'R ${s.currentRound.clamp(1, 99)}/${s.totalRounds}',
            color: t.surface,
          ),
          if (s.isFinalRound)
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: t.pillRadius,
                boxShadow: [
                  BoxShadow(
                    color: t.dailyDrop.withValues(alpha: 0.9),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: FibbagePill(label: '⚡ 2X FINAL FIB', color: t.dailyDrop),
            ),
          const Spacer(),
          Semantics(
            label: live ? 'Connected' : 'Reconnecting',
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: live ? ArcadePalette.blindRank : t.inkMuted,
                border: Border.all(color: t.ink, width: 1.5),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Leave',
            icon: Icon(Icons.logout_rounded, color: t.ink),
            onPressed: onLeave,
          ),
        ],
      ),
    );
  }
}

/// Scrollable strip of every player with score and lock-in badge.
class FibbagePlayerStrip extends StatelessWidget {
  const FibbagePlayerStrip({super.key, required this.s});

  final FibbageMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final locked = switch (s.phase) {
      FibbagePhase.submittingLies => s.submittedProgressionIds,
      FibbagePhase.voting => s.votedProgressionIds,
      _ => const <int>[],
    };
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: t.gutter),
        itemCount: s.players.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final p = s.players[i];
          return _StripPlayer(
            player: p,
            score: s.scores[p.progressionId] ?? 0,
            left: s.isLeft(p.progressionId),
            locked: locked.contains(p.progressionId),
          );
        },
      ),
    );
  }
}

class _StripPlayer extends StatelessWidget {
  const _StripPlayer({
    required this.player,
    required this.score,
    required this.left,
    required this.locked,
  });

  final GameRoomPlayer player;
  final int score;
  final bool left;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Opacity(
      opacity: left ? 0.4 : 1,
      child: Semantics(
        label:
            '${player.displayName}, $score points'
            '${left ? ', left' : ''}${locked ? ', locked in' : ''}',
        child: SizedBox(
          width: 52,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  MascotAvatar(
                    loadout: player.mascotLoadout,
                    size: 32,
                    circular: true,
                  ),
                  if (locked && !left)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: ArcadePalette.blindRank,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.ink, width: 1.5),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: t.ink,
                        ),
                      ),
                    ),
                  if (left)
                    Positioned.fill(
                      child: Center(
                        child: Text(
                          'Left',
                          style: text.labelSmall!.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: t.pillRadius,
                  border: Border.all(color: t.ink, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    fibbagePoints(score),
                    maxLines: 1,
                    style: text.labelSmall!
                        .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                        .tabular,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draining bar: emerald, amber under 8s, crimson under 4s.
class FibbageTimerBar extends StatelessWidget {
  const FibbageTimerBar({super.key, required this.read});

  final FibbageMatchState Function() read;

  @override
  Widget build(BuildContext context) => FibbageTicking(
    builder: (context) {
      final t = context.arcade;
      final s = read();
      final ms = s.remainingMs;
      final color = ms < 4000
          ? ArcadePalette.slashRed
          : ms < 8000
          ? ArcadePalette.connections
          : ArcadePalette.blindRank;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: t.gutter, vertical: 4),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: t.pillRadius,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border.all(color: t.ink, width: 2),
                    borderRadius: t.pillRadius,
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: s.progress,
                    child: ColoredBox(color: color),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: Text(
                '${(ms / 1000).toStringAsFixed(1)}s',
                textAlign: TextAlign.right,
                style: context.arcadeText.labelLarge!
                    .copyWith(color: t.ink, fontWeight: FontWeight.w800)
                    .tabular,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Non-blocking strip for "[Name] left the party".
class FibbageSystemBanner extends StatelessWidget {
  const FibbageSystemBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(horizontal: t.gutter, vertical: 2),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              decoration: BoxDecoration(
                color: t.redFlag,
                borderRadius: t.pillRadius,
                border: Border.all(color: t.ink, width: 2),
              ),
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: context.arcadeText.labelMedium!.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
