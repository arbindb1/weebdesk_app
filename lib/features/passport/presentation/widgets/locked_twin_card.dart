import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/passport_stats.dart';

/// Curiosity state: a silhouetted twin until enough modes are played.
class LockedTwinCard extends StatelessWidget {
  const LockedTwinCard({super.key, required this.stats, this.onPlayNext});

  final PassportStats stats;
  final VoidCallback? onPlayNext;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final left = stats.modesToReveal;

    return ArcadeTile(
      key: const Key('guild-locked-card'),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 150,
            decoration: BoxDecoration(
              color: t.tierList,
              borderRadius: BorderRadius.circular(t.radius - 4),
              border: Border.all(color: t.ink, width: t.borderWidth),
              boxShadow: t.hardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Icon(Icons.person_rounded, size: 150, color: t.ink),
                Positioned(
                  top: 8,
                  child: Text('?', style: text.displayMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'PLAY $left MORE ${left == 1 ? 'MODE' : 'MODES'} TO REVEAL YOUR ANIME TWIN',
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            '${stats.stampCount}/${stats.stampTotal} stamped',
            style: text.bodySmall!.tabular,
          ),
          const SizedBox(height: 16),
          ArcadeButton(
            key: const Key('guild-play-next'),
            label: 'Play Next Mode',
            icon: Icons.play_arrow_rounded,
            accent: t.dailyDrop,
            onPressed: onPlayNext,
          ),
        ],
      ),
    );
  }
}
