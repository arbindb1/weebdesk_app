import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_section_title.dart';
import '../../application/bomb_game_controller.dart';
import '../../domain/bomb_settings.dart';
import 'bomb_choice_chips.dart';

class BombSetupView extends StatelessWidget {
  const BombSetupView({
    super.key,
    required this.game,
    required this.controller,
    required this.accent,
  });

  final BombGameState game;
  final BombGameController controller;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final gutter = context.arcade.gutter;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Answer the prompt, hit PASS, hand over the phone. '
            'Whoever holds it when it blows is out.',
            style: context.arcadeText.bodyMedium,
          ),
          const ArcadeSectionTitle('Pack'),
          BombChoiceChips<BombCategory>(
            values: BombCategory.values,
            selected: game.category,
            labelOf: (c) => c.label,
            accent: accent,
            onSelected: controller.selectCategory,
          ),
          const ArcadeSectionTitle('Difficulty'),
          BombChoiceChips<BombDifficulty>(
            values: BombDifficulty.values,
            selected: game.difficulty,
            labelOf: (d) => d.label,
            accent: accent,
            onSelected: controller.selectDifficulty,
          ),
          const ArcadeSectionTitle('Rounds'),
          BombChoiceChips<BombRounds>(
            values: BombRounds.values,
            selected: game.rounds,
            labelOf: (r) => r.label,
            accent: accent,
            onSelected: controller.selectRounds,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const Key('bomb-start'),
            label: 'Start Game',
            icon: Icons.play_arrow_rounded,
            accent: accent,
            loading: game.loading,
            onPressed: controller.start,
          ),
        ],
      ),
    );
  }
}
