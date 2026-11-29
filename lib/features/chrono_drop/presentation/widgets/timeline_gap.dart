import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import 'timeline_rail.dart';

/// Tappable slot between two placed cards.
class TimelineGap extends StatelessWidget {
  const TimelineGap({
    super.key,
    required this.semanticLabel,
    required this.onTap,
  });

  final String semanticLabel;

  /// Null while a guess is being revealed.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return TimelineRail(
      child: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 4),
        child: ArcadePressable(
          semanticLabel: semanticLabel,
          onTap: onTap,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: t.canvas,
              borderRadius: t.borderRadius,
              border: Border.all(color: t.ink, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, size: 18, color: t.ink),
                const SizedBox(width: 4),
                Text('DROP HERE', style: context.arcadeText.labelLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
