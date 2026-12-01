import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../application/blitz_controller.dart';
import '../../application/blitz_state.dart';
import 'blitz_game_over_actions.dart';
import 'blitz_share_card.dart';

/// Result headline, live 9:16 card preview, Share + Replay.
class BlitzGameOver extends ConsumerWidget {
  const BlitzGameOver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(blitzControllerProvider);
    final t = context.arcade;
    final text = context.arcadeText;

    final headline = switch (s.end) {
      BlitzEnd.cleared => 'PERFECT RUN!',
      BlitzEnd.timeout => "TIME'S UP!",
      _ => 'WRONG!',
    };
    final answer = s.end == BlitzEnd.cleared ? null : s.current?.answer;
    final card = BlitzShareCard(
      streak: s.streak,
      best: s.bestStreak,
      total: s.questions.length,
      isNewBest: s.isNewBest,
    );

    return Column(
      children: [
        const SizedBox(height: 8),
        Text(headline, style: text.displaySmall, textAlign: TextAlign.center),
        if (answer != null) ...[
          const SizedBox(height: 4),
          Text(
            'It was $answer',
            textAlign: TextAlign.center,
            style: text.titleMedium!.copyWith(color: t.inkMuted),
          ),
        ],
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: t.borderRadius,
                  border: t.outline,
                  boxShadow: t.hardShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(t.radius - t.borderWidth),
                  child: FittedBox(child: ShareCardFrame(child: card)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        BlitzGameOverActions(card: card),
        const SizedBox(height: 8),
      ],
    );
  }
}
