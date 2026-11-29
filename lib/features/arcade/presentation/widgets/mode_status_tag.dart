import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Small white pill with ink outline, e.g. "PLAY" or "✓ DONE TODAY".
class ModeStatusTag extends StatelessWidget {
  const ModeStatusTag({super.key, required this.label, this.stamped = false});

  final String label;
  final bool stamped;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stamped) ...[
            Icon(Icons.check_rounded, size: 14, color: t.ink),
            const SizedBox(width: 2),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: context.arcadeText.labelMedium!.tabular,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
