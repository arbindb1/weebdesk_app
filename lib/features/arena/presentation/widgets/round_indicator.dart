import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/arena_run_state.dart';

/// `QUARTERFINALS 2/4` over one segment per matchup in the round.
class RoundIndicator extends StatelessWidget {
  const RoundIndicator({super.key, required this.run});

  final ArenaRunState run;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          run.roundLabel.toUpperCase(),
          key: const Key('arena-round'),
          style: context.arcadeText.titleLarge!.tabular,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Row(
          spacing: 4,
          children: [
            for (final (i, match) in run.rounds.last.indexed)
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: match.winnerId != null ? t.arena : null,
                    border: Border.all(
                      color: i == run.matchIndex ? t.arena : t.paperMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
