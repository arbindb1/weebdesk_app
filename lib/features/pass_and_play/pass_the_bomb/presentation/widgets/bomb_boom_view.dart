import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';
import '../../../../../core/ui/arcade_tile.dart';
import '../../../../progression/presentation/match_reward_recorder.dart';
import '../../application/bomb_game_controller.dart';

/// Impact flash, the guilty prompt, and what to do next.
class BombBoomView extends StatefulWidget {
  const BombBoomView({
    super.key,
    required this.game,
    required this.accent,
    required this.onNext,
    required this.onChangePack,
    required this.onExit,
  });

  final BombGameState game;
  final Color accent;
  final VoidCallback onNext;
  final VoidCallback onChangePack;
  final VoidCallback onExit;

  @override
  State<BombBoomView> createState() => _BombBoomViewState();
}

class _BombBoomViewState extends State<BombBoomView>
    with SingleTickerProviderStateMixin {
  // Also the grace period for the buttons, so it runs with animations off too.
  late final AnimationController _impact = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    animationBehavior: AnimationBehavior.preserve,
  )..forward();

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _impact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final game = widget.game;
    final still = MediaQuery.disableAnimationsOf(context);
    final survived = game.passes == 1 ? '1 pass' : '${game.passes} passes';

    final content = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(t.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'BOOM!',
                  style: text.displayLarge!.copyWith(fontSize: 96),
                ),
              ),
              Text(
                game.roundLabel,
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
              ArcadeTile(
                filled: true,
                accent: t.redFlag,
                child: Column(
                  spacing: 8,
                  children: [
                    Text('Caught holding it on', style: text.titleSmall),
                    Text(
                      game.prompt!.prompt,
                      textAlign: TextAlign.center,
                      style: text.headlineLarge,
                    ),
                  ],
                ),
              ),
              Text(
                '$survived survived this round',
                textAlign: TextAlign.center,
                style: text.titleLarge,
              ),
              if (game.offline)
                const Center(child: ArcadePillTag('Offline deck')),
              // Pays out once the whole game is done (every boom if endless).
              if (game.isFinalRound || game.rounds.count == null)
                MatchRewardRecorder(
                  key: ValueKey('bomb-reward-${game.serial}'),
                  source: 'pass_the_bomb',
                  won: true,
                  score: game.passes,
                  roundsPlayed: game.round,
                  metadata: {'rounds': game.rounds.count ?? game.round},
                ),
              const SizedBox(height: 8),
              // Stops a last-second PASS tap from skipping this screen.
              AnimatedBuilder(
                animation: _impact,
                builder: (context, child) =>
                    IgnorePointer(ignoring: !_impact.isCompleted, child: child),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    ArcadeButton(
                      key: const Key('bomb-next'),
                      label: game.isFinalRound ? 'Play Again' : 'Next Round',
                      icon: game.isFinalRound
                          ? Icons.replay_rounded
                          : Icons.arrow_forward_rounded,
                      accent: widget.accent,
                      onPressed: widget.onNext,
                    ),
                    ArcadeButton(
                      key: const Key('bomb-change-pack'),
                      label: 'Change Pack',
                      accent: widget.accent,
                      variant: ArcadeButtonVariant.outline,
                      onPressed: widget.onChangePack,
                    ),
                    ArcadeButton(
                      key: const Key('bomb-exit'),
                      label: 'Exit',
                      accent: widget.accent,
                      variant: ArcadeButtonVariant.outline,
                      onPressed: widget.onExit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (still) return content;

    return AnimatedBuilder(
      animation: _impact,
      child: content,
      builder: (context, child) {
        final left = 1 - _impact.value;
        final dx = sin(_impact.value * pi * 12) * 18 * left * left;
        return Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(offset: Offset(dx, 0), child: child),
            IgnorePointer(
              child: ColoredBox(
                color: t.redFlag.withValues(alpha: pow(left, 3).toDouble()),
              ),
            ),
          ],
        );
      },
    );
  }
}
