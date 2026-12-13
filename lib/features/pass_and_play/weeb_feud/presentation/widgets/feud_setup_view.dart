import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_section_title.dart';
import '../../../pass_the_bomb/presentation/widgets/bomb_choice_chips.dart';
import '../../application/weeb_feud_controller.dart';
import '../../application/weeb_feud_state.dart';
import '../../domain/weeb_feud_settings.dart';

class FeudSetupView extends StatelessWidget {
  const FeudSetupView({
    super.key,
    required this.game,
    required this.controller,
    required this.accent,
  });

  final WeebFeudState game;
  final WeebFeudController controller;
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
            'One host, two teams. Guess the top survey answers. '
            'Three strikes and the other team can steal the pot.',
            style: context.arcadeText.bodyMedium,
          ),
          const ArcadeSectionTitle('Teams'),
          for (var team = 0; team < 2; team++)
            _TeamField(
              key: Key('feud-team-$team'),
              label: 'Team ${team + 1} name',
              initial: game.teamNames[team],
              hint: kFeudDefaultTeamNames[team],
              onChanged: (name) => controller.setTeamName(team, name),
            ),
          const ArcadeSectionTitle('Category'),
          BombChoiceChips<FeudCategory>(
            values: FeudCategory.values,
            selected: game.category,
            labelOf: (c) => c.label,
            accent: accent,
            onSelected: controller.selectCategory,
          ),
          const ArcadeSectionTitle('Difficulty'),
          BombChoiceChips<FeudDifficulty>(
            values: FeudDifficulty.values,
            selected: game.difficulty,
            labelOf: (d) => d.label,
            accent: accent,
            onSelected: controller.selectDifficulty,
          ),
          const ArcadeSectionTitle('Rounds'),
          BombChoiceChips<FeudRounds>(
            values: FeudRounds.values,
            selected: game.rounds,
            labelOf: (r) => r.label,
            accent: accent,
            onSelected: controller.selectRounds,
          ),
          Text(
            'The last round scores double.',
            style: context.arcadeText.bodySmall,
          ),
          ArcadeButton(
            key: const Key('feud-start'),
            label: 'Start Match',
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

class _TeamField extends StatefulWidget {
  const _TeamField({
    super.key,
    required this.label,
    required this.initial,
    required this.hint,
    required this.onChanged,
  });

  final String label;
  final String initial;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<_TeamField> createState() => _TeamFieldState();
}

class _TeamFieldState extends State<_TeamField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _text,
      onChanged: widget.onChanged,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(20)],
      style: context.arcadeText.titleMedium,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
      ),
    );
  }
}
