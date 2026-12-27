import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_icon_tile.dart';
import '../../domain/charades_settings.dart';

/// How many friends are playing, 2 to 12.
class CharadesPlayerStepper extends StatelessWidget {
  const CharadesPlayerStepper({
    super.key,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final int value;
  final Color accent;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;

    return Row(
      spacing: 12,
      children: [
        Expanded(child: Text('Players', style: text.titleMedium)),
        ArcadeIconTile(
          key: const Key('charades-players-less'),
          icon: Icons.remove_rounded,
          label: 'Fewer players (minimum $charadesMinPlayers)',
          accent: accent,
          onTap: () => onChanged(value - 1),
        ),
        Text('$value', style: text.titleLarge!.tabular),
        ArcadeIconTile(
          key: const Key('charades-players-more'),
          icon: Icons.add_rounded,
          label: 'More players (maximum $charadesMaxPlayers)',
          accent: accent,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}
