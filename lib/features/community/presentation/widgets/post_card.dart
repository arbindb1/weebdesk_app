import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/auth/presentation/auth_gate.dart';
import '../../application/community_feed_controller.dart';
import '../../domain/community_post.dart';
import 'flair_chip.dart';

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final CommunityPost post;

  Future<void> _handleUpvote(BuildContext context, WidgetRef ref) async {
    final authed = await ensureAuthenticated(
      context,
      ref,
      message: 'Sign in to vote.',
    );
    if (!authed) return;
    await ref.read(communityFeedControllerProvider.notifier).toggleUpvote(post.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      key: Key('post-card-${post.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/community/post/${post.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  IconButton(
                    key: Key('upvote-button-${post.id}'),
                    onPressed: () => _handleUpvote(context, ref),
                    icon: Icon(
                      post.isUpvotedByMe
                          ? Icons.arrow_circle_up
                          : Icons.arrow_circle_up_outlined,
                      color: post.isUpvotedByMe
                          ? ArcadeTheme.accentSecondary
                          : null,
                    ),
                  ),
                  Text('${post.score}'),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FlairChip(flair: post.flair),
                    const SizedBox(height: 6),
                    Text(post.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      post.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 16),
                        const SizedBox(width: 4),
                        Text('${post.commentCount}'),
                        const SizedBox(width: 16),
                        Text(
                          'u/${post.author}',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
