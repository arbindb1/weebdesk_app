import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_section_title.dart';
import '../../../forehead_charades/presentation/widgets/charades_player_stepper.dart';
import '../../application/bomb_game_controller.dart';
import '../../domain/bomb_pack.dart';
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
          Consumer(
            builder: (context, ref, _) {
              final packs =
                  ref.watch(bombPacksProvider).valueOrNull ?? BombPack.defaults;
              final selected = packs.firstWhere(
                (p) => p.slug == game.pack,
                orElse: () => packs.first,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  BombChoiceChips<String>(
                    values: [for (final p in packs) p.slug],
                    selected: selected.slug,
                    labelOf: (slug) =>
                        packs.firstWhere((p) => p.slug == slug).name,
                    accent: accent,
                    onSelected: controller.selectPack,
                  ),
                  Text(
                    selected.description,
                    style: context.arcadeText.bodySmall,
                  ),
                ],
              );
            },
          ),
          CharadesPlayerStepper(
            keyPrefix: 'bomb',
            value: game.players,
            accent: accent,
            onChanged: controller.setPlayers,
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
