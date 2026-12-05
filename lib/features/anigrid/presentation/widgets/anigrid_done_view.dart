import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../../core/ui/arcade_tile.dart';

/// Today's grid was finished in an earlier app run.
class AniGridDoneView extends StatelessWidget {
  const AniGridDoneView({
    super.key,
    required this.bestScore,
    required this.streak,
  });

  final int bestScore;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(t.gutter),
        child: ArcadeTile(
          key: const Key('anigrid-done-today'),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: t.aniGrid,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.ink, width: t.borderWidth),
                  ),
                  child: Icon(Icons.check_rounded, size: 36, color: t.ink),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'GRID DONE TODAY',
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Best Rarity Score $bestScore  ·  Streak $streak',
                textAlign: TextAlign.center,
                style: text.titleMedium!.tabular,
              ),
              const SizedBox(height: 4),
              Text(
                'A fresh grid drops at midnight.',
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              NextGameButton(current: ArcadeMode.aniGrid, accent: t.aniGrid),
            ],
          ),
        ),
      ),
    );
  }
}
