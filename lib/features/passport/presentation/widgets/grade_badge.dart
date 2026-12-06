import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/character_matcher.dart';

/// Guild Grade sticker. Special Grade gets the loud red fill.
class GradeBadge extends StatelessWidget {
  const GradeBadge({super.key, required this.grade});

  final GuildGrade grade;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final special = grade == GuildGrade.special;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: special ? t.redFlag : t.dailyDrop,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      child: Text(
        grade.label,
        maxLines: 1,
        style: context.arcadeText.labelMedium!.copyWith(letterSpacing: 0.8),
      ),
    );
  }
}
