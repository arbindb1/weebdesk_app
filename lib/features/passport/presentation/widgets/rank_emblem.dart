import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/guild_profile.dart';

/// Round tier seal showing the guild rank letter.
class RankEmblem extends StatelessWidget {
  const RankEmblem({super.key, required this.rank, this.size = 64});

  final GuildRank rank;
  final double size;

  Color _fill(ArcadeTokens t) => switch (rank) {
    GuildRank.e || GuildRank.d => t.surface,
    GuildRank.c || GuildRank.b => t.blindRank,
    GuildRank.a => t.dailyDrop,
    GuildRank.s => t.posterSnipe,
    GuildRank.monarch => t.redFlag,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      label: 'Guild rank ${rank.label}',
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _fill(t),
          border: Border.all(color: t.ink, width: t.borderWidth + 1),
          boxShadow: [BoxShadow(color: t.ink, offset: const Offset(2, 2))],
        ),
        child: Container(
          width: size - 12,
          height: size - 12,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: t.ink, width: 1.5),
          ),
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                rank.letter,
                style: context.arcadeText.headlineMedium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
