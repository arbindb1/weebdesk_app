import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_section_title.dart';
import '../../../pass_the_bomb/presentation/widgets/bomb_choice_chips.dart';
import '../../application/charades_game_controller.dart';
import '../../domain/charades_settings.dart';
import 'charades_deck_picker.dart';
import 'charades_player_stepper.dart';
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
            'Tilt down or swipe right when you get it, tilt up or swipe left '
            'to pass.',
            style: context.arcadeText.bodyMedium,
          ),
          const ArcadeSectionTitle('Deck'),
          CharadesDeckPicker(
            selected: game.deckSlug,
            accent: accent,
            onSelected: controller.selectDeck,
          ),
          const ArcadeSectionTitle('Round timer'),
          BombChoiceChips<CharadesRoundLength>(
            values: CharadesRoundLength.values,
            selected: game.length,
            labelOf: (l) => l.label,
            accent: accent,
            onSelected: controller.selectLength,
          ),
          CharadesPlayerStepper(
            value: game.players,
            accent: accent,
            onChanged: controller.setPlayers,
          ),
          CharadesControlToggle(
            title: 'Tilt Controls',
            hint: 'Screen taps always work as a backup.',
            switchKey: const Key('charades-tilt'),
            value: game.tiltEnabled,
            accent: accent,
            onChanged: controller.setTilt,
          ),
          CharadesControlToggle(
            title: 'Swipe Controls',
            hint: 'Right is correct, left is pass.',
            switchKey: const Key('charades-swipe'),
            value: game.swipeEnabled,
            accent: accent,
            onChanged: controller.setSwipe,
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
