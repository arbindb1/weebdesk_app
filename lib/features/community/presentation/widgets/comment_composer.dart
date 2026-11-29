import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_tile.dart';
import '../../domain/comment.dart';

/// Bottom input for a new comment, a reply, or an edit.
class CommentComposer extends StatelessWidget {
  const CommentComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    required this.onCancel,
    this.replyingTo,
    this.editing,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Null while a submission is in flight.
  final VoidCallback? onSubmit;
  final VoidCallback onCancel;
  final Comment? replyingTo;
  final Comment? editing;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final mode = editing != null
        ? 'Editing your comment'
        : replyingTo != null
        ? 'Replying to ${replyingTo!.author}'
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mode != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      mode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.arcadeText.bodySmall,
                    ),
                  ),
                  ArcadeIconTile(
                    key: const Key('comment-cancel-button'),
                    icon: Icons.close,
                    label: 'Cancel',
                    accent: t.tierList,
                    onTap: onCancel,
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('comment-input'),
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    hintText: 'Add a comment...',
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ArcadeIconTile(
                key: const Key('comment-submit-button'),
                icon: Icons.send,
                label: 'Send comment',
                accent: t.tierList,
                onTap: onSubmit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
