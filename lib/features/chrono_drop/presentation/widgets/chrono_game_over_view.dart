import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_chip_label.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../application/chrono_drop_state.dart';
import 'chrono_timeline_card.dart';

/// Result: score, card preview (same widget as the export), Replay,
/// Save + Share.
class ChronoGameOverView extends StatelessWidget {
  const ChronoGameOverView({
    super.key,
    required this.run,
    required this.onReplay,
  });

  final ChronoDropState run;
  final VoidCallback onReplay;

  static const double previewHeight = 320;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    // `dealt` is only left over when the run ended on a miss.
    final missed = run.dealt;
    final card = ChronoTimelineCard(
      timeline: run.timeline!,
      streak: run.streak,
      missed: missed,
    );

    return ListView(
      key: const Key('chrono-result'),
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      children: [
        Text(
          run.clearedDeck ? 'DECK CLEARED!' : 'GAME OVER',
          style: text.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Streak ${run.streak} · Best ${run.best}',
          style: text.titleMedium!.tabular,
        ),
        if (missed != null) ...[
          const SizedBox(height: 4),
          Text(
            '${missed.title} aired in ${missed.released}.',
            style: text.bodyMedium,
          ),
        ],
        if (run.isNewBest) ...[
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: ArcadeChipLabel('New personal best'),
          ),
        ],
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('chrono-replay'),
          label: run.clearedDeck ? 'Next' : 'Try again',
          icon: run.clearedDeck ? Icons.arrow_forward_rounded : Icons.replay,
          accent: t.chronoDrop,
          onPressed: onReplay,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: previewHeight,
          child: Center(
            child: Container(
              // Padding keeps the card from painting over its outline.
              padding: EdgeInsets.all(t.borderWidth),
              decoration: BoxDecoration(
                color: t.canvas,
                border: t.outline,
                boxShadow: t.hardShadow,
              ),
              child: FittedBox(child: ShareCardFrame(child: card)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        CardExportButtons(
          card: card,
          filePrefix: 'chrono_drop',
          accent: t.chronoDrop,
        ),
      ],
    );
  }
}
