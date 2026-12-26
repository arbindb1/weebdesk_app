import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../domain/anime_blitz_models.dart';

/// 3 → 2 → 1 → BLITZ! over both players before question 1.
class BlitzCountdownOverlay extends StatelessWidget {
  const BlitzCountdownOverlay({super.key, required this.read});

  final AnimeBlitzMatchState Function() read;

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
          final label = secs <= 0 ? 'BLITZ!' : '${secs.clamp(1, 3)}';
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
                          spacing: 4,
                          children: [
                            MascotAvatar(
                              loadout: p.mascotLoadout,
                              size: 64,
                              circular: true,
                            ),
                            SizedBox(
                              width: 96,
                              child: Text(
                                p.displayName,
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
