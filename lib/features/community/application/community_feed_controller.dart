import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/community_repository.dart';
import '../domain/community_post.dart';
import '../domain/feed_sort.dart';
import '../domain/post_flair.dart';

class CommunityFeedState {
  const CommunityFeedState({
    required this.sort,
    required this.posts,
    this.isLoading = false,
  });

  final FeedSort sort;
  final List<CommunityPost> posts;
  final bool isLoading;

  CommunityFeedState copyWith({
    FeedSort? sort,
    List<CommunityPost>? posts,
    bool? isLoading,
  }) {
    return CommunityFeedState(
      sort: sort ?? this.sort,
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class CommunityFeedController extends Notifier<CommunityFeedState> {
  @override
  CommunityFeedState build() {
    Future.microtask(_load);
    return const CommunityFeedState(
      sort: FeedSort.hot,
      posts: [],
      isLoading: true,
    );
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true);
    final posts = await ref.read(communityRepositoryProvider).fetchFeed(state.sort);
    state = state.copyWith(posts: posts, isLoading: false);
  }

  Future<void> changeSort(FeedSort sort) async {
    if (sort == state.sort) return;
    state = state.copyWith(sort: sort);
    await _load();
  }

  /// Flips the local vote state immediately, then confirms with the
  /// repository, rolling back if the confirmation fails.
  Future<void> toggleUpvote(String postId) async {
    final index = state.posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final previous = state.posts[index];
    final optimistic = previous.copyWith(
      isUpvotedByMe: !previous.isUpvotedByMe,
      score: previous.score + (previous.isUpvotedByMe ? -1 : 1),
    );
    _replacePost(optimistic);

    try {
      final confirmed = await ref
          .read(communityRepositoryProvider)
          .toggleUpvote(postId);
      _replacePost(confirmed);
    } catch (_) {
      _replacePost(previous);
    }
  }

  Future<void> createPost({
    required String author,
    required String title,
    required String body,
    required PostFlair flair,
  }) async {
    final post = await ref
        .read(communityRepositoryProvider)
        .createPost(author: author, title: title, body: body, flair: flair);
    state = state.copyWith(posts: [post, ...state.posts]);
  }

  void bumpCommentCount(String postId) {
    final index = state.posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    _replacePost(
      state.posts[index].copyWith(
        commentCount: state.posts[index].commentCount + 1,
      ),
    );
  }

  void _replacePost(CommunityPost post) {
    final index = state.posts.indexWhere((p) => p.id == post.id);
    if (index == -1) return;
    state = state.copyWith(posts: [...state.posts]..[index] = post);
  }
}

final communityFeedControllerProvider =
    NotifierProvider<CommunityFeedController, CommunityFeedState>(
      CommunityFeedController.new,
    );
