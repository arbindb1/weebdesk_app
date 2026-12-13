import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_section_title.dart';
import '../../../pass_the_bomb/presentation/widgets/bomb_choice_chips.dart';
import '../../application/charades_game_controller.dart';
import '../../domain/charades_settings.dart';
import 'charades_tilt_toggle.dart';

class CharadesSetupView extends StatelessWidget {
  const CharadesSetupView({
    super.key,
    required this.game,
    required this.controller,
    required this.accent,
  });

  final CharadesGameState game;
  final CharadesGameController controller;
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
            'Hold the phone to your forehead. Friends act it out, you guess. '
            'Tilt down when you get it, tilt up to skip.',
            style: context.arcadeText.bodyMedium,
          ),
          const ArcadeSectionTitle('Deck'),
          BombChoiceChips<CharadesCategory>(
            values: CharadesCategory.values,
            selected: game.category,
            labelOf: (c) => c.label,
            accent: accent,
            onSelected: controller.selectCategory,
          ),
          const ArcadeSectionTitle('Difficulty'),
          BombChoiceChips<CharadesDifficulty>(
            values: CharadesDifficulty.values,
            selected: game.difficulty,
            labelOf: (d) => d.label,
            accent: accent,
            onSelected: controller.selectDifficulty,
          ),
          const ArcadeSectionTitle('Round timer'),
          BombChoiceChips<CharadesRoundLength>(
            values: CharadesRoundLength.values,
            selected: game.length,
            labelOf: (l) => l.label,
            accent: accent,
            onSelected: controller.selectLength,
          ),
          CharadesTiltToggle(
            value: game.tiltEnabled,
            accent: accent,
            onChanged: controller.setTilt,
          ),
          const SizedBox(height: 8),
          ArcadeButton(
            key: const Key('charades-start'),
            label: 'Start Round',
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
