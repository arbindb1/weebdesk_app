import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/domain/poster_snipe_models.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../domain/anime_blitz_models.dart';

/// 8s drain on the server clock: cyan/emerald, amber under 3.5s, then
/// pulsing crimson under 2.0s, with a 0.1s readout.
class BlitzTimerBar extends StatelessWidget {
  const BlitzTimerBar({super.key, required this.read});

  /// Reads the latest controller state each frame.
  final AnimeBlitzMatchState Function() read;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return FrameTicker(
      builder: (context) {
        final s = read();
        final active = s.phase == PosterSnipePhase.roundActive;
        final ms = active ? s.remainingMs : 0;
        final secs = ms / 1000;
        final left = active ? 1 - s.phaseProgress : 0.0;
        final urgent = active && secs < 2.0;
        var color = secs < 3.5 && active
            ? ArcadePalette.dailyDrop
            : ArcadePalette.blindRank;
        if (urgent) {
          final pulse = 0.65 + 0.35 * math.sin(ms / 70);
          color = ArcadePalette.slashRed.withValues(alpha: pulse);
        }
        return Row(
          spacing: 8,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: t.pillRadius,
                child: Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: t.surface,
                    border: Border.all(color: t.ink, width: 2),
                    borderRadius: t.pillRadius,
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: left.clamp(0.0, 1.0),
                    child: ColoredBox(color: color),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 46,
              child: Text(
                '${secs.toStringAsFixed(1)}s',
                textAlign: TextAlign.end,
                style: text.labelLarge!
                    .copyWith(
                      color: urgent ? ArcadePalette.slashRed : t.ink,
                      fontWeight: FontWeight.w800,
                    )
                    .tabular,
              ),
            ),
          ],
        );
      },
    );
  }
}
