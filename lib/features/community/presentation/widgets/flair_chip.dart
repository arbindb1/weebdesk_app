import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/post_flair.dart';

class FlairChip extends StatelessWidget {
  const FlairChip({super.key, required this.flair});

  final PostFlair flair;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(flair.label, style: const TextStyle(fontSize: 11)),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      backgroundColor: ArcadeTheme.accent.withValues(alpha: 0.25),
      side: BorderSide.none,
    );
  }
}
