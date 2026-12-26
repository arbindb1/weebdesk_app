import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

class VsBadge extends StatelessWidget {
  const VsBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ArcadePalette.slashRed,
        shape: BoxShape.circle,
        border: Border.all(color: t.ink, width: t.borderWidth),
      ),
      child: Text(
        'VS',
        style: context.arcadeText.titleMedium!.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
