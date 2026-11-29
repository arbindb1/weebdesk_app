import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/combo_flame.dart';

/// Live run length, with the personal best underneath.
class StreakCounter extends StatelessWidget {
  const StreakCounter({super.key, required this.streak, required this.best});

  final int streak;
  final int best;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Semantics(
      liveRegion: true,
      label: 'Streak $streak, best $best',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              '$streak',
              key: ValueKey(streak),
              style: text.headlineMedium!.copyWith(color: t.ink).tabular,
            ),
          ),
          Text('BEST $best', style: text.labelSmall!.tabular),
          ComboFlame(combo: streak),
        ],
      ),
    );
  }
}
