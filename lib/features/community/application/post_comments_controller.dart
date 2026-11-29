import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/community_repository.dart';
import '../domain/comment.dart';

class PostCommentsState {
  const PostCommentsState({required this.comments, this.isLoading = false});

  final List<Comment> comments;
  final bool isLoading;

  PostCommentsState copyWith({List<Comment>? comments, bool? isLoading}) {
    return PostCommentsState(
      comments: comments ?? this.comments,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PostCommentsController extends FamilyNotifier<PostCommentsState, String> {
  @override
  PostCommentsState build(String arg) {
    Future.microtask(_load);
    return const PostCommentsState(comments: [], isLoading: true);
  }

  Future<void> _load() async {
    final comments = await ref.read(communityRepositoryProvider).fetchComments(arg);
    state = state.copyWith(comments: comments, isLoading: false);
  }

  Future<void> addComment({
    String? parentId,
    required String author,
    required String body,
  }) async {
    final comment = await ref
        .read(communityRepositoryProvider)
        .addComment(postId: arg, parentId: parentId, author: author, body: body);
    state = state.copyWith(comments: [...state.comments, comment]);
  }
}

final postCommentsControllerProvider =
    NotifierProvider.family<PostCommentsController, PostCommentsState, String>(
      PostCommentsController.new,
    );
