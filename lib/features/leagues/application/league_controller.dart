import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../progression/application/progression_controller.dart';
import '../data/league_repository.dart';
import '../domain/league_models.dart';

@immutable
class LeagueState {
  const LeagueState({this.snapshot, this.error, this.synced = false});

  final LeagueSnapshot? snapshot;

  /// Why the last refresh failed. [snapshot] is then the saved copy.
  final String? error;

  /// True once the server has answered in this app session.
  final bool synced;
}

/// This week's league, cached for instant and offline rendering. Nothing is
/// fetched until [refresh] is called, so reading the tier badge elsewhere
/// does not enrol the player.
class LeagueController extends Notifier<LeagueState> {
  Future<void>? _refreshing;
  final Set<int> _claimed = {};
  final Set<int> _presented = {};

  LeagueRepository get _repo => ref.read(leagueRepositoryProvider);

  @override
  LeagueState build() => LeagueState(snapshot: _repo.readCache());

  /// Re-fetches `/leagues/current`. Keeps the cached snapshot on failure.
  Future<void> refresh() =>
      _refreshing ??= _fetch().whenComplete(() => _refreshing = null);

  Future<void> _fetch() async {
    try {
      var fresh = await _repo.fetchCurrentLeague();
      // A response that left before the claim must not bring the modal back.
      if (_claimed.contains(fresh.unclaimedResult?.participantId)) {
        fresh = fresh.withoutUnclaimedResult();
      }
      state = LeagueState(snapshot: fresh, synced: true);
      await _repo.writeCache(fresh);
    } catch (e) {
      debugPrint('League refresh failed: $e');
      state = LeagueState(
        snapshot: state.snapshot,
        error: apiErrorMessage(e),
        synced: state.synced,
      );
    }
  }

  /// True only the first time a result is offered to the auto-opening modal.
  bool takePresentation(int participantId) => _presented.add(participantId);

  /// Claims the reward and syncs coins. Throws when the request fails.
  Future<void> claimReward() async {
    final shown = state.snapshot?.unclaimedResult?.participantId;
    final claim = await _repo.claimReward();

    if (shown != null) _claimed.add(shown);
    final cleared = state.snapshot?.withoutUnclaimedResult();
    state = LeagueState(snapshot: cleared, synced: state.synced);
    if (cleared != null) await _repo.writeCache(cleared);

    final progression = ref.read(progressionControllerProvider.notifier);
    final coins = claim.coins;
    if (coins != null) await progression.applyCoins(coins);
    unawaited(progression.refresh());
    unawaited(refresh());
  }
}

final leagueControllerProvider =
    NotifierProvider<LeagueController, LeagueState>(LeagueController.new);

final leagueHistoryProvider =
    FutureProvider.autoDispose<List<LeagueHistoryItem>>(
      (ref) => ref.watch(leagueRepositoryProvider).fetchHistory(),
    );
