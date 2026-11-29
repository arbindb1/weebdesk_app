import 'package:flutter/material.dart';

import '../../domain/comment.dart';

class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.allComments,
    this.depth = 0,
  });

  final Comment comment;
  final List<Comment> allComments;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final replies = allComments.where((c) => c.parentId == comment.id).toList();

    return Padding(
      padding: EdgeInsets.only(left: depth * 16.0, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            key: Key('comment-${comment.id}'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment.author,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(comment.body),
                const SizedBox(height: 4),
                Text(
                  '${comment.score} pts',
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
          for (final reply in replies)
            CommentTile(
              comment: reply,
              allComments: allComments,
              depth: depth + 1,
            ),
        ],
      ),
    );
  }
}
