import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/mal_clash_controller.dart';
import '../../domain/clash_round.dart';
import 'stat_compare_card.dart';
import 'vs_badge.dart';

/// Vertical split: known stat on top, hidden stat below, VS on the seam.
class ClashSplit extends StatelessWidget {
  const ClashSplit({
    super.key,
    required this.run,
    required this.onGuess,
    required this.onResults,
  });

  final ClashRunState run;
  final ValueChanged<ClashGuess> onGuess;
  final VoidCallback onResults;

  @override
  Widget build(BuildContext context) {
    final round = run.round!;
    final result = run.result;
    const clearance = VsBadge.size / 2 + 4;

    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            Expanded(
              child: StatCompareCard(
                key: const Key('mal-clash-left'),
                anime: round.left,
                stat: round.stat,
                value: result?.leftValue ?? round.left.value,
                padding: const EdgeInsets.only(top: 8, bottom: clearance),
              ),
            ),
            Expanded(
              child: StatCompareCard(
                key: const Key('mal-clash-right'),
                anime: round.right,
                stat: round.stat,
                value: result?.rightValue,
                correct: result?.correct,
                padding: const EdgeInsets.only(top: clearance, bottom: 12),
                actions: _actions(context),
              ),
            ),
          ],
        ),
        const VsBadge(),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final accent = context.arcade.malClash;
    if (run.phase == ClashPhase.over) {
      return ArcadeButton(
        key: const Key('mal-clash-results'),
        label: 'Results',
        icon: Icons.emoji_events_outlined,
        accent: accent,
        onPressed: onResults,
      );
    }

    final enabled = run.phase == ClashPhase.guessing;
    Widget button(ClashGuess guess, String label, IconData icon) => Expanded(
      child: ArcadeButton(
        key: Key('mal-clash-${guess.name}'),
        label: label,
        icon: icon,
        accent: accent,
        variant: guess == ClashGuess.higher
            ? ArcadeButtonVariant.filled
            : ArcadeButtonVariant.outline,
        onPressed: enabled ? () => onGuess(guess) : null,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (run.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              run.error!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.arcadeText.labelMedium,
            ),
          ),
        Row(
          children: [
            button(ClashGuess.higher, 'Higher', Icons.arrow_upward),
            const SizedBox(width: 12),
            button(ClashGuess.lower, 'Lower', Icons.arrow_downward),
          ],
        ),
      ],
    );
  }
}
