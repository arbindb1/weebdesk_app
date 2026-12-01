import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/squad_scenario.dart';
import 'squad_portrait.dart';

/// 9:16 "My $15 Squad" card body; render inside a [ShareCardFrame].
class SquadShareCard extends StatelessWidget {
  const SquadShareCard({
    super.key,
    required this.scenarioTitle,
    required this.picks,
  });

  final String scenarioTitle;
  final List<SquadCharacter> picks;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final spent = picks.fold(0, (sum, c) => sum + c.price);

    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'MY \$$kSquadBudget SQUAD',
            textAlign: TextAlign.center,
            style: text.displayMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '$scenarioTitle · spent \$$spent',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall,
          ),
          const SizedBox(height: 12),
          // Fixed five slots so short squads keep the same row height.
          for (var i = 0; i < kSquadSize; i++)
            Expanded(
              child: i < picks.length
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _SquadSlot(character: picks[i], fill: t.surface),
                    )
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}

class _SquadSlot extends StatelessWidget {
  const _SquadSlot({required this.character, required this.fill});

  final SquadCharacter character;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: fill,
        border: t.outline,
        borderRadius: t.borderRadius,
      ),
      child: Row(
        children: [
          SquadPortrait(character: character),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              character.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.arcadeText.titleMedium,
            ),
          ),
          Text(
            '\$${character.price}',
            style: context.arcadeText.headlineSmall!.tabular,
          ),
        ],
      ),
    );
  }
}
