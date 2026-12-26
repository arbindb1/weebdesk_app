import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/anime_fibbage_models.dart';
import 'fibbage_common.dart';

/// `3 → 2 → 1 → BLUFF!` driven by the server phase clock, over the roster.
class FibbageCountdown extends StatelessWidget {
  const FibbageCountdown({super.key, required this.read});

  final FibbageMatchState Function() read;

  @override
  Widget build(BuildContext context) => FibbageTicking(
    builder: (context) {
      final t = context.arcade;
      final text = context.arcadeText;
      final s = read();
      final ms = s.remainingMs;
      final label = ms > 2000
          ? '3'
          : ms > 1000
          ? '2'
          : ms > 0
          ? '1'
          : 'BLUFF!';
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(t.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 18,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (c, a) => ScaleTransition(
                  scale: Tween(begin: 1.5, end: 1.0).animate(a),
                  child: FadeTransition(opacity: a, child: c),
                ),
                child: Text(
                  label,
                  key: ValueKey(label),
                  style: text.displayLarge!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 12,
                children: [
                  for (final p in s.players)
                    SizedBox(
                      width: 72,
                      child: Column(
                        spacing: 4,
                        children: [
                          FibbagePlayerChip(player: p, size: 48),
                          Text(
                            p.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium!.copyWith(color: t.ink),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
