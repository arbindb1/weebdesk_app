import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/match_providers.dart';
import '../match_style.dart';

/// All / Ranked / Solo / Party / 1v1, plus a dismiss chip for the game filter.
class MatchFilterBar extends StatelessWidget {
  const MatchFilterBar({
    super.key,
    required this.filter,
    required this.gameType,
    required this.onFilter,
    required this.onClearGame,
  });

  final MatchModeFilter filter;
  final String? gameType;
  final ValueChanged<MatchModeFilter> onFilter;
  final VoidCallback onClearGame;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          for (final f in MatchModeFilter.values)
            ChoiceChip(
              key: Key('filter-${f.name}'),
              label: Text(f.label),
              selected: f == filter,
              selectedColor: t.dailyDrop,
              showCheckmark: false,
              onSelected: (_) => onFilter(f),
            ),
          if (gameType != null)
            InputChip(
              key: const Key('filter-game'),
              label: Text(gameMeta(gameType!).title),
              avatar: Icon(gameMeta(gameType!).icon, size: 16),
              onDeleted: onClearGame,
              deleteButtonTooltipMessage: 'Clear game filter',
            ),
        ],
      ),
    );
  }
}
