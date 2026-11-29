import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/arcade_mode.dart';
import '../arcade_mode_style.dart';
import 'mode_status_tag.dart';
import 'round_icon_badge.dart';

/// Tall accent-filled mode card for the Quick Play grid. Fills its cell's
/// width; height grows with text scale.
class QuickPlayCard extends StatelessWidget {
  const QuickPlayCard({
    super.key,
    required this.mode,
    required this.status,
    required this.stamped,
    this.onTap,
  });

  static const double baseHeight = 184;

  final ArcadeMode mode;
  final String status;
  final bool stamped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final height = MediaQuery.textScalerOf(context).scale(baseHeight);

    return SizedBox(
      height: height,
      child: ArcadeTile(
        accent: mode.accent(t),
        filled: true,
        enabled: onTap != null,
        onTap: onTap,
        semanticLabel: '${mode.label}. $status',
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoundIconBadge(icon: mode.icon),
            const Spacer(),
            Text(
              mode.label.toUpperCase(),
              style: context.arcadeText.headlineSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            ModeStatusTag(label: status, stamped: stamped),
          ],
        ),
      ),
    );
  }
}
