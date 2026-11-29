import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/tier_list_repository.dart';
import '../domain/tier_entry.dart';
import '../domain/tier_item.dart';
import '../domain/tier_rank.dart';

class TierListState {
  const TierListState({
    required this.unranked,
    required this.tiers,
    this.isLoading = false,
    this.error,
  });

  factory TierListState.empty({bool isLoading = false, String? error}) {
    return TierListState(
      unranked: const [],
      tiers: {for (final rank in TierRank.values) rank: const []},
      isLoading: isLoading,
      error: error,
    );
  }

  final List<TierItem> unranked;
  final Map<TierRank, List<TierItem>> tiers;
  final bool isLoading;
  final String? error;

  /// The ranked items in the shape the API stores.
  List<TierEntry> get entries => [
    for (final rank in TierRank.values)
      for (final item in tiers[rank]!) TierEntry(rank: rank, animeId: item.id),
  ];
}

class TierListController extends Notifier<TierListState> {
  @override
  TierListState build() {
    Future.microtask(_load);
    return TierListState.empty(isLoading: true);
  }

  Future<void> _load() async {
    try {
      final pool = await ref.read(tierListRepositoryProvider).fetchPool();
      state = TierListState(unranked: pool, tiers: TierListState.empty().tiers);
    } catch (error) {
      state = TierListState.empty(error: apiErrorMessage(error));
    }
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

    state = TierListState(unranked: unranked, tiers: tiers);
  }

  Future<void> reset() async {
    if (state.isLoading) return;
    state = TierListState.empty(isLoading: true);
    await _load();
  }
}

final tierListControllerProvider =
    NotifierProvider<TierListController, TierListState>(TierListController.new);
