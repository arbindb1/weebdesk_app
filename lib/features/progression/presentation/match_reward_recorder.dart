import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/progression_controller.dart';
import '../domain/player_progression.dart';
import 'match_reward_banner.dart';

/// Drop into a result view: records the match exactly once when it first
/// appears (State lifecycle guards against rebuilds), then shows the reward.
/// Shows nothing if offline, rejected, or the match was already counted.
///
/// Give it a fresh `key` per match so a new result records again.
class MatchRewardRecorder extends ConsumerStatefulWidget {
  const MatchRewardRecorder({
    super.key,
    required this.source,
    required this.won,
    this.score = 0,
    this.roundsPlayed = 1,
    this.metadata,
    this.idempotencyKey,
  });

  /// Stable key for results that can be reopened (e.g. a daily puzzle).
  final String? idempotencyKey;
  final String source;
  final bool won;
  final int score;
  final int roundsPlayed;
  final Map<String, dynamic>? metadata;

  @override
  ConsumerState<MatchRewardRecorder> createState() =>
      _MatchRewardRecorderState();
}

class _MatchRewardRecorderState extends ConsumerState<MatchRewardRecorder> {
  RecordMatchResult? _result;

  @override
  void initState() {
    super.initState();
    _record();
  }

  Future<void> _record() async {
    final result = await ref
        .read(progressionControllerProvider.notifier)
        .recordMatch(
          source: widget.source,
          won: widget.won,
          score: widget.score,
          roundsPlayed: widget.roundsPlayed,
          metadata: widget.metadata,
          idempotencyKey: widget.idempotencyKey,
        );
    if (mounted && result != null && !result.duplicate) {
      setState(() => _result = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (result == null) return const SizedBox.shrink();
    return MatchRewardBanner(
      award: result.awarded,
      progression: result.progression,
    );
  }
}
