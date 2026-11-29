class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.parentId,
    required this.author,
    required this.body,
    required this.score,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String? parentId;
  final String author;
  final String body;
  final int score;
  final DateTime createdAt;
}
