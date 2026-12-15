import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/comment.dart';
import '../domain/feed_sort.dart';
import '../domain/share_post_type.dart';
import '../domain/tier_list_post.dart';
import '../domain/vote_result.dart';

class FeedPage {
  const FeedPage({required this.posts, required this.hasMore});

  final List<TierListPost> posts;
  final bool hasMore;
}

/// Reading, voting and commenting on published tier lists.
class CommunityRepository {
  CommunityRepository(this._dio);

  static const String _lists = '/api/v1/tier-lists';
  static const String _comments = '/api/v1/comments';

  final Dio _dio;

  Future<FeedPage> fetchFeed(FeedSort sort, {int page = 1}) async {
    final response = await _dio.get<Json>(
      _lists,
      queryParameters: {'sort': sort.apiValue, if (page > 1) 'page': page},
    );
    final meta = response.data!['meta'] as Json?;
    return FeedPage(
      posts: dataList(response.data).map(TierListPost.fromJson).toList(),
      hasMore: page < jsonInt(meta?['last_page']),
    );
  }

  /// Publishes a result card (game, license or scan) to the feed.
  Future<TierListPost> createSharePost({
    required SharePostType type,
    required String title,
    required String caption,
    required Json metadata,
  }) async {
    final response = await _dio.post<Json>(
      _lists,
      data: {
        'title': title,
        'description': caption,
        'content': caption,
        'caption': caption,
        'post_type': type.apiValue,
        'metadata': metadata,
        'items': const <Object>[],
      },
    );
    return TierListPost.fromJson(dataObject(response.data));
  }

  Future<TierListPost> fetchTierList(int id) async {
    final response = await _dio.get<Json>('$_lists/$id');
    return TierListPost.fromJson(dataObject(response.data));
  }

  Future<List<Comment>> fetchComments(int tierListId) async {
    final response = await _dio.get<Json>('$_lists/$tierListId/comments');
    return dataList(response.data).map(Comment.fromJson).toList();
  }

  Future<VoteResult> voteTierList(int id, int value) =>
      _vote('$_lists/$id/votes', value);

  Future<VoteResult> voteComment(int id, int value) =>
      _vote('$_comments/$id/votes', value);

  Future<Comment> addComment(
    int tierListId,
    String body, {
    int? parentId,
  }) async {
    final response = await _dio.post<Json>(
      '$_lists/$tierListId/comments',
      data: {'body': body, 'parent_id': ?parentId},
    );
    return Comment.fromJson(dataObject(response.data));
  }

  Future<Comment> updateComment(int id, String body) async {
    final response = await _dio.put<Json>(
      '$_comments/$id',
      data: {'body': body},
    );
    return Comment.fromJson(dataObject(response.data));
  }

  Future<void> deleteComment(int id) => _dio.delete<void>('$_comments/$id');

  Future<VoteResult> _vote(String path, int value) async {
    final response = await _dio.post<Json>(path, data: {'value': value});
    return VoteResult.fromJson(dataObject(response.data));
  }
}

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository(ref.watch(dioClientProvider));
});
