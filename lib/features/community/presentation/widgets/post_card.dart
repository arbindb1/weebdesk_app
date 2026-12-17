import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/post_store.dart';
import '../../domain/tier_list_post.dart';
import '../community_actions.dart';
import 'shared_post_cards.dart';
import 'upvote_button.dart';

class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final TierListPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.arcadeText;

    // The tile itself is not pressable: it holds two separate targets.
    return ArcadeTile(
      accent: context.arcade.tierList,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UpvoteButton(
            key: Key('upvote-button-${post.id}'),
            score: post.score,
            active: post.isUpvotedByMe,
            onTap: () => runCommunityWrite(
              context,
              ref,
              signInMessage: 'Sign in to vote.',
              action: () =>
                  ref.read(postStoreProvider.notifier).toggleUpvote(post.id),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ArcadePressable(
              key: Key('post-card-${post.id}'),
              semanticLabel:
                  '${post.title} by ${post.author}, '
                  '${post.commentCount} comments',
              onTap: () => context.push('/community/post/${post.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: text.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (post.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      post.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  ],
                  if (post.postType != null) ...[
                    const SizedBox(height: 8),
                    SharedPostCard(
                      type: post.postType!,
                      metadata: post.metadata,
                      authorName: post.author,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: context.arcade.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text('${post.commentCount}', style: text.labelMedium),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'u/${post.author}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
