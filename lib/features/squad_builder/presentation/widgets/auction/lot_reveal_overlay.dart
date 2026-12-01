import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_art.dart';
import '../../../../../core/ui/arcade_tile.dart';
import '../../../domain/auction_models.dart';

/// Flips up the sold character: photo, name, power level, and the bids.
/// The controller removes it after 1.6s.
class LotRevealOverlay extends StatelessWidget {
  const LotRevealOverlay({super.key, required this.reveal});

  final LotReveal reveal;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final character = reveal.pick.character;
    final rivalBid = reveal.rivalBid == null
        ? 'sealed'
        : '\$${reveal.rivalBid}';

    final card = ArcadeTile(
      filled: true,
      accent: reveal.wonByYou ? t.dailyDrop : t.malClash,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(
                reveal.wonByYou ? Icons.emoji_events_rounded : Icons.block,
                color: t.ink,
              ),
              Text(
                reveal.wonByYou ? 'YOU WIN' : 'RIVAL WINS',
                style: text.titleLarge,
              ),
            ],
          ),
          ArcadeArt(url: character.imageUrl, width: 140, height: 170),
          Text(
            character.name,
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          Text(
            'Power level ${character.powerLevel}',
            style: text.titleMedium!.tabular,
          ),
          Text(
            'You: \$${reveal.yourBid} vs Rival: $rivalBid',
            textAlign: TextAlign.center,
            style: text.titleLarge!.tabular,
          ),
        ],
      ),
    );

    return ColoredBox(
      color: t.canvas.withValues(alpha: 0.94),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(t.gutter),
          // Shrinks as one piece on short screens.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 260,
              child: Semantics(
                liveRegion: true,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(reveal.lotIndex),
                  tween: Tween(begin: pi / 2, end: 0),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  child: card,
                  builder: (context, angle, child) => Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
