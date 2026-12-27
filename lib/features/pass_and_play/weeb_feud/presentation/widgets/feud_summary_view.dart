import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_dotted_rule.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';
import '../../../../../core/ui/arcade_section_title.dart';
import '../../../../../core/ui/arcade_tile.dart';
import '../../../../community/presentation/share/share_result_button.dart';
import '../../../presentation/party_reward_chips.dart';
import '../../application/weeb_feud_controller.dart';
import '../../application/weeb_feud_state.dart';

class FeudSummaryView extends StatelessWidget {
  const FeudSummaryView({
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
    final text = context.arcadeText;
    final winner = game.winner;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(gutter, 4, gutter, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ArcadeTile(
            filled: true,
            accent: accent,
            child: Column(
              spacing: 6,
              children: [
                Icon(
                  winner == null
                      ? Icons.handshake_rounded
                      : Icons.emoji_events_rounded,
                  size: 40,
                  color: context.arcade.ink,
                ),
                Text(
                  winner == null
                      ? "It's a draw!"
                      : '${game.teamName(winner)} wins!',
                  textAlign: TextAlign.center,
                  style: text.headlineLarge,
                ),
                for (var team = 0; team < 2; team++)
                  Text(
                    '${game.teamName(team)}: ${game.score(team)}',
                    textAlign: TextAlign.center,
                    style: text.titleLarge!.tabular,
                  ),
              ],
            ),
          ),
          PartyRewardChips(game.reward),
          if (game.fastDone)
            Center(child: ArcadePillTag('Fast Money +${game.fastScore}')),
          if (game.canPlayFastMoney)
            ArcadeButton(
              key: const Key('feud-fast-money'),
              label: 'Play Fast Money Finale',
              icon: Icons.bolt_rounded,
              accent: context.arcade.dailyDrop,
              onPressed: controller.startFastMoney,
            ),
          if (game.offline) const Center(child: ArcadePillTag('Offline deck')),
          const ArcadeSectionTitle('Round by round'),
          ArcadeTile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (final (i, result) in game.results.indexed) ...[
                  if (i > 0) const ArcadeDottedRule(),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Round ${i + 1}'
                              '${result.multiplier > 1 ? ' · ${result.multiplier}x' : ''}'
                              '${result.stolen ? ' · Stolen' : ''}',
                              style: text.titleSmall,
                            ),
                            Text(result.prompt, style: text.bodySmall),
                            Text(
                              game.teamName(result.team),
                              style: text.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '+${result.points}',
                        style: text.titleLarge!.tabular,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          ShareResultButton(
            game: 'Weeb Feud',
            headline: winner == null
                ? 'Ended in a draw'
                : '${game.teamName(winner)} won',
            detail:
                '${game.teamName(0)} ${game.score(0)} - '
                '${game.score(1)} ${game.teamName(1)}',
            accent: accent,
            defaultCaption: winner == null
                ? 'Weeb Feud ended in a draw. Rivalry unresolved.'
                : '${game.teamName(winner)} just won Weeb Feud!',
          ),
          ArcadeButton(
            key: const Key('feud-rematch'),
            label: 'Rematch',
            icon: Icons.replay_rounded,
            accent: accent,
            loading: game.loading,
            onPressed: controller.start,
          ),
          ArcadeButton(
            key: const Key('feud-new-setup'),
            label: 'Change Teams & Pack',
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            onPressed: controller.quit,
          ),
        ],
      ),
    );
  }
}
