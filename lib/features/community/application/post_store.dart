import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../data/community_repository.dart';
import '../domain/tier_list_post.dart';
import '../domain/vote_result.dart';

/// Single source of truth for loaded posts, shared by the feed and detail.
class PostStore extends Notifier<Map<int, TierListPost>> {
  final Set<int> _voting = {};

  @override
  Map<int, TierListPost> build() {
    // Remembered votes belong to one account.
    ref.listen(authControllerProvider.select((s) => s.user?.id), (_, _) {
      state = {
        for (final post in state.values)
          post.id: post.withVote(
            upvotes: post.upvotes,
            downvotes: post.downvotes,
            myVote: null,
          ),
      };
    });
    return {};
  }

  void upsertAll(Iterable<TierListPost> posts) {
    state = {
      ...state,
      for (final post in posts)
        post.id: post.withVote(
          upvotes: post.upvotes,
          downvotes: post.downvotes,
          myVote: state[post.id]?.myVote,
        ),
    };
  }

  void remove(int id) => state = {...state}..remove(id);

  void adjustCommentCount(int id, int delta) {
    final post = state[id];
    if (post == null) return;
    _put(post.withCommentCount(post.commentCount + delta));
  }

  /// Applies the vote immediately, then reconciles with the server. Rolls back
  /// and rethrows on failure. Taps are ignored while a vote is in flight.
  Future<void> toggleUpvote(int id) async {
    final before = state[id];
    if (before == null || !_voting.add(id)) return;

    _applyVote(
      id,
      VoteResult.optimisticUpvote(
        myVote: before.myVote,
        upvotes: before.upvotes,
        downvotes: before.downvotes,
      ),
    );
    try {
      _applyVote(
        id,
        await ref.read(communityRepositoryProvider).voteTierList(id, 1),
      );
    } catch (_) {
      _applyVote(
        id,
        VoteResult(
          value: before.myVote,
          upvotes: before.upvotes,
          downvotes: before.downvotes,
        ),
      );
      rethrow;
    } finally {
      _voting.remove(id);
    }
  }

  void _applyVote(int id, VoteResult vote) {
    final post = state[id];
    if (post == null) return;
    _put(
      post.withVote(
        upvotes: vote.upvotes,
        downvotes: vote.downvotes,
        myVote: vote.value,
      ),
    );
  }

  void _put(TierListPost post) => state = {...state, post.id: post};
}

final postStoreProvider = NotifierProvider<PostStore, Map<int, TierListPost>>(
  PostStore.new,
);
