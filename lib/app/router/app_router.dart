import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/fx/arcade_fx.dart';
import '../../core/ui/arcade_nav_bar.dart';

import '../../features/anigrid/presentation/anigrid_screen.dart';
import '../../features/anime_blitz/presentation/anime_blitz_screen.dart';
import '../../features/arcade/presentation/arcade_home_screen.dart';
import '../../features/arena/presentation/arena_screen.dart';
import '../../features/blind_rank/presentation/blind_rank_screen.dart';
import '../../features/character_wordle/presentation/character_wordle_screen.dart';
import '../../features/chrono_drop/presentation/chrono_drop_screen.dart';
import '../../features/connections/presentation/connections_screen.dart';
import '../../features/community/presentation/community_feed_screen.dart';
import '../../features/community/presentation/post_detail_screen.dart';
import '../../features/daily_drop/presentation/daily_drop_screen.dart';
import '../../features/emoji_plot/presentation/emoji_plot_screen.dart';
import '../../features/keep_bench_cut/presentation/keep_bench_cut_screen.dart';
import '../../features/mal_clash/presentation/mal_clash_screen.dart';
import '../../features/passport/presentation/passport_screen.dart';
import '../../features/poster_snipe/presentation/poster_snipe_screen.dart';
import '../../features/real_or_fake/presentation/real_or_fake_screen.dart';
import '../../features/red_flag_scanner/presentation/red_flag_scanner_screen.dart';
import '../../features/squad_builder/presentation/squad_builder_screen.dart';
import '../../features/tier_list/presentation/tier_list_screen.dart';
import '../../features/would_you_rather/presentation/would_you_rather_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/arcade',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          _AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/arcade',
              builder: (context, state) => const ArcadeHomeScreen(),
              routes: [
                GoRoute(
                  path: 'daily-drop',
                  builder: (context, state) => const DailyDropScreen(),
                ),
                GoRoute(
                  path: 'mal-clash',
                  builder: (context, state) => const MalClashScreen(),
                ),
                GoRoute(
                  path: 'arena',
                  builder: (context, state) => const ArenaScreen(),
                ),
                GoRoute(
                  path: 'red-flag-scanner',
                  builder: (context, state) => const RedFlagScannerScreen(),
                ),
                GoRoute(
                  path: 'tier-list',
                  builder: (context, state) => const TierListScreen(),
                ),
                GoRoute(
                  path: 'blind-rank',
                  builder: (context, state) => const BlindRankScreen(),
                ),
                GoRoute(
                  path: 'chrono-drop',
                  builder: (context, state) => const ChronoDropScreen(),
                ),
                GoRoute(
                  path: 'poster-snipe',
                  builder: (context, state) => const PosterSnipeScreen(),
                ),
                GoRoute(
                  path: 'anigrid',
                  builder: (context, state) => const AniGridScreen(),
                ),
                GoRoute(
                  path: 'character-wordle',
                  builder: (context, state) => const CharacterWordleScreen(),
                ),
                GoRoute(
                  path: 'connections',
                  builder: (context, state) => const ConnectionsScreen(),
                ),
                GoRoute(
                  path: 'emoji-plot',
                  builder: (context, state) => const EmojiPlotScreen(),
                ),
                GoRoute(
                  path: 'real-or-fake',
                  builder: (context, state) => const RealOrFakeScreen(),
                ),
                GoRoute(
                  path: 'squad-builder',
                  builder: (context, state) => const SquadBuilderScreen(),
                ),
                GoRoute(
                  path: 'keep-bench-cut',
                  builder: (context, state) => const KeepBenchCutScreen(),
                ),
                GoRoute(
                  path: 'would-you-rather',
                  builder: (context, state) => const WouldYouRatherScreen(),
                ),
                GoRoute(
                  path: 'blitz',
                  builder: (context, state) => const AnimeBlitzScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/community',
              builder: (context, state) => const CommunityFeedScreen(),
              routes: [
                GoRoute(
                  path: 'post/:postId',
                  builder: (context, state) => PostDetailScreen(
                    // A malformed id falls through to the API's 404.
                    postId: int.tryParse(state.pathParameters['postId']!) ?? 0,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/passport',
              builder: (context, state) => const PassportScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ArcadeFxScope(child: navigationShell),
      bottomNavigationBar: ArcadeNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        items: const [
          ArcadeNavItem(
            icon: Icons.sports_esports_outlined,
            activeIcon: Icons.sports_esports,
            label: 'Arcade',
          ),
          ArcadeNavItem(
            icon: Icons.forum_outlined,
            activeIcon: Icons.forum,
            label: 'Community',
          ),
          ArcadeNavItem(
            icon: Icons.badge_outlined,
            activeIcon: Icons.badge,
            label: 'Passport',
          ),
        ],
      ),
    );
  }
}
