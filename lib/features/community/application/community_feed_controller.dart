import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/community_repository.dart';
import '../domain/feed_sort.dart';
import 'post_store.dart';

class CommunityFeedState {
  const CommunityFeedState({
    required this.sort,
    this.ids = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
  });

  final FeedSort sort;

  /// Ordered ids into [postStoreProvider].
  final List<int> ids;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
}

class CommunityFeedController extends Notifier<CommunityFeedState> {
  /// Lets a newer request supersede a slower, older one.
  int _generation = 0;

  @override
  CommunityFeedState build() {
    Future.microtask(refresh);
    return const CommunityFeedState(sort: FeedSort.hot, isLoading: true);
  }

  Future<void> refresh() => _load(state.sort);

  Future<void> changeSort(FeedSort sort) async {
    if (sort == state.sort) return;
    await _load(sort);
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading || state.isLoadingMore) return;
    final current = state;
    final generation = _generation;
    state = CommunityFeedState(
      sort: current.sort,
      ids: current.ids,
      page: current.page,
      hasMore: true,
      isLoadingMore: true,
    );
    try {
      final next = await ref
          .read(communityRepositoryProvider)
          .fetchFeed(current.sort, page: current.page + 1);
      if (generation != _generation) return;
      ref.read(postStoreProvider.notifier).upsertAll(next.posts);
      state = CommunityFeedState(
        sort: current.sort,
        ids: {...current.ids, for (final p in next.posts) p.id}.toList(),
        page: current.page + 1,
        hasMore: next.hasMore,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = CommunityFeedState(
        sort: current.sort,
        ids: current.ids,
        page: current.page,
        hasMore: true,
        error: apiErrorMessage(error),
      );
    }
  }

  Future<void> _load(FeedSort sort) async {
    final generation = ++_generation;
    // Keep the current list visible on refresh, but not on a sort change.
    final kept = sort == state.sort ? state.ids : const <int>[];
    state = CommunityFeedState(sort: sort, ids: kept, isLoading: true);
    try {
      final first = await ref.read(communityRepositoryProvider).fetchFeed(sort);
      if (generation != _generation) return;
      ref.read(postStoreProvider.notifier).upsertAll(first.posts);
      state = CommunityFeedState(
        sort: sort,
        ids: [for (final post in first.posts) post.id],
        hasMore: first.hasMore,
      );
    } catch (error) {
      if (generation != _generation) return;
      state = CommunityFeedState(
        sort: sort,
        ids: kept,
        error: apiErrorMessage(error),
      );
    }
  }
}

final communityFeedControllerProvider =
    NotifierProvider<CommunityFeedController, CommunityFeedState>(
      CommunityFeedController.new,
    );
