import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';

/// Mid-party "leave?" sheet. Pops `true` when the player confirms.
class FibbageLeaveSheet extends StatelessWidget {
  const FibbageLeaveSheet({super.key});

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
              'Leave the party?',
              style: text.titleLarge!.copyWith(color: t.ink),
            ),
            Text(
              'You will exit this match. The remaining players continue '
              'without you.',
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: t.inkMuted),
            ),
            SizedBox(
              width: double.infinity,
              child: ArcadeButton(
                label: 'Leave Party',
                icon: Icons.logout_rounded,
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
