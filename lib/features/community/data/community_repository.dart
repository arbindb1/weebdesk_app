import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/comment.dart';
import '../domain/community_post.dart';
import '../domain/feed_sort.dart';
import '../domain/post_flair.dart';

/// Stubbed in-memory community backend. Swap for a Dio-backed implementation
/// once the real API exists; the public method shape stays the same.
class CommunityRepository {
  CommunityRepository()
    : _posts = [
        CommunityPost(
          id: 'p1',
          author: 'senpai_mod',
          title: 'What made Frieren hit different for you?',
          body: 'The pacing felt unlike anything else this season.',
          flair: PostFlair.discussion,
          score: 128,
          commentCount: 2,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        CommunityPost(
          id: 'p2',
          author: 'tierlist_queen',
          title: 'My S-tier redraw after the new season',
          body: 'Had to bump a few shows around after this cour.',
          flair: PostFlair.fanArt,
          score: 76,
          commentCount: 1,
          createdAt: DateTime.now().subtract(const Duration(hours: 10)),
        ),
        CommunityPost(
          id: 'p3',
          author: 'arcade_newbie',
          title: 'Red Flag Scanner roasted my favorite show',
          body: 'Did not expect to laugh this hard at my own taste.',
          flair: PostFlair.meme,
          score: 44,
          commentCount: 0,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

  final List<CommunityPost> _posts;

  final List<Comment> _comments = [
    Comment(
      id: 'c1',
      postId: 'p1',
      parentId: null,
      author: 'binge_watcher',
      body: 'Agreed, the silence between scenes does so much work.',
      score: 12,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Comment(
      id: 'c2',
      postId: 'p1',
      parentId: 'c1',
      author: 'senpai_mod',
      body: 'Exactly, it trusts the viewer to sit with the loss.',
      score: 5,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    Comment(
      id: 'c3',
      postId: 'p2',
      parentId: null,
      author: 'tierlist_queen',
      body: 'Open to debate in the replies!',
      score: 3,
      createdAt: DateTime.now().subtract(const Duration(hours: 9)),
    ),
  ];

  int _idCounter = 100;

  Future<List<CommunityPost>> fetchFeed(FeedSort sort) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final sorted = [..._posts];
    switch (sort) {
      case FeedSort.hot:
        sorted.sort((a, b) {
          final now = DateTime.now();
          final aHot = a.score / (1 + now.difference(a.createdAt).inHours);
          final bHot = b.score / (1 + now.difference(b.createdAt).inHours);
          return bHot.compareTo(aHot);
        });
      case FeedSort.top:
        sorted.sort((a, b) => b.score.compareTo(a.score));
      case FeedSort.newest:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return sorted;
  }

  Future<CommunityPost> toggleUpvote(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) throw ArgumentError('Unknown post: $postId');

    final current = _posts[index];
    final updated = current.copyWith(
      isUpvotedByMe: !current.isUpvotedByMe,
      score: current.score + (current.isUpvotedByMe ? -1 : 1),
    );
    _posts[index] = updated;
    return updated;
  }

  Future<List<Comment>> fetchComments(String postId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _comments.where((c) => c.postId == postId).toList();
  }

  Future<CommunityPost> createPost({
    required String author,
    required String title,
    required String body,
    required PostFlair flair,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final post = CommunityPost(
      id: 'p${_idCounter++}',
      author: author,
      title: title,
      body: body,
      flair: flair,
      score: 1,
      commentCount: 0,
      createdAt: DateTime.now(),
      isUpvotedByMe: true,
    );
    _posts.insert(0, post);
    return post;
  }

  Future<Comment> addComment({
    required String postId,
    String? parentId,
    required String author,
    required String body,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final comment = Comment(
      id: 'c${_idCounter++}',
      postId: postId,
      parentId: parentId,
      author: author,
      body: body,
      score: 1,
      createdAt: DateTime.now(),
    );
    _comments.add(comment);

    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      _posts[postIndex] = _posts[postIndex].copyWith(
        commentCount: _posts[postIndex].commentCount + 1,
      );
    }
    return comment;
  }
}

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return CommunityRepository();
});
