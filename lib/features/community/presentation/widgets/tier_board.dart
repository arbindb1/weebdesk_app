import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tier_list/data/tier_list_repository.dart';
import '../../../tier_list/domain/tier_entry.dart';
import '../../../tier_list/domain/tier_rank.dart';
import '../../../tier_list/presentation/widgets/tier_row.dart';

/// Read-only view of a published ranking. Empty tiers are skipped.
class TierBoard extends ConsumerWidget {
  const TierBoard({super.key, required this.entries});

  final List<TierEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(tierListRepositoryProvider);

    return Column(
      children: [
        for (final rank in TierRank.values)
          if (entries.any((e) => e.rank == rank))
            TierRow(
              rank: rank,
              items: [
                for (final entry in entries)
                  if (entry.rank == rank) catalog.resolve(entry.animeId),
              ],
            ),
      ],
    );
  }
}
