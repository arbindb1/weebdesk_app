import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/dilemma.dart';
import 'wyr_chrome.dart';

/// Verdict + Koma reaction, then Next Dilemma above the Share action.
class WyrRevealPanel extends StatelessWidget {
  const WyrRevealPanel({
    super.key,
    required this.verdict,
    required this.mood,
    required this.onNext,
    required this.onShare,
    required this.sharing,
  });

  final DilemmaVerdict verdict;
  final MascotMood mood;
  final VoidCallback onNext;
  final VoidCallback onShare;
  final bool sharing;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            MascotAvatar(mood: mood, size: 52),
            const SizedBox(width: 10),
            Expanded(child: VerdictPill(verdict)),
          ],
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('wyr-next'),
          label: 'Next Dilemma',
          icon: Icons.arrow_forward_rounded,
          accent: t.dailyDrop,
          onPressed: onNext,
        ),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('wyr-share'),
          label: 'Share',
          icon: Icons.ios_share,
          accent: t.malClash,
          variant: ArcadeButtonVariant.outline,
          onPressed: sharing ? null : onShare,
        ),
      ],
    );
  }
}
