import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_dotted_rule.dart';

/// Centered spaced-out wordmark between two dotted perforation rules.
class ArcadeFooterMark extends StatelessWidget {
  const ArcadeFooterMark(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    Widget rule() => const Expanded(child: ArcadeDottedRule());
    return Row(
      children: [
        rule(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label.toUpperCase(),
            style: context.arcadeText.labelMedium!.copyWith(
              color: t.inkMuted,
              letterSpacing: 4,
            ),
          ),
        ),
        rule(),
      ],
    );
  }
}
