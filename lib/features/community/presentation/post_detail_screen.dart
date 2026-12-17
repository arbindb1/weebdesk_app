import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/auth/application/auth_controller.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_sheet.dart';
import '../../tier_list/data/tier_list_repository.dart';
import '../../tier_list/presentation/widgets/tier_list_form_sheet.dart';
import '../application/post_comments_controller.dart';
import '../application/post_store.dart';
import '../domain/comment.dart';
import '../domain/tier_list_post.dart';
import 'community_actions.dart';
import 'widgets/comment_composer.dart';
import 'widgets/comment_tile.dart';
import 'widgets/shared_post_cards.dart';
import 'widgets/tier_board.dart';
import 'widgets/upvote_button.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});

  final int postId;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  Comment? _replyingTo;
  Comment? _editing;
  bool _sending = false;

  PostCommentsController get _comments =>
      ref.read(postCommentsControllerProvider(widget.postId).notifier);

  @override
  void initState() {
    super.initState();
    // Cached from an earlier visit: refetch. A new provider loads itself.
    if (ref.exists(postCommentsControllerProvider(widget.postId))) {
      Future.microtask(_comments.load);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _compose({Comment? replyingTo, Comment? editing}) {
    setState(() {
      _replyingTo = replyingTo;
      _editing = editing;
      _input.text = editing?.body ?? '';
    });
    if (replyingTo != null || editing != null) _inputFocus.requestFocus();
  }

  Future<void> _submit() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);

    final editing = _editing;
    final replyingTo = _replyingTo;
    final sent = await runCommunityWrite(
      context,
      ref,
      signInMessage: 'Sign in to comment.',
      action: () => editing != null
          ? _comments.editComment(editing.id, body)
          : _comments.addComment(body, parentId: replyingTo?.id),
    );

    if (!mounted) return;
    setState(() => _sending = false);
    // A failed send keeps the draft.
    if (sent) _compose();
  }

  Future<void> _deleteComment(Comment comment) async {
    if (!await confirmDelete(context, 'comment') || !mounted) return;
    final deleted = await runCommunityWrite(
      context,
      ref,
      signInMessage: 'Sign in to delete.',
      action: () => _comments.deleteComment(comment),
    );
    // Drop a reply or edit that targeted the removed comment.
    if (deleted && mounted) _compose();
  }

  Future<void> _editPost(TierListPost post) async {
    await showArcadeSheet<bool>(
      context,
      TierListFormSheet(
        heading: 'Edit tier list',
        submitLabel: 'Save',
        initialTitle: post.title,
        initialDescription: post.description ?? '',
        onSubmit: (title, description) async {
          final updated = await ref
              .read(tierListRepositoryProvider)
              .update(
                post.id,
                title: title,
                description: description,
                items: post.items,
              );
          ref.read(postStoreProvider.notifier).upsertAll([updated]);
        },
      ),
    );
  }

  Future<void> _deletePost(TierListPost post) async {
    if (!await confirmDelete(context, 'tier list') || !mounted) return;
    final navigator = Navigator.of(context);
    final store = ref.read(postStoreProvider.notifier);
    final deleted = await runCommunityWrite(
      context,
      ref,
      signInMessage: 'Sign in to delete.',
      action: () => ref.read(tierListRepositoryProvider).delete(post.id),
    );
    if (!deleted) return;
    await navigator.maybePop();
    store.remove(post.id);
  }

  void _upvotePost() {
    runCommunityWrite(
      context,
      ref,
      signInMessage: 'Sign in to vote.',
      action: () =>
          ref.read(postStoreProvider.notifier).toggleUpvote(widget.postId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final post = ref.watch(
      postStoreProvider.select((posts) => posts[widget.postId]),
    );
    final state = ref.watch(postCommentsControllerProvider(widget.postId));
    final userId = ref.watch(authControllerProvider).user?.id;
    final t = context.arcade;
    final actions = CommentActions(
      onUpvote: (comment) => runCommunityWrite(
        context,
        ref,
        signInMessage: 'Sign in to vote.',
        action: () => _comments.toggleUpvote(comment),
      ),
      onReply: (comment) => _compose(replyingTo: comment),
      onEdit: (comment) => _compose(editing: comment),
      onDelete: _deleteComment,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ArcadeScreenHeader(
              title: 'Post',
              eyebrow: post == null ? null : 'u/${post.author}',
              accent: t.tierList,
              actions: [
                if (post != null && post.authorId == userId) ...[
                  if (post.postType == null)
                    ArcadeIconTile(
                      key: const Key('post-edit-button'),
                      icon: Icons.edit_outlined,
                      label: 'Edit tier list',
                      accent: t.tierList,
                      onTap: () => _editPost(post),
                    ),
                  ArcadeIconTile(
                    key: const Key('post-delete-button'),
                    icon: Icons.delete_outline,
                    label: 'Delete tier list',
                    accent: t.tierList,
                    onTap: () => _deletePost(post),
                  ),
                ],
              ],
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: t.gutter),
                children: [
                  if (post != null) ..._postBody(post),
                  if (state.isLoading && state.comments.isEmpty)
                    const Center(child: CircularProgressIndicator())
                  else if (state.error != null)
                    ArcadeErrorCard(
                      message: state.error!,
                      accent: t.tierList,
                      onRetry: _comments.load,
                    )
                  else if (state.comments.isEmpty)
                    const Text('No comments yet. Be the first!'),
                  for (final comment in state.comments)
                    CommentTile(
                      comment: comment,
                      currentUserId: userId,
                      actions: actions,
                    ),
                ],
              ),
            ),
            if (post != null)
              CommentComposer(
                controller: _input,
                focusNode: _inputFocus,
                replyingTo: _replyingTo,
                editing: _editing,
                onSubmit: _sending ? null : _submit,
                onCancel: _compose,
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _postBody(TierListPost post) {
    final text = context.arcadeText;

    return [
      Text(post.title.toUpperCase(), style: text.titleLarge),
      if (post.description != null) ...[
        const SizedBox(height: 8),
        Text(post.description!),
      ],
      const SizedBox(height: 12),
      if (post.postType != null)
        SharedPostCard(
          type: post.postType!,
          metadata: post.metadata,
          authorName: post.author,
        )
      else
        TierBoard(entries: post.items),
      const SizedBox(height: 12),
      Row(
        children: [
          UpvoteButton(
            key: const Key('post-detail-upvote'),
            score: post.score,
            active: post.isUpvotedByMe,
            onTap: _upvotePost,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              '${post.commentCount} COMMENTS',
              style: text.titleLarge,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }
}
