import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/tier_list_controller.dart';
import '../domain/tier_rank.dart';
import 'widgets/tier_row.dart';
import 'widgets/unranked_pool.dart';

/// A login-free ranking board, for fun only: nothing is saved or scored.
class TierListScreen extends ConsumerWidget {
  const TierListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tierListControllerProvider);
    final controller = ref.read(tierListControllerProvider.notifier);
    final t = context.arcade;
    final accent = t.tierList;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ArcadeScreenHeader(
              title: 'Tier List',
              eyebrow: 'Rank S to F',
              accent: accent,
              actions: [
                ArcadeIconTile(
                  icon: Icons.refresh,
                  label: 'Reset',
                  accent: accent,
                  onTap: controller.reset,
                ),
              ],
            ),
            if (state.isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (state.error != null)
              Expanded(
                child: ArcadeErrorView(
                  message: state.error!,
                  accent: accent,
                  onRetry: controller.reset,
                ),
              )
            else ...[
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
              UnrankedPool(
                items: state.unranked,
                onAccept: (item) => controller.moveItem(item, null),
              ),
              SizedBox(height: t.gutter),
            ],
          ],
        ),
      ),
    );
  }
}
