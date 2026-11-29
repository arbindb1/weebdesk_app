import 'post_flair.dart';

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.author,
    required this.title,
    required this.body,
    required this.flair,
    required this.score,
    required this.commentCount,
    required this.createdAt,
    this.isUpvotedByMe = false,
  });

  final String id;
  final String author;
  final String title;
  final String body;
  final PostFlair flair;
  final int score;
  final int commentCount;
  final DateTime createdAt;
  final bool isUpvotedByMe;

  CommunityPost copyWith({
    int? score,
    int? commentCount,
    bool? isUpvotedByMe,
  }) {
    return CommunityPost(
      id: id,
      author: author,
      title: title,
      body: body,
      flair: flair,
      score: score ?? this.score,
      commentCount: commentCount ?? this.commentCount,
      createdAt: createdAt,
      isUpvotedByMe: isUpvotedByMe ?? this.isUpvotedByMe,
    );
  }
}
