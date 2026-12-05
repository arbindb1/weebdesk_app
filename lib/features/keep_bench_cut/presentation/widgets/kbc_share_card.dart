import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_chip_label.dart';
import '../../application/kbc_controller.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_portrait.dart';
import 'kbc_verdict_badge.dart';

/// 9:16 export of a revealed round: themed trio, stamped photos, verdict.
class KbcShareCard extends StatelessWidget {
  const KbcShareCard({super.key, required this.round});

  final KbcRound round;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    // Sample splits are invented, so their numbers never leave the device.
    final isSample = round.source == KbcStatsSource.sample;
    final verdict = round.verdict;

    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('KEEP · BENCH · CUT', style: text.headlineLarge),
          ),
          const SizedBox(height: 8),
          Center(child: ArcadeChipLabel(round.trio.themeTitle)),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (final role in KbcRole.values)
                for (final (i, c) in round.trio.characters.indexed)
                  if (round.picks[role] == c.id)
                    Expanded(
                      child: _Pick(
                        character: c,
                        slot: i,
                        role: role,
                        percent: isSample
                            ? null
                            : round.stats?[c.id]?.percentFor(role),
                      ),
                    ),
            ],
          ),
          if (verdict != null) ...[
            const SizedBox(height: 20),
            KbcVerdictBadge(verdict: verdict),
            if (isSample) ...[
              const SizedBox(height: 6),
              Text(
                'Offline verdict, based on sample stats',
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({
    required this.character,
    required this.slot,
    required this.role,
    required this.percent,
  });

  final KbcCharacter character;
  final int slot;
  final KbcRole role;
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Column(
      children: [
        SizedBox(
          height: 156,
          width: double.infinity,
          child: KbcPortrait(
            character: character,
            accent: [t.malClash, t.tierList, t.characterWordle][slot],
            role: role,
            forExport: true,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          character.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: text.labelMedium,
        ),
        if (percent != null)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$percent% ${role.pastTense}',
              style: text.labelSmall!.tabular,
            ),
          ),
      ],
    );
  }
}
