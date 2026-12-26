import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/match_providers.dart';
import 'widgets/elo_hero_card.dart';
import 'widgets/elo_sparkline_chart.dart';
import 'widgets/match_card.dart';
import 'widgets/match_filter_bar.dart';
import 'widgets/per_game_strip.dart';

/// Elo stats, trend, per-game breakdown and the paged match feed.
class MatchHistoryScreen extends ConsumerStatefulWidget {
  const MatchHistoryScreen({super.key});

  @override
  ConsumerState<MatchHistoryScreen> createState() => _MatchHistoryScreenState();
}

class _MatchHistoryScreenState extends ConsumerState<MatchHistoryScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 400) {
      ref.read(matchHistoryProvider.notifier).loadMore();
    }
  }

  Future<void> _refresh() => Future.wait([
    ref.read(matchStatsProvider.notifier).refresh(),
    ref.read(matchHistoryProvider.notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final stats = ref.watch(matchStatsProvider).snapshot;
    final history = ref.watch(matchHistoryProvider);
    final feed = ref.read(matchHistoryProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ArcadeScreenHeader(
              eyebrow: 'Your record',
              title: 'Match History',
              accent: t.dailyDrop,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: CustomScrollView(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 0),
                      sliver: SliverList.list(
                        children: [
                          if (stats != null) ...[
                            EloHeroCard(summary: stats.summary),
                            const SizedBox(height: 12),
                            EloSparklineChart(trend: stats.eloTrend),
                            const SizedBox(height: 12),
                            PerGameStrip(
                              games: stats.perGame,
                              selected: history.gameType,
                              onToggle: feed.toggleGameType,
                            ),
                            const SizedBox(height: 12),
                          ] else
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          MatchFilterBar(
                            filter: history.filter,
                            gameType: history.gameType,
                            onFilter: feed.setFilter,
                            onClearGame: feed.clearGameType,
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                    if (history.items.isEmpty)
                      SliverToBoxAdapter(child: _Empty(state: history))
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 0),
                        sliver: SliverList.builder(
                          itemCount: history.items.length,
                          itemBuilder: (_, i) =>
                              MatchCard(item: history.items[i]),
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 56,
                        child: history.loadingMore
                            ? const Center(child: CircularProgressIndicator())
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.state});

  final MatchHistoryState state;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final String message;
    if (state.loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (state.error != null) {
      message = 'Could not load matches. Pull down to retry.';
    } else {
      message = 'No matches yet. Play a game to start your record.';
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, style: text.bodyMedium, textAlign: TextAlign.center),
    );
  }
}
