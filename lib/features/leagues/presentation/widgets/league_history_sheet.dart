import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_dotted_rule.dart';
import '../../../../core/ui/arcade_error_card.dart';
import '../../application/league_controller.dart';
import '../../domain/league_models.dart';
import '../league_tier_style.dart';

/// Last 8 settled weeks.
class LeagueHistorySheet extends ConsumerWidget {
  const LeagueHistorySheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(leagueHistoryProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Past weeks', style: context.arcadeText.headlineSmall),
        const SizedBox(height: 12),
        history.when(
          skipLoadingOnRefresh: false,
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ArcadeErrorCard(
            message: apiErrorMessage(error),
            accent: context.arcade.connections,
            onRetry: () => ref.invalidate(leagueHistoryProvider),
          ),
          data: (items) => items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No finished weeks yet.',
                    textAlign: TextAlign.center,
                    style: context.arcadeText.bodyLarge,
                  ),
                )
              : Column(
                  children: [
                    for (final (i, item) in items.take(8).indexed) ...[
                      if (i > 0) const ArcadeDottedRule(),
                      _HistoryRow(item: item),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item});

  final LeagueHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final (icon, label, fill) = switch (item.outcome) {
      LeagueOutcome.promoted => (
        Icons.arrow_upward_rounded,
        'Promoted',
        t.blindRank,
      ),
      LeagueOutcome.stayed => (Icons.remove_rounded, 'Held', t.divider),
      LeagueOutcome.demoted => (
        Icons.arrow_downward_rounded,
        'Demoted',
        t.redFlag,
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // The division that week was played in.
          LeagueEmblem(level: item.previousTier),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.weekKey, style: text.titleMedium),
                Text(
                  '${leagueTierName(item.previousTier)} • #${item.finalRank} • '
                  '${item.weeklyXp} XP',
                  style: text.bodySmall!.tabular,
                ),
              ],
            ),
          ),
          Semantics(
            label: label,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: t.outline,
              ),
              child: Icon(icon, size: 18, color: t.ink),
            ),
          ),
        ],
      ),
    );
  }
}
