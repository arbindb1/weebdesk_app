import '../../../core/network/json.dart';

/// Server truth after a vote. Casting the same value twice retracts it.
class VoteResult {
  const VoteResult({
    required this.value,
    required this.upvotes,
    required this.downvotes,
  });

  factory VoteResult.fromJson(Json json) => VoteResult(
    value: json['value'] == null ? null : jsonInt(json['value']),
    upvotes: jsonInt(json['upvotes_count']),
    downvotes: jsonInt(json['downvotes_count']),
  );

  /// What an upvote tap should produce before the server answers.
  factory VoteResult.optimisticUpvote({
    required int? myVote,
    required int upvotes,
    required int downvotes,
  }) {
    final retracting = myVote == 1;
    return VoteResult(
      value: retracting ? null : 1,
      upvotes: upvotes + (retracting ? -1 : 1),
      downvotes: downvotes - (myVote == -1 ? 1 : 0),
    );
  }

  final int? value;
  final int upvotes;
  final int downvotes;
}
