import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/fx/combo_flame.dart';
import '../../../../core/ui/arcade_chip_label.dart';
import '../../../../core/ui/arcade_icon_tile.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';

/// Slim top bar: back, current streak, best run.
class StreakBar extends StatelessWidget {
  const StreakBar({super.key, required this.streak, required this.best});

  final int streak;
  final int best;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 4),
      child: Row(
        children: [
          if (Navigator.of(context).canPop()) ...[
            ArcadeIconTile(
              icon: Icons.arrow_back,
              label: 'Back',
              accent: ArcadeMode.realOrFake.accent(t),
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                ComboFlame(combo: streak),
                ArcadeChipLabel('Streak $streak'),
                ArcadeChipLabel('Best $best'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
