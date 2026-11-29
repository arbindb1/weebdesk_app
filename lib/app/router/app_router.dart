import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/arcade/presentation/arcade_home_screen.dart';
import '../../features/arena/presentation/arena_screen.dart';
import '../../features/community/presentation/community_feed_screen.dart';
import '../../features/community/presentation/post_detail_screen.dart';
import '../../features/daily_drop/presentation/daily_drop_screen.dart';
import '../../features/mal_clash/presentation/mal_clash_screen.dart';
import '../../features/passport/presentation/passport_screen.dart';
import '../../features/red_flag_scanner/presentation/red_flag_scanner_screen.dart';
import '../../features/tier_list/presentation/tier_list_screen.dart';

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
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports_outlined),
            label: 'Arcade',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forum_outlined),
            label: 'Community',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.badge_outlined),
            label: 'Passport',
          ),
        ],
      ),
    );
  }
}
