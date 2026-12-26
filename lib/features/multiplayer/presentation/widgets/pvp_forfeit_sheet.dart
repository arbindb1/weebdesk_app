import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Mid-match "leave and forfeit?" sheet. Pops `true` when the player confirms.
class PvpForfeitSheet extends StatelessWidget {
  const PvpForfeitSheet({super.key, required this.ranked});

  final bool ranked;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(
              'Forfeit this match?',
              style: text.titleLarge!.copyWith(color: t.ink),
            ),
            Text(
              ranked
                  ? 'Leaving counts as a loss and costs you Elo.'
                  : 'Leaving counts as a loss for this duel.',
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: t.inkMuted),
            ),
            SizedBox(
              width: double.infinity,
              child: ArcadeButton(
                label: 'Forfeit Match',
                icon: Icons.flag_rounded,
                accent: t.redFlag,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ArcadeButton(
                label: 'Keep Playing',
                accent: t.surface,
                variant: ArcadeButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
