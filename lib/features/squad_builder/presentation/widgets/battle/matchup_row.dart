import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../domain/auction_models.dart';
import '../../../domain/battle_duel.dart';
import 'crossed_out.dart';
import 'fighter_photo.dart';

/// One finished fight: winner highlighted, loser dimmed and crossed out.
class MatchupRow extends StatelessWidget {
  const MatchupRow({super.key, required this.duel, this.precached = false});

  final BattleDuel duel;

  /// See [FighterPhoto.precached].
  final bool precached;

  @override
  Widget build(BuildContext context) {
    final verdict = switch (duel.outcome) {
      DuelOutcome.you => '${duel.you.name} beat ${duel.rival.name}',
      DuelOutcome.rival => '${duel.rival.name} beat ${duel.you.name}',
      DuelOutcome.draw => '${duel.you.name} drew with ${duel.rival.name}',
    };

    return Semantics(
      label: verdict,
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(child: _side(context, duel.you, DuelOutcome.you)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('VS', style: context.arcadeText.labelMedium),
          ),
          Expanded(
            child: _side(context, duel.rival, DuelOutcome.rival, flip: true),
          ),
        ],
      ),
    );
  }

  Widget _side(
    BuildContext context,
    AuctionCharacter character,
    DuelOutcome side, {
    bool flip = false,
  }) {
    final t = context.arcade;
    final won = duel.outcome == side;
    final lost = !won && duel.outcome != DuelOutcome.draw;
    final photo = FighterPhoto(character: character, precached: precached);

    final children = [
      Container(
        width: 48,
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: won ? t.dailyDrop : t.surface,
          border: t.outline,
          borderRadius: BorderRadius.circular(t.radius / 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(t.radius / 4),
          child: lost
              ? CrossedOut(
                  progress: const AlwaysStoppedAnimation(1),
                  child: photo,
                )
              : photo,
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          character.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: flip ? TextAlign.right : TextAlign.left,
          style: context.arcadeText.titleSmall!.copyWith(
            color: lost ? t.inkMuted : t.ink,
          ),
        ),
      ),
    ];

    return Row(children: flip ? children.reversed.toList() : children);
  }
}
