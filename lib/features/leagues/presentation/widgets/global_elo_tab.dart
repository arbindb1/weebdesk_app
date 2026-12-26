import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../../matches/application/match_providers.dart';
import '../../../matches/domain/match_models.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';

/// Top 50 by Elo with a "Your Global Rank" card pinned above the list.
class GlobalEloTab extends ConsumerWidget {
  const GlobalEloTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final state = ref.watch(globalEloLeaderboardProvider);
    final board = state.board;
    final refresh = ref.read(globalEloLeaderboardProvider.notifier).refresh;

    if (board == null) {
      return Center(
        child: state.loading
            ? const CircularProgressIndicator()
            : TextButton.icon(
                onPressed: refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Could not load. Tap to retry'),
              ),
      );
    }

    final me = board.myRank;
    return Column(
      children: [
        if (me != null)
          Padding(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
            child: _MyRankCard(rank: me),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: board.entries.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'No ranked players yet.',
                          textAlign: TextAlign.center,
                          style: context.arcadeText.bodyMedium,
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 32),
                    itemCount: board.entries.length,
                    itemBuilder: (_, i) => _EloRow(entry: board.entries[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

class _MyRankCard extends StatelessWidget {
  const _MyRankCard({required this.rank});

  final MyEloRank rank;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final pct = rank.topPercent;
    return ArcadeTile(
      key: const Key('my-global-rank'),
      filled: true,
      accent: t.dailyDrop,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('YOUR GLOBAL RANK', style: text.labelSmall),
              Text(
                rank.rank == null ? '—' : '#${rank.rank}',
                style: text.headlineMedium!.tabular,
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rank.eloBracket.name,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${rank.eloRating} Elo · Peak ${rank.peakElo}',
                  style: text.labelMedium!.tabular,
                ),
              ],
            ),
          ),
          if (pct != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
                border: t.outline,
              ),
              child: Text('Top $pct%', style: text.labelMedium),
            ),
        ],
      ),
    );
  }
}

class _EloRow extends StatelessWidget {
  const _EloRow({required this.entry});

  final GlobalEloEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final me = entry.isMe;
    return Semantics(
      label:
          'Rank ${entry.rank}, ${entry.displayName}${me ? ', you' : ''}, '
          '${entry.eloRating} Elo, ${entry.eloBracket.name}',
      excludeSemantics: true,
      child: Container(
        key: me ? const Key('elo-row-me') : null,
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
            _Podium(rank: entry.rank),
            const SizedBox(width: 8),
            MascotAvatar(
              size: 40,
              circular: true,
              loadout: entry.mascotLoadout,
            ),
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
                    'Lv. ${entry.level} • ${entry.eloBracket.name}',
                    style: text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${entry.rankedWins} ranked wins',
                    style: text.labelSmall,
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
              child: Text(
                '${entry.eloRating}',
                style: text.titleMedium!.tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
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
