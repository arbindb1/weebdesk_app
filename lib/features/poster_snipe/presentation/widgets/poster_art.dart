import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../data/poster_snipe_mock_deck.dart';

/// Offline stand-in poster: bright blocks with the title lettered on it, so
/// it sharpens into readability as the blur steps down.
class PosterArt extends StatelessWidget {
  const PosterArt({super.key, required this.puzzleId});

  final String puzzleId;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final title = PosterSnipeMockDeck.titleOf(puzzleId);
    final fills = [t.malClash, t.arena, t.redFlag, t.tierList, t.dailyDrop];
    Color fill(int i) => fills[(title.length + i) % fills.length];

    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: 240,
        height: 360,
        child: ColoredBox(
          color: fill(0),
          child: Stack(
            children: [
              Positioned(
                top: 24,
                right: 20,
                child: CircleAvatar(radius: 56, backgroundColor: fill(1)),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 120,
                child: ColoredBox(color: fill(2)),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    title.toUpperCase(),
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: context.arcadeText.headlineLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
