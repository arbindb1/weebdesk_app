import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_dotted_rule.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';
import '../../../../community/presentation/share/share_result_button.dart';
import '../../application/charades_game_controller.dart';
import '../../domain/tilt_detector.dart';

/// Score and every card played, in order. Scrolls as one, so it also fits
/// while the screen is still turning back to portrait.
class CharadesSummaryView extends StatelessWidget {
  const CharadesSummaryView({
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
    final text = context.arcadeText;

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
      children: [
        Text(
          '${game.correct} Correct • ${game.passed} Passed',
          textAlign: TextAlign.center,
          style: text.headlineMedium!.tabular,
        ),
        if (game.offline) ...[
          const SizedBox(height: 8),
          const Center(child: ArcadePillTag('Offline deck')),
        ],
        if (game.reward case final reward?) ...[
          const SizedBox(height: 8),
          Wrap(
            key: const Key('charades-reward'),
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              ArcadePillTag('+${reward.xp} XP'),
              ArcadePillTag('+${reward.coins} Coins'),
            ],
          ),
        ],
        const SizedBox(height: 16),
        ShareResultButton(
          game: 'Forehead Charades',
          headline: '${game.correct} correct, ${game.passed} passed',
          accent: accent,
          defaultCaption: 'Got ${game.correct} anime right in one round!',
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          key: const Key('charades-again'),
          label: 'Play Again',
          icon: Icons.replay_rounded,
          accent: accent,
          loading: game.loading,
          onPressed: controller.start,
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          key: const Key('charades-change-deck'),
          label: 'Change Deck',
          accent: accent,
          variant: ArcadeButtonVariant.outline,
          onPressed: game.loading ? null : controller.backToSetup,
        ),
        const SizedBox(height: 16),
        if (game.history.isEmpty)
          Text(
            'No cards played this round.',
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
        for (final play in game.history) ...[
          _PlayRow(play),
          const ArcadeDottedRule(),
        ],
      ],
    );
  }
}

class _PlayRow extends StatelessWidget {
  const _PlayRow(this.play);

  final CharadesPlay play;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final correct = play.action == CharadesAction.correct;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: correct ? t.blindRank : t.arena,
              shape: BoxShape.circle,
              border: t.outline,
            ),
            child: Icon(
              correct ? Icons.check_rounded : Icons.skip_next_rounded,
              size: 20,
              color: t.ink,
              semanticLabel: correct ? 'Correct' : 'Passed',
            ),
          ),
          Expanded(
            child: Text(play.card.label, style: context.arcadeText.titleMedium),
          ),
        ],
      ),
    );
  }
}
