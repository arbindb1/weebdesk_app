import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../domain/the_floor_models.dart';
import 'floor_clock_hud.dart' show floorClockLabel;

/// 3 → 2 → 1 → DUEL! over both players before card #1.
class FloorCountdownOverlay extends StatelessWidget {
  const FloorCountdownOverlay({super.key, required this.read});

  final TheFloorMatchState Function() read;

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
          final label = secs <= 0 ? 'DUEL!' : '${secs.clamp(1, 3)}';
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                Text(
                  s.category?.label ?? 'The Floor',
                  textAlign: TextAlign.center,
                  style: text.headlineSmall!.copyWith(
                    color: ArcadePalette.dailyDrop,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 20,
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
                            Text(
                              floorClockLabel(s.startingClockMs),
                              style: text.titleMedium!
                                  .copyWith(
                                    color: t.surface,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'monospace',
                                  )
                                  .tabular,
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
