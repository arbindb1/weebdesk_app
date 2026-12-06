import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../application/blitz_controller.dart';
import '../../application/blitz_state.dart';

/// Mascot, headline, final score and persisted best streak.
class BlitzResultHeader extends StatelessWidget {
  const BlitzResultHeader({
    super.key,
    required this.mood,
    required this.end,
    required this.answer,
    required this.score,
    required this.total,
    required this.best,
    required this.isNewBest,
  });

  final MascotMood mood;
  final BlitzEnd? end;
  final String? answer;
  final int score;
  final int total;
  final int best;
  final bool isNewBest;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final headline = switch (end) {
      BlitzEnd.cleared => 'PERFECT RUN!',
      BlitzEnd.timeout => "TIME'S UP!",
      _ => 'WRONG!',
    };

    return Row(
      children: [
        MascotAvatar(mood: mood, size: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(headline, style: text.headlineMedium),
              ),
              Text(
                'Score $score/$total · Best ${isNewBest ? '$best NEW!' : best}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium!.tabular,
              ),
              if (answer != null)
                Text(
                  'It was $answer',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium!.copyWith(color: t.inkMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Play Again + Next Game, one tap each, right above the share card.
class BlitzNextActions extends ConsumerWidget {
  const BlitzNextActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    return Row(
      children: [
        Expanded(
          child: ArcadeButton(
            key: const Key('blitz-play-again'),
            label: 'Play Again',
            icon: Icons.replay_rounded,
            accent: t.posterSnipe,
            onPressed: ref.read(blitzControllerProvider.notifier).replay,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NextGameButton(
            current: ArcadeMode.animeBlitz,
            accent: t.dailyDrop,
          ),
        ),
      ],
    );
  }
}
