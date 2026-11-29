import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Centered spaced-out wordmark between two thin rules.
class ArcadeFooterMark extends StatelessWidget {
  const ArcadeFooterMark(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    Widget rule() => Expanded(child: Container(height: 2, color: t.divider));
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
