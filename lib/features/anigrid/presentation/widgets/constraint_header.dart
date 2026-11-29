import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import 'word_fit_text.dart';

/// Compact accent label for a row or column rule.
class ConstraintHeader extends StatelessWidget {
  const ConstraintHeader({
    super.key,
    required this.label,
    required this.accent,
  });

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      header: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(t.radius / 2),
          border: Border.all(color: t.ink, width: 2),
        ),
        child: WordFitText(
          label.toUpperCase(),
          textScaler: MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.15),
          style: context.arcadeText.labelMedium!.copyWith(
            height: 1.1,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
