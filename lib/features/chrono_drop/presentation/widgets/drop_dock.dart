import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/chrono_drop_state.dart';
import '../../domain/chrono_timeline.dart';
import 'dealt_card.dart';

/// Bottom area: the dealt card plus BEFORE / AFTER, or the gap hint.
class DropDock extends StatelessWidget {
  const DropDock({super.key, required this.run, required this.onSide});

  final ChronoDropState run;
  final ValueChanged<ChronoSide> onSide;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final card = run.dealt;
    final open = run.phase == ChronoPhase.guessing;
    final anchor = run.timeline!.anchor;

    return Container(
      padding: EdgeInsets.fromLTRB(t.gutter, 10, t.gutter, 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: t.ink, width: t.borderWidth),
        ),
      ),
      child: card == null
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator(color: t.ink)),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DealtCard(anime: card, correct: run.correct),
                const SizedBox(height: 6),
                Text(
                  run.usesGaps
                      ? 'Tap the gap on the timeline where it belongs.'
                      : 'Before or after the pinned card (${anchor.released})?',
                  textAlign: TextAlign.center,
                  style: text.labelMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!run.usesGaps) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final side in ChronoSide.values) ...[
                        if (side != ChronoSide.values.first)
                          const SizedBox(width: 10),
                        Expanded(
                          child: ArcadeButton(
                            key: Key('chrono-${side.name}'),
                            label: side.name.toUpperCase(),
                            icon: side == ChronoSide.before
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            accent: t.chronoDrop,
                            onPressed: open ? () => onSide(side) : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
