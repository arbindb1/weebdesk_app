import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/league_models.dart';

/// One cohort member. Ranks 1-3 get a podium medal; [LeagueEntry.isMe] gets
/// a tint, shadow and "YOU" avatar.
class LeagueRow extends StatelessWidget {
  const LeagueRow({super.key, required this.entry});

  final LeagueEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final me = entry.isMe;

    return Semantics(
      label:
          'Rank ${entry.rank}, ${entry.displayName}${me ? ', you' : ''}, '
          'level ${entry.level}, ${entry.rankTier}, ${entry.weeklyXp} XP',
      excludeSemantics: true,
      child: Container(
        margin: EdgeInsets.only(right: t.offset, bottom: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: me
              ? Color.alphaBlend(
                  t.connections.withValues(alpha: 0.35),
                  t.surface,
                )
              : t.surface,
          borderRadius: t.borderRadius,
          border: Border.all(
            color: me ? t.ink : t.divider,
            width: t.borderWidth,
          ),
          boxShadow: me ? t.hardShadow : null,
        ),
        child: Row(
          children: [
            _RankBadge(rank: entry.rank),
            const SizedBox(width: 8),
            _Avatar(name: entry.displayName, isMe: me),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.displayName,
                    style: text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Lv. ${entry.level} • ${entry.rankTier}',
                    style: text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
                border: t.outline,
              ),
              // Stacked so long names keep their width on small phones.
              child: Column(
                children: [
                  Text('${entry.weeklyXp}', style: text.labelMedium!.tabular),
                  Text('XP', style: text.labelSmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Gold, silver, bronze, in the division palette.
    final medal = switch (rank) {
      1 => t.leagueTier(3),
      2 => t.leagueTier(2),
      3 => t.leagueTier(1),
      _ => null,
    };

    return SizedBox(
      width: 32,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: medal == null
            ? Text('$rank', style: context.arcadeText.labelLarge!.tabular)
            : Container(
                width: 32,
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: medal,
                  borderRadius: BorderRadius.circular(10),
                  border: t.outline,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.emoji_events_rounded, size: 16, color: t.ink),
                    Text('$rank', style: context.arcadeText.labelMedium),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Initials in a circle; the player's own reads "YOU" on ink.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.isMe});

  final String name;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Guest names are "Otaku-XXXXXX": the part after the dash tells them apart.
    final tail = name.split(RegExp(r'[\s\-_]+')).last;
    final label = isMe ? 'YOU' : tail.characters.take(2).toString();

    return Container(
      width: 36,
      height: 36,
      padding: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isMe ? t.ink : t.aniGrid,
        shape: BoxShape.circle,
        border: t.outline,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label.toUpperCase(),
          style: context.arcadeText.labelMedium!.copyWith(
            color: isMe ? t.surface : t.ink,
          ),
        ),
      ),
    );
  }
}
