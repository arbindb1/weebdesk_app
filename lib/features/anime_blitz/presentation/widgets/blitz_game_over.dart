import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../application/blitz_controller.dart';
import '../../application/blitz_state.dart';
import 'blitz_game_over_actions.dart';
import 'blitz_result_header.dart';
import 'blitz_share_card.dart';

/// Result header, Play Again / Next Game, the live 9:16 card, then Share.
class BlitzGameOver extends ConsumerWidget {
  const BlitzGameOver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(blitzControllerProvider);
    final t = context.arcade;
    final total = s.questions.length;
    final happy = s.isNewBest || (total > 0 && s.streak * 2 >= total);

    final card = BlitzShareCard(
      streak: s.streak,
      best: s.bestStreak,
      total: total,
      isNewBest: s.isNewBest,
    );

    return Column(
      children: [
        BlitzResultHeader(
          mood: happy ? MascotMood.celebrate : MascotMood.panic,
          end: s.end,
          answer: s.end == BlitzEnd.cleared ? null : s.current?.answer,
          score: s.streak,
          total: total,
          best: s.bestStreak,
          isNewBest: s.isNewBest,
        ),
        const SizedBox(height: 10),
        const BlitzNextActions(),
        const SizedBox(height: 12),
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
        const SizedBox(height: 12),
        BlitzGameOverActions(card: card),
        const SizedBox(height: 8),
      ],
    );
  }
}
