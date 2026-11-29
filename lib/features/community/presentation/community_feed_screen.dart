import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/presentation/auth_gate.dart';
import '../application/community_feed_controller.dart';
import 'create_post_sheet.dart';
import 'widgets/post_card.dart';
import 'widgets/sort_tabs.dart';

class CommunityFeedScreen extends ConsumerWidget {
  const CommunityFeedScreen({super.key});

  Future<void> _openCreatePostSheet(BuildContext context, WidgetRef ref) async {
    final authed = await ensureAuthenticated(
      context,
      ref,
      message: 'Sign in to post.',
    );
    if (!authed || !context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CreatePostSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(communityFeedControllerProvider);
    final controller = ref.read(communityFeedControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      floatingActionButton: FloatingActionButton(
        key: const Key('create-post-button'),
        onPressed: () => _openCreatePostSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SortTabs(selected: state.sort, onChanged: controller.changeSort),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.posts.isEmpty
                      ? const Center(child: Text('No posts yet. Be the first!'))
                      : ListView.builder(
                          key: const Key('community-feed-list'),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: state.posts.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: PostCard(post: state.posts[index]),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
