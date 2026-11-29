import '../../../core/network/json.dart';

/// A comment with at most one level of [replies].
class Comment {
  const Comment({
    required this.id,
    required this.parentId,
    required this.body,
    required this.upvotes,
    required this.downvotes,
    required this.authorId,
    required this.author,
    required this.createdAt,
    this.replies = const [],
    this.myVote,
  });

  factory Comment.fromJson(Json json) {
    final user = json['user'] as Json?;
    final parentId = json['parent_id'];
    return Comment(
      id: jsonInt(json['id']),
      parentId: parentId == null ? null : jsonInt(parentId),
      body: json['body'] as String,
      upvotes: jsonInt(json['upvotes_count']),
      downvotes: jsonInt(json['downvotes_count']),
      authorId: jsonInt(user?['id']),
      author: user?['name'] as String? ?? 'unknown',
      createdAt: jsonDate(json['created_at']),
      replies: [
        for (final reply in (json['replies'] as List? ?? const []))
          Comment.fromJson(reply as Json),
      ],
    );
  }

  final int id;
  final int? parentId;
  final String body;
  final int upvotes;
  final int downvotes;
  final int authorId;
  final String author;
  final DateTime createdAt;
  final List<Comment> replies;
  final int? myVote;

  int get score => upvotes - downvotes;
  bool get isUpvotedByMe => myVote == 1;

  Comment copyWith({String? body, List<Comment>? replies}) => _copy(
    body ?? this.body,
    upvotes,
    downvotes,
    replies ?? this.replies,
    myVote,
  );

  Comment withVote({
    required int upvotes,
    required int downvotes,
    required int? myVote,
  }) => _copy(body, upvotes, downvotes, replies, myVote);

  Comment _copy(
    String body,
    int up,
    int down,
    List<Comment> replies,
    int? vote,
  ) {
    return Comment(
      id: id,
      parentId: parentId,
      body: body,
      upvotes: up,
      downvotes: down,
      authorId: authorId,
      author: author,
      createdAt: createdAt,
      replies: replies,
      myVote: vote,
    );
  }
}
