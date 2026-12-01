import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../application/kbc_controller.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_role_style.dart';
import 'kbc_split_bar.dart';

/// 9:16 export of a revealed round, listed Keep, Bench, Cut.
class KbcShareCard extends StatelessWidget {
  const KbcShareCard({super.key, required this.round});

  final KbcRound round;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    // Sample splits are invented, so they never leave the device.
    final showStats = round.source != KbcStatsSource.sample;

    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'KEEP · BENCH · CUT',
            textAlign: TextAlign.center,
            style: text.headlineLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'What would you do?',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          const SizedBox(height: 16),
          for (final role in KbcRole.values)
            for (final character in round.trio.characters)
              if (round.picks[role] == character.id)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: showStats ? t.surface : role.fill(t),
                    border: t.outline,
                    borderRadius: t.borderRadius,
                    boxShadow: t.hardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        character.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineSmall,
                      ),
                      Text(
                        character.anime,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      if (showStats)
                        KbcSplitBar(
                          role: role,
                          percent: round.stats?[character.id]?.percentFor(role),
                        )
                      else
                        Row(
                          children: [
                            Icon(role.icon, size: 18, color: t.ink),
                            const SizedBox(width: 6),
                            Text(
                              role.pastTense.toUpperCase(),
                              style: text.labelLarge,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}
