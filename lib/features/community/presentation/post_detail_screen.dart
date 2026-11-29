import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../../../core/auth/presentation/auth_gate.dart';
import '../application/community_feed_controller.dart';
import '../application/post_comments_controller.dart';
import '../domain/community_post.dart';
import 'widgets/comment_tile.dart';
import 'widgets/flair_chip.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final body = _commentController.text.trim();
    if (body.isEmpty) return;

    final authed = await ensureAuthenticated(
      context,
      ref,
      message: 'Sign in to comment.',
    );
    if (!authed) return;

    final author = ref.read(authControllerProvider).username ?? 'Guest';
    await ref
        .read(postCommentsControllerProvider(widget.postId).notifier)
        .addComment(author: author, body: body);
    ref.read(communityFeedControllerProvider.notifier).bumpCommentCount(widget.postId);
    _commentController.clear();
  }

  static CommunityPost? _findPost(List<CommunityPost> posts, String id) {
    for (final post in posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(communityFeedControllerProvider);
    final post = _findPost(feedState.posts, widget.postId);
    final commentsState = ref.watch(postCommentsControllerProvider(widget.postId));

    if (post == null) {
      return const Scaffold(body: Center(child: Text('Post not found')));
    }

    final topLevelComments =
        commentsState.comments.where((c) => c.parentId == null).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Post')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  FlairChip(flair: post.flair),
                  const SizedBox(height: 8),
                  Text(post.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(post.body),
                  const SizedBox(height: 16),
                  const Divider(),
                  Text('Comments', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (commentsState.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (topLevelComments.isEmpty)
                    const Text('No comments yet. Be the first!')
                  else
                    for (final comment in topLevelComments)
                      CommentTile(comment: comment, allComments: commentsState.comments),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('comment-input'),
                        controller: _commentController,
                        decoration: const InputDecoration(
                          hintText: 'Add a comment...',
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('comment-submit-button'),
                      onPressed: _submitComment,
                      icon: const Icon(Icons.send),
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
