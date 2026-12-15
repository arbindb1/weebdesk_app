import '../../../core/network/json.dart';
import '../../tier_list/domain/tier_entry.dart';
import 'share_post_type.dart';

/// A published tier list: the Community feed's post type.
class TierListPost {
  const TierListPost({
    required this.id,
    required this.title,
    required this.description,
    required this.items,
    required this.upvotes,
    required this.downvotes,
    required this.commentCount,
    required this.authorId,
    required this.author,
    required this.createdAt,
    this.myVote,
    this.postType,
    this.metadata = const {},
  });

  factory TierListPost.fromJson(Json json) {
    final user = json['user'] as Json?;
    return TierListPost(
      id: jsonInt(json['id']),
      title: json['title'] as String,
      description: json['description'] as String?,
      items: [
        for (final item in (json['items'] as List? ?? const []))
          TierEntry.fromJson(item as Json),
      ],
      upvotes: jsonInt(json['upvotes_count']),
      downvotes: jsonInt(json['downvotes_count']),
      commentCount: jsonInt(json['comments_count']),
      authorId: jsonInt(user?['id']),
      author: user?['name'] as String? ?? 'unknown',
      createdAt: jsonDate(json['created_at']),
      postType: SharePostType.fromApi(json['post_type']),
      metadata: json['metadata'] is Map
          ? Json.from(json['metadata'] as Map)
          : const {},
    );
  }

  final int id;
  final String title;
  final String? description;
  final List<TierEntry> items;
  final int upvotes;
  final int downvotes;
  final int commentCount;
  final int authorId;
  final String author;
  final DateTime createdAt;

  /// Set for posts shared from a game, license or scan; null for tier lists.
  final SharePostType? postType;
  final Json metadata;

  /// 1, -1 or null. The API never returns this on reads, so it only reflects
  /// votes cast in this app session.
  final int? myVote;

  int get score => upvotes - downvotes;
  bool get isUpvotedByMe => myVote == 1;

  TierListPost withVote({
    required int upvotes,
    required int downvotes,
    required int? myVote,
  }) => _copy(upvotes, downvotes, commentCount, myVote);

  TierListPost withCommentCount(int count) =>
      _copy(upvotes, downvotes, count, myVote);

  TierListPost _copy(int up, int down, int comments, int? vote) {
    return TierListPost(
      id: id,
      title: title,
      description: description,
      items: items,
      upvotes: up,
      downvotes: down,
      commentCount: comments,
      authorId: authorId,
      author: author,
      createdAt: createdAt,
      myVote: vote,
      postType: postType,
      metadata: metadata,
    );
  }
}
