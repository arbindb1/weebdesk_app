import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Crisp ink pill with a short uppercase label, e.g. "1v1" or "DAILY".
class ArcadePillTag extends StatelessWidget {
  const ArcadePillTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: t.ink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.arcadeText.labelMedium!.copyWith(
          color: t.surface,
          fontSize: 11,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
