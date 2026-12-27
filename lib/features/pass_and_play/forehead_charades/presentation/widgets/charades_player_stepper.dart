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
    this.keyPrefix = 'charades',
  });

  final int value;
  final Color accent;
  final ValueChanged<int> onChanged;

  /// The other party games reuse this stepper under their own keys.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;

    return Row(
      spacing: 12,
      children: [
        Expanded(child: Text('Players', style: text.titleMedium)),
        ArcadeIconTile(
          key: Key('$keyPrefix-players-less'),
          icon: Icons.remove_rounded,
          label: 'Fewer players (minimum $charadesMinPlayers)',
          accent: accent,
          onTap: () => onChanged(value - 1),
        ),
        Text('$value', style: text.titleLarge!.tabular),
        ArcadeIconTile(
          key: Key('$keyPrefix-players-more'),
          icon: Icons.add_rounded,
          label: 'More players (maximum $charadesMaxPlayers)',
          accent: accent,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}
