import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_snipe_models.dart';
import 'frame_ticker.dart';

/// Drains over the active round on the server clock: emerald, then amber
/// under 5s, then crimson under 3s.
class RoundTimerBar extends StatelessWidget {
  const RoundTimerBar({super.key, required this.read});

  /// Reads the latest controller state each frame.
  final PosterSnipeMatchState Function() read;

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
        final color = secs < 3
            ? ArcadePalette.slashRed
            : secs < 5
            ? ArcadePalette.dailyDrop
            : ArcadePalette.blindRank;
        return Row(
          spacing: 8,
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
                      color: secs < 3 && active
                          ? ArcadePalette.slashRed
                          : t.ink,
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
