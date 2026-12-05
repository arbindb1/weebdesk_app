import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/kbc_verdict.dart';

/// Mascot reacting beside the verdict pill.
class KbcVerdictBadge extends StatelessWidget {
  const KbcVerdictBadge({super.key, required this.verdict});

  final KbcVerdict verdict;

  static const double mascotSize = 48;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final (mood, fill) = switch (verdict) {
      KbcVerdict.unhinged => (MascotMood.panic, t.redFlag),
      KbcVerdict.based => (MascotMood.celebrate, t.blindRank),
      KbcVerdict.spicy => (MascotMood.idle, t.arena),
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MascotAvatar(mood: mood, size: mascotSize),
        const SizedBox(width: 8),
        Flexible(
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: fill,
                border: t.outline,
                borderRadius: t.pillRadius,
                boxShadow: t.hardShadow,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  verdict.label,
                  style: context.arcadeText.titleLarge,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
