import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/auth/application/auth_controller.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/community_feed_controller.dart';
import '../application/post_store.dart';
import 'widgets/post_card.dart';
import 'widgets/sort_tabs.dart';

class CommunityFeedScreen extends ConsumerWidget {
  const CommunityFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityFeedControllerProvider);
    final controller = ref.read(communityFeedControllerProvider.notifier);
    final store = ref.watch(postStoreProvider);
    final auth = ref.watch(authControllerProvider);
    final t = context.arcade;
    // Deleted posts drop out of the store.
    final posts = [for (final id in state.ids) ?store[id]];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ArcadeScreenHeader(
              title: 'Community',
              eyebrow: auth.username ?? 'Tier lists',
              accent: t.tierList,
              actions: [
                if (auth.isAuthenticated)
                  ArcadeIconTile(
                    key: const Key('sign-out-button'),
                    icon: Icons.logout,
                    label: 'Sign out',
                    accent: t.tierList,
                    onTap: ref.read(authControllerProvider.notifier).logout,
                  ),
              ],
            ),
            SortTabs(selected: state.sort, onChanged: controller.changeSort),
            Expanded(
              child: state.isLoading && posts.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: controller.refresh,
                      child: ListView(
                        key: const Key('community-feed-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: t.gutter),
                        children: [
                          for (final post in posts)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: PostCard(post: post),
                            ),
                          if (state.error != null) ...[
                            Text(state.error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ArcadeButton(
                              label: 'Retry',
                              accent: t.tierList,
                              variant: ArcadeButtonVariant.outline,
                              onPressed: state.hasMore
                                  ? controller.loadMore
                                  : controller.refresh,
                            ),
                          ] else if (posts.isEmpty)
                            const Text(
                              'No tier lists yet. Be the first!',
                              textAlign: TextAlign.center,
                            )
                          else if (state.hasMore)
                            ArcadeButton(
                              key: const Key('load-more-button'),
                              label: 'Load more',
                              accent: t.tierList,
                              variant: ArcadeButtonVariant.outline,
                              loading: state.isLoadingMore,
                              onPressed: controller.loadMore,
                            ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
              child: ArcadeButton(
                key: const Key('create-post-button'),
                label: 'New tier list',
                icon: Icons.add,
                accent: t.tierList,
                // The builder is login-free; publishing there asks to sign in.
                onPressed: () => context.go('/arcade/tier-list'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
