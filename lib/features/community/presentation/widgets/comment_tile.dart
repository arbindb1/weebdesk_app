import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_tile.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/comment.dart';
import 'upvote_button.dart';

/// Callbacks shared by a comment and its replies.
class CommentActions {
  const CommentActions({
    required this.onUpvote,
    required this.onReply,
    required this.onEdit,
    required this.onDelete,
  });

  final ValueChanged<Comment> onUpvote;
  final ValueChanged<Comment> onReply;
  final ValueChanged<Comment> onEdit;
  final ValueChanged<Comment> onDelete;
}

class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.actions,
    required this.currentUserId,
  });

  final Comment comment;
  final CommentActions actions;
  final int? currentUserId;

  @override
  Widget build(BuildContext context) {
    final accent = context.arcade.tierList;
    final mine = comment.authorId == currentUserId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          // One level of replies, matching the API.
          padding: EdgeInsets.only(
            left: comment.parentId == null ? 0 : 24,
            bottom: 12,
          ),
          child: ArcadeTile(
            key: Key('comment-${comment.id}'),
            accent: accent,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(comment.author, style: context.arcadeText.titleSmall),
                const SizedBox(height: 4),
                Text(comment.body),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    UpvoteButton(
                      key: Key('comment-upvote-${comment.id}'),
                      score: comment.score,
                      active: comment.isUpvotedByMe,
                      onTap: () => actions.onUpvote(comment),
                    ),
                    if (comment.parentId == null)
                      ArcadeIconTile(
                        key: Key('comment-reply-${comment.id}'),
                        icon: Icons.reply,
                        label: 'Reply',
                        accent: accent,
                        onTap: () => actions.onReply(comment),
                      ),
                    if (mine) ...[
                      ArcadeIconTile(
                        key: Key('comment-edit-${comment.id}'),
                        icon: Icons.edit_outlined,
                        label: 'Edit comment',
                        accent: accent,
                        onTap: () => actions.onEdit(comment),
                      ),
                      ArcadeIconTile(
                        key: Key('comment-delete-${comment.id}'),
                        icon: Icons.delete_outline,
                        label: 'Delete comment',
                        accent: accent,
                        onTap: () => actions.onDelete(comment),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        for (final reply in comment.replies)
          CommentTile(
            comment: reply,
            actions: actions,
            currentUserId: currentUserId,
          ),
      ],
    );
  }
}
