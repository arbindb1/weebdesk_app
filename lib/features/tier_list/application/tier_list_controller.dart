import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tier_list_repository.dart';
import '../domain/tier_item.dart';
import '../domain/tier_rank.dart';

class TierListState {
  const TierListState({
    required this.unranked,
    required this.tiers,
    this.isLoading = false,
  });

  final List<TierItem> unranked;
  final Map<TierRank, List<TierItem>> tiers;
  final bool isLoading;

  TierListState copyWith({
    List<TierItem>? unranked,
    Map<TierRank, List<TierItem>>? tiers,
    bool? isLoading,
  }) {
    return TierListState(
      unranked: unranked ?? this.unranked,
      tiers: tiers ?? this.tiers,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class TierListController extends Notifier<TierListState> {
  @override
  TierListState build() {
    Future.microtask(_load);
    return TierListState(
      unranked: const [],
      tiers: {for (final rank in TierRank.values) rank: []},
      isLoading: true,
    );
  }

  Future<void> _load() async {
    final pool = await ref.read(tierListRepositoryProvider).fetchPool();
    state = state.copyWith(unranked: pool, isLoading: false);
  }

  /// Moves [item] into [targetRank], or back to the unranked pool when null.
  void moveItem(TierItem item, TierRank? targetRank) {
    final unranked = state.unranked.where((i) => i.id != item.id).toList();
    final tiers = {
      for (final entry in state.tiers.entries)
        entry.key: entry.value.where((i) => i.id != item.id).toList(),
    };

    if (targetRank == null) {
      unranked.add(item);
    } else {
      tiers[targetRank] = [...tiers[targetRank]!, item];
    }

    state = state.copyWith(unranked: unranked, tiers: tiers);
  }

  Future<void> reset() async {
    state = state.copyWith(
      unranked: const [],
      tiers: {for (final rank in TierRank.values) rank: []},
      isLoading: true,
    );
    await _load();
  }
}

final tierListControllerProvider =
    NotifierProvider<TierListController, TierListState>(
      TierListController.new,
    );
