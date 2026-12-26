import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

enum LeagueBoard { weekly, globalElo }

/// Two-segment "Weekly League | Global Elo" control.
class LeagueModeSwitcher extends StatelessWidget {
  const LeagueModeSwitcher({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final LeagueBoard value;
  final ValueChanged<LeagueBoard> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 12),
      child: SegmentedButton<LeagueBoard>(
        key: const Key('league-mode-switcher'),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: LeagueBoard.weekly,
            label: Text('Weekly League'),
            icon: Icon(Icons.emoji_events_rounded),
          ),
          ButtonSegment(
            value: LeagueBoard.globalElo,
            label: Text('Global Elo'),
            icon: Icon(Icons.public_rounded),
          ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
