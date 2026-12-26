import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/anime_fibbage_models.dart';
import 'fibbage_bluff_pad.dart';
import 'fibbage_common.dart';

/// Anonymous bluff cards. Your own lie is locked; tapping another votes.
class FibbageVotingList extends StatelessWidget {
  const FibbageVotingList({super.key, required this.s, required this.onVote});

  final FibbageMatchState s;
  final ValueChanged<String> onVote;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final done = s.votedProgressionIds.length;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      children: [
        if (s.prompt != null)
          FibbagePromptCard(prompt: s.prompt!, compact: true),
        const SizedBox(height: 10),
        Text(
          'Pick the TRUTH — avoid your friends\' lies!',
          textAlign: TextAlign.center,
          style: text.labelLarge!.copyWith(
            color: t.inkMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        for (final c in s.choices) ...[
          _BluffCard(
            choice: c,
            mine: c.choiceId == s.myLieChoiceId,
            voted: c.choiceId == s.myVoteChoiceId,
            enabled: !s.hasVoted && c.choiceId != s.myLieChoiceId,
            onTap: () => onVote(c.choiceId),
          ),
          const SizedBox(height: 10),
        ],
        if (s.inlineError != null)
          Text(
            s.inlineError!,
            textAlign: TextAlign.center,
            style: text.labelLarge!.copyWith(color: ArcadePalette.slashRed),
          ),
        if (s.hasVoted)
          Center(
            child: FibbagePill(
              label: 'Waiting for votes ($done/${s.activeCount})...',
              color: t.surface,
            ),
          ),
      ],
    );
  }
}

class _BluffCard extends StatelessWidget {
  const _BluffCard({
    required this.choice,
    required this.mine,
    required this.voted,
    required this.enabled,
    required this.onTap,
  });

  final FibbageChoice choice;
  final bool mine;
  final bool voted;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: voted,
      label: mine ? '${choice.text}, your lie' : choice.text,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: mine ? 0.7 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: voted ? t.malClash.withValues(alpha: 0.35) : t.surface,
              borderRadius: t.borderRadius,
              border: Border.all(
                color: t.ink,
                width: voted ? 4 : t.borderWidth,
              ),
              boxShadow: voted
                  ? [
                      BoxShadow(
                        color: t.malClash.withValues(alpha: 0.9),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    choice.text,
                    style: text.titleMedium!.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (mine)
                  const FibbagePill(
                    label: 'YOUR LIE',
                    color: ArcadePalette.tierList,
                    icon: Icons.lock_rounded,
                  ),
                if (voted)
                  const FibbagePill(
                    label: 'VOTED',
                    color: ArcadePalette.blindRank,
                    icon: Icons.check_rounded,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
