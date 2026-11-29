import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../../../core/network/api_error.dart';
import '../data/community_repository.dart';
import '../domain/comment.dart';
import '../domain/vote_result.dart';
import 'post_store.dart';

class PostCommentsState {
  const PostCommentsState({
    this.comments = const [],
    this.isLoading = false,
    this.error,
  });

  /// Top-level comments, newest first, each carrying its replies.
  final List<Comment> comments;
  final bool isLoading;
  final String? error;
}

/// Loads one post with its comments and owns every comment action.
class PostCommentsController extends FamilyNotifier<PostCommentsState, int> {
  final Set<int> _voting = {};

  CommunityRepository get _repository => ref.read(communityRepositoryProvider);
  PostStore get _posts => ref.read(postStoreProvider.notifier);

  @override
  PostCommentsState build(int arg) {
    ref.listen(authControllerProvider.select((s) => s.user?.id), (_, _) {
      _setComments(
        _map(
          state.comments,
          (c) => c.withVote(
            upvotes: c.upvotes,
            downvotes: c.downvotes,
            myVote: null,
          ),
        ),
      );
    });
    Future.microtask(load);
    return const PostCommentsState(isLoading: true);
  }

  Future<void> load() async {
    state = PostCommentsState(comments: state.comments, isLoading: true);
    try {
      _posts.upsertAll([await _repository.fetchTierList(arg)]);
      final fetched = await _repository.fetchComments(arg);
      final votes = {for (final c in _flatten(state.comments)) c.id: c.myVote};
      state = PostCommentsState(
        comments: _map(
          fetched,
          (c) => c.withVote(
            upvotes: c.upvotes,
            downvotes: c.downvotes,
            myVote: votes[c.id],
          ),
        ),
      );
    } catch (error) {
      state = PostCommentsState(
        comments: state.comments,
        error: apiErrorMessage(error),
      );
    }
  }

  Future<void> addComment(String body, {int? parentId}) async {
    final comment = await _repository.addComment(arg, body, parentId: parentId);
    _setComments(
      parentId == null
          ? [comment, ...state.comments]
          : _map(
              state.comments,
              (c) => c.id == parentId
                  ? c.copyWith(replies: [...c.replies, comment])
                  : c,
            ),
    );
    _posts.adjustCommentCount(arg, 1);
  }

  Future<void> editComment(int id, String body) async {
    final updated = await _repository.updateComment(id, body);
    _setComments(
      _map(
        state.comments,
        (c) => c.id == id ? c.copyWith(body: updated.body) : c,
      ),
    );
  }

  /// Deleting a top-level comment also removes its replies.
  Future<void> deleteComment(Comment comment) async {
    await _repository.deleteComment(comment.id);
    _setComments([
      for (final c in state.comments)
        if (c.id != comment.id)
          c.copyWith(
            replies: c.replies.where((r) => r.id != comment.id).toList(),
          ),
    ]);
    _posts.adjustCommentCount(arg, -(1 + comment.replies.length));
  }

  /// Optimistic, with rollback and rethrow on failure.
  Future<void> toggleUpvote(Comment comment) async {
    if (!_voting.add(comment.id)) return;
    _applyVote(
      comment.id,
      VoteResult.optimisticUpvote(
        myVote: comment.myVote,
        upvotes: comment.upvotes,
        downvotes: comment.downvotes,
      ),
    );
    try {
      _applyVote(comment.id, await _repository.voteComment(comment.id, 1));
    } catch (_) {
      _applyVote(
        comment.id,
        VoteResult(
          value: comment.myVote,
          upvotes: comment.upvotes,
          downvotes: comment.downvotes,
        ),
      );
      rethrow;
    } finally {
      _voting.remove(comment.id);
    }
  }

  void _applyVote(int id, VoteResult vote) {
    _setComments(
      _map(
        state.comments,
        (c) => c.id == id
            ? c.withVote(
                upvotes: vote.upvotes,
                downvotes: vote.downvotes,
                myVote: vote.value,
              )
            : c,
      ),
    );
  }

  void _setComments(List<Comment> comments) {
    state = PostCommentsState(
      comments: comments,
      isLoading: state.isLoading,
      error: state.error,
    );
  }

  static List<Comment> _map(
    List<Comment> comments,
    Comment Function(Comment) change,
  ) {
    return [
      for (final c in comments)
        change(c.copyWith(replies: _map(c.replies, change))),
    ];
  }

  static Iterable<Comment> _flatten(List<Comment> comments) =>
      comments.expand((c) => [c, ...c.replies]);
}

final postCommentsControllerProvider =
    NotifierProvider.family<PostCommentsController, PostCommentsState, int>(
      PostCommentsController.new,
    );
