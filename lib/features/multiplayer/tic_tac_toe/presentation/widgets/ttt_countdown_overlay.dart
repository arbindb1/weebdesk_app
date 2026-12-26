import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../domain/tic_tac_toe_models.dart';
import 'ttt_mark_badge.dart';

/// 3 → 2 → 1 → GRID! over both players and their marks before turn 1.
class TttCountdownOverlay extends StatelessWidget {
  const TttCountdownOverlay({super.key, required this.read});

  final TicTacToeMatchState Function() read;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ColoredBox(
      color: t.ink.withValues(alpha: 0.88),
      child: FrameTicker(
        builder: (context) {
          final s = read();
          final room = s.room!;
          final secs = (s.remainingMs / 1000).ceil();
          final label = secs <= 0 ? 'GRID!' : '${secs.clamp(1, 3)}';
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 18,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    for (final p in [room.me, room.opponent])
                      if (p != null)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                MascotAvatar(
                                  loadout: p.mascotLoadout,
                                  size: 64,
                                  circular: true,
                                ),
                                Positioned(
                                  right: -6,
                                  bottom: -6,
                                  child: TttMarkBadge(
                                    mark: s.markOf(p.progressionId),
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              width: 96,
                              child: Text(
                                p.isMe ? '${p.displayName} (you)' : p.displayName,
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelMedium!.copyWith(
                                  color: t.surface,
                                ),
                              ),
                            ),
                          ],
                        ),
                  ],
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween(begin: 1.6, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    style: text.displayMedium!.copyWith(
                      color: secs <= 0 ? ArcadePalette.dailyDrop : t.surface,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
