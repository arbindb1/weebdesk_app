import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/fx/arcade_fx.dart';
import '../../core/ui/arcade_nav_bar.dart';

import '../../features/anime_blitz/presentation/anime_blitz_screen.dart';
import '../../features/anime_guess_who/presentation/guess_who_screen.dart';
import '../../features/anime_imposter/presentation/imposter_lobby_screen.dart';
import '../../features/arcade/presentation/arcade_home_screen.dart';
import '../../features/blind_rank/presentation/blind_rank_screen.dart';
import '../../features/community/presentation/community_feed_screen.dart';
import '../../features/community/presentation/post_detail_screen.dart';
import '../../features/guild_gatekeeper/presentation/gatekeeper_screen.dart';
import '../../features/keep_bench_cut/presentation/keep_bench_cut_screen.dart';
import '../../features/leagues/presentation/leagues_screen.dart';
import '../../features/mascot/presentation/mascot_wardrobe_screen.dart';
import '../../features/matches/presentation/match_history_screen.dart';
import '../../features/pass_and_play/forehead_charades/presentation/forehead_charades_screen.dart';
import '../../features/pass_and_play/pass_the_bomb/presentation/pass_the_bomb_screen.dart';
import '../../features/pass_and_play/weeb_feud/presentation/weeb_feud_screen.dart';
import '../../features/multiplayer/presentation/match_arena_screen.dart';
import '../../features/multiplayer/presentation/matchmaking_queue_screen.dart';
import '../../features/multiplayer/presentation/multiplayer_hub_screen.dart';
import '../../features/multiplayer/presentation/room_lobby_screen.dart';
import '../../features/passport/presentation/passport_screen.dart';
import '../../features/poster_snipe/presentation/poster_snipe_screen.dart';
import '../../features/squad_builder/presentation/squad_builder_screen.dart';
import '../../features/would_you_rather/presentation/would_you_rather_screen.dart';

/// Every reachable path. Anything else (retired modes, stale deep links)
/// lands on the Home Hub instead of an error screen.
final _knownPath = RegExp(
  r'^/(join/[A-Za-z0-9]{6}|arcade(/(blind-rank|poster-snipe|squad-builder|'
  r'keep-bench-cut|would-you-rather|blitz|gatekeeper|imposter|guess-who|pass-the-bomb|forehead-charades|weeb-feud|multiplayer(/queue|/room/[A-Za-z0-9]{6}|/match/[A-Za-z0-9]{6})?))?|community(/post/[^/]+)?|leagues|passport(/wardrobe|/matches)?)$',
);

/// Lands an invite on the Multiplayer Hub, which opens the preview sheet.
String _joinLocation(String code) => RegExp(r'^[A-Za-z0-9]{6}$').hasMatch(code)
    ? '/arcade/multiplayer?join=${code.toUpperCase()}'
    : '/arcade';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/arcade',
  redirect: (context, state) {
    // weebdesk://join/CODE: "join" parses as the host, the code as the path.
    final uri = state.uri;
    if (uri.host == 'join' && uri.pathSegments.isNotEmpty) {
      return _joinLocation(uri.pathSegments.first);
    }
    final path = state.uri.path;
    final normalized = path.length > 1 && path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    return _knownPath.hasMatch(normalized) ? null : '/arcade';
  },
  routes: [
    GoRoute(
      path: '/join/:code',
      redirect: (context, state) =>
          _joinLocation(state.pathParameters['code'] ?? ''),
    ),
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
                  path: 'blind-rank',
                  builder: (context, state) => const BlindRankScreen(),
                ),
                GoRoute(
                  path: 'poster-snipe',
                  builder: (context, state) => const PosterSnipeScreen(),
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
                GoRoute(
                  path: 'gatekeeper',
                  builder: (context, state) => const GatekeeperScreen(),
                ),
                GoRoute(
                  path: 'imposter',
                  builder: (context, state) => const ImposterLobbyScreen(),
                ),
                GoRoute(
                  path: 'guess-who',
                  builder: (context, state) => const GuessWhoScreen(),
                ),
                GoRoute(
                  path: 'pass-the-bomb',
                  // Covers the nav bar: a tab switch must not leave a live
                  // bomb ticking offstage.
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const PassTheBombScreen(),
                ),
                GoRoute(
                  path: 'forehead-charades',
                  // Full screen: the round is landscape and immersive.
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const ForeheadCharadesScreen(),
                ),
                GoRoute(
                  path: 'multiplayer',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const MultiplayerHubScreen(),
                  routes: [
                    GoRoute(
                      path: 'queue',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) => MatchmakingQueueScreen(
                        gameType:
                            state.uri.queryParameters['game'] ??
                            'poster_snipe_1v1',
                      ),
                    ),
                    GoRoute(
                      path: 'room/:code',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) => RoomLobbyScreen(
                        code: state.pathParameters['code']!.toUpperCase(),
                      ),
                    ),
                    GoRoute(
                      path: 'match/:code',
                      parentNavigatorKey: _rootNavigatorKey,
                      builder: (context, state) => MatchArenaScreen(
                        code: state.pathParameters['code']!.toUpperCase(),
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'weeb-feud',
                  // Covers the nav bar: a tab switch must not drop a match.
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const WeebFeudScreen(),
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
              path: '/leagues',
              builder: (context, state) => const LeaguesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/passport',
              builder: (context, state) => const PassportScreen(),
              routes: [
                GoRoute(
                  path: 'wardrobe',
                  // Full screen: the purchase bar sits at the very bottom.
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const MascotWardrobeScreen(),
                ),
                GoRoute(
                  path: 'matches',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) => const MatchHistoryScreen(),
                ),
              ],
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
            icon: Icons.emoji_events_outlined,
            activeIcon: Icons.emoji_events,
            label: 'Leagues',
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
