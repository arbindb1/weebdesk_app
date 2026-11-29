import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/tier_list_controller.dart';
import '../domain/tier_item.dart';
import '../domain/tier_rank.dart';
import 'widgets/tier_item_chip.dart';
import 'widgets/tier_row.dart';

class TierListScreen extends ConsumerWidget {
  const TierListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tierListControllerProvider);
    final controller = ref.read(tierListControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tier List Builder'),
        actions: [
          IconButton(
            onPressed: controller.reset,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        for (final rank in TierRank.values)
                          TierRow(
                            rank: rank,
                            items: state.tiers[rank]!,
                            onAccept: (item) => controller.moveItem(item, rank),
                          ),
                      ],
                    ),
                  ),
                  _UnrankedPool(items: state.unranked, controller: controller),
                ],
              ),
            ),
    );
  }
}

class _UnrankedPool extends StatelessWidget {
  const _UnrankedPool({required this.items, required this.controller});

  final List<TierItem> items;
  final TierListController controller;

  @override
  Widget build(BuildContext context) {
    return DragTarget<TierItem>(
      onAcceptWithDetails: (details) => controller.moveItem(details.data, null),
      builder: (context, candidateData, rejectedData) {
        return Container(
          key: const Key('unranked-pool'),
          constraints: const BoxConstraints(minHeight: 100),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
            ),
          ),
          child: items.isEmpty
              ? const Center(child: Text('Drag anime here to unrank'))
              : Wrap(
                  children: [
                    for (final item in items)
                      TierItemChip(key: Key('tier-item-${item.id}'), item: item),
                  ],
                ),
        );
      },
    );
  }
}
