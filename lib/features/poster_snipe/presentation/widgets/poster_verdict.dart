import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/poster_snipe_result.dart';

/// Mascot reaction beside the tilted rank stamp.
class PosterVerdict extends StatelessWidget {
  const PosterVerdict({super.key, required this.won, required this.guessCount});

  final bool won;
  final int guessCount;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MascotAvatar(mood: won ? MascotMood.celebrate : MascotMood.panic),
        const SizedBox(width: 16),
        Flexible(
          child: Transform.rotate(
            angle: -0.04,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: won ? t.posterSnipe : t.redFlag,
                borderRadius: t.borderRadius,
                border: t.outline,
                boxShadow: t.hardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      posterRankStamp(won: won, guessCount: guessCount),
                      key: const Key('poster-stamp'),
                      style: text.titleLarge!.tabular,
                    ),
                  ),
                  Text(
                    won ? 'Sniped it' : 'It got away',
                    style: text.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
