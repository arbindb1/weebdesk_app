import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/fx/arcade_fx.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../application/weeb_feud_controller.dart';
import '../../application/weeb_feud_state.dart';

/// The host's buttons for the current phase, pinned under the board.
class FeudHostControls extends StatelessWidget {
  const FeudHostControls({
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: switch (game.phase) {
        FeudPhase.faceOff => _faceOff(context),
        FeudPhase.playing => _playing(context),
        FeudPhase.steal => _steal(context),
        FeudPhase.roundOver => _roundOver(context),
        FeudPhase.setup || FeudPhase.summary || FeudPhase.fastMoney => const [],
      },
    );
  }

  List<Widget> _faceOff(BuildContext context) => [
    Text(
      'Face-off: who takes the board?',
      textAlign: TextAlign.center,
      style: context.arcadeText.titleMedium,
    ),
    Row(
      spacing: 10,
      children: [
        for (var team = 0; team < 2; team++)
          Expanded(
            child: ArcadeButton(
              key: Key('feud-control-$team'),
              label: 'Team ${team + 1} Controls',
              accent: accent,
              onPressed: () => controller.takeControl(team),
            ),
          ),
      ],
    ),
  ];

  List<Widget> _playing(BuildContext context) => [
    Row(
      spacing: 10,
      children: [
        _StrikeBar(game.strikes),
        Expanded(
          child: ArcadeButton(
            key: const Key('feud-strike'),
            label: 'STRIKE!',
            accent: context.arcade.slashRed,
            onPressed: () {
              ArcadeFx.miss(context);
              controller.strike();
            },
          ),
        ),
      ],
    ),
  ];

  List<Widget> _steal(BuildContext context) {
    final t = context.arcade;
    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: t.dailyDrop,
          borderRadius: t.borderRadius,
          border: t.outline,
        ),
        child: Column(
          children: [
            Text('STEAL CHANCE!', style: context.arcadeText.headlineSmall),
            Text(
              '${game.teamName(game.activeTeam!)} gets one guess',
              textAlign: TextAlign.center,
              style: context.arcadeText.titleSmall,
            ),
          ],
        ),
      ),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: ArcadeButton(
              key: const Key('feud-steal-yes'),
              label: 'Steal Succeeded',
              icon: Icons.check_rounded,
              accent: accent,
              onPressed: controller.stealSucceeded,
            ),
          ),
          Expanded(
            child: ArcadeButton(
              key: const Key('feud-steal-no'),
              label: 'Steal Failed',
              icon: Icons.close_rounded,
              accent: accent,
              variant: ArcadeButtonVariant.outline,
              onPressed: controller.stealFailed,
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _roundOver(BuildContext context) {
    final result = game.results.last;
    final allShown = game.showAll || game.boardCleared;
    return [
      Text(
        '${game.teamName(result.team)} banks +${result.points} pts'
        '${result.stolen ? ' (stolen!)' : ''}',
        textAlign: TextAlign.center,
        style: context.arcadeText.titleLarge,
      ),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: ArcadeButton(
              key: const Key('feud-reveal-rest'),
              label: 'Reveal Remaining',
              accent: accent,
              variant: ArcadeButtonVariant.outline,
              onPressed: allShown ? null : controller.revealRemaining,
            ),
          ),
          Expanded(
            child: ArcadeButton(
              key: const Key('feud-next'),
              label: game.isFinalRound ? 'See Final Results' : 'Next Round',
              accent: accent,
              onPressed: controller.nextRound,
            ),
          ),
        ],
      ),
    ];
  }
}

/// Three strike boxes; used ones fill red with an ink X.
class _StrikeBar extends StatelessWidget {
  const _StrikeBar(this.strikes);

  final int strikes;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      container: true,
      label: '$strikes of ${WeebFeudState.maxStrikes} strikes',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var i = 0; i < WeebFeudState.maxStrikes; i++)
            Container(
              key: Key(i < strikes ? 'feud-strike-used-$i' : 'feud-strike-$i'),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: i < strikes ? t.slashRed : t.surface,
                borderRadius: BorderRadius.circular(8),
                border: t.outline,
              ),
              child: Icon(
                Icons.close_rounded,
                size: 22,
                color: i < strikes ? t.ink : t.divider,
              ),
            ),
        ],
      ),
    );
  }
}
