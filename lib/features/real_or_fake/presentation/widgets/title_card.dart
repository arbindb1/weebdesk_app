import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Centered title. While [correct] is set the card fills green or red and
/// shows a matching icon and label.
class TitleCard extends StatelessWidget {
  const TitleCard({super.key, required this.title, this.correct});

  final String title;
  final bool? correct;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final verdict = correct;

    return Container(
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: switch (verdict) {
          true => t.hintExact,
          false => t.redFlag,
          null => t.surface,
        },
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      // Scrolls instead of overflowing on short screens or large text.
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (verdict != null) ...[
                Icon(
                  verdict ? Icons.check_circle : Icons.cancel,
                  size: 40,
                  color: t.ink,
                ),
                Text(verdict ? 'CORRECT' : 'WRONG', style: text.titleLarge),
                const SizedBox(height: 12),
              ],
              Text(
                title.toUpperCase(),
                key: const Key('real-or-fake-title'),
                textAlign: TextAlign.center,
                style: text.displaySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
