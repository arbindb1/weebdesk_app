import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/arcade/domain/arcade_mode.dart';
import 'arcade_button.dart';

/// Way out of a finished once-a-day round: jumps to the next daily mode.
class NextGameButton extends StatelessWidget {
  const NextGameButton({
    super.key,
    required this.current,
    required this.accent,
  });

  final ArcadeMode current;
  final Color accent;

  static const Map<ArcadeMode, String> _routes = {
    ArcadeMode.dailyDrop: '/arcade/daily-drop',
    ArcadeMode.characterWordle: '/arcade/character-wordle',
    ArcadeMode.connections: '/arcade/connections',
    ArcadeMode.aniGrid: '/arcade/anigrid',
    ArcadeMode.emojiPlot: '/arcade/emoji-plot',
    ArcadeMode.posterSnipe: '/arcade/poster-snipe',
  };

  ArcadeMode get next {
    final modes = _routes.keys.toList();
    return modes[(modes.indexOf(current) + 1) % modes.length];
  }

  @override
  Widget build(BuildContext context) {
    return ArcadeButton(
      key: const Key('next-game'),
      label: 'Next: ${next.label}',
      icon: Icons.arrow_forward_rounded,
      accent: accent,
      onPressed: () => context.pushReplacement(_routes[next]!),
    );
  }
}
