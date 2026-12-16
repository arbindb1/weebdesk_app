import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/league_controller.dart';
import '../league_tier_style.dart';

/// Profile shortcut to the Leagues tab, showing the last known division.
class LeagueTierBadge extends ConsumerWidget {
  const LeagueTierBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tier = ref.watch(
      leagueControllerProvider.select((s) => s.snapshot?.tier),
    );
    final label = tier?.name ?? 'Weekly League';

    return ArcadeTile(
      key: const Key('league-tier-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      semanticLabel: '$label. Open leagues',
      onTap: () => context.go('/leagues'),
      child: Row(
        children: [
          LeagueEmblem(level: tier?.level ?? 1),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: context.arcadeText.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.arrow_forward_rounded, color: context.arcade.ink),
        ],
      ),
    );
  }
}
