import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/auth/presentation/auth_gate.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_sheet.dart';
import '../../community/application/community_feed_controller.dart';
import '../../community/application/post_store.dart';
import '../application/tier_list_controller.dart';
import '../data/tier_list_repository.dart';
import '../domain/tier_rank.dart';
import 'widgets/tier_list_form_sheet.dart';
import 'widgets/tier_row.dart';
import 'widgets/unranked_pool.dart';

/// Building is login-free; only publishing asks for an account.
class TierListScreen extends ConsumerWidget {
  const TierListScreen({super.key});

  Future<void> _publish(BuildContext context, WidgetRef ref) async {
    final authed = await ensureAuthenticated(
      context,
      ref,
      message: 'Sign in to publish your tier list.',
    );
    if (!authed || !context.mounted) return;

    final published = await showArcadeSheet<bool>(
      context,
      TierListFormSheet(
        heading: 'Publish tier list',
        submitLabel: 'Publish',
        onSubmit: (title, description) async {
          final post = await ref
              .read(tierListRepositoryProvider)
              .create(
                title: title,
                description: description,
                items: ref.read(tierListControllerProvider).entries,
              );
          ref.read(postStoreProvider.notifier).upsertAll([post]);
          if (ref.exists(communityFeedControllerProvider)) {
            ref.read(communityFeedControllerProvider.notifier).refresh();
          }
        },
      ),
    );

    if (published == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Published to Community.')));
    }
  }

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
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(t.gutter),
                    child: Column(
                      children: [
                        Text(state.error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ArcadeButton(
                          label: 'Retry',
                          accent: accent,
                          onPressed: controller.reset,
                        ),
                      ],
                    ),
                  ),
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
              Padding(
                padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 12),
                child: ArcadeButton(
                  key: const Key('publish-tier-list-button'),
                  label: 'Publish',
                  accent: accent,
                  onPressed: state.entries.isEmpty
                      ? null
                      : () => _publish(context, ref),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
