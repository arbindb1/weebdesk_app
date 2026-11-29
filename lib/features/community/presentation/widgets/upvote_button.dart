import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';

/// Score with an upvote toggle. State is shown by icon shape, not only color.
class UpvoteButton extends StatelessWidget {
  const UpvoteButton({
    super.key,
    required this.score,
    required this.active,
    required this.onTap,
  });

  final int score;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return ArcadePressable(
      semanticLabel: '${active ? 'Remove upvote' : 'Upvote'}, score $score',
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.arrow_circle_up : Icons.arrow_circle_up_outlined,
            color: active ? t.tierList : t.paperMuted,
          ),
          Text('$score', style: context.arcadeText.labelLarge!.tabular),
        ],
      ),
    );
  }
}
