import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';

/// Shown once all four passport stamps are earned. Opens the passport.
class PassportUnlockBanner extends StatelessWidget {
  const PassportUnlockBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      key: const Key('passport-unlock-banner'),
      accent: t.redFlag,
      semanticLabel: 'Otaku Passport unlocked. Open it.',
      onTap: () => context.go('/passport'),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: t.redFlag, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OTAKU PASSPORT UNLOCKED', style: text.titleLarge),
                Text('All 4 modes cleared.', style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_rounded, color: t.ink),
        ],
      ),
    );
  }
}
