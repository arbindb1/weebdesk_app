import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

class VsBadge extends StatelessWidget {
  const VsBadge({super.key});

  static const double size = 56;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.malClash,
        borderRadius: t.borderRadius,
        border: Border.all(color: t.ink, width: 3),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'VS',
          style: context.arcadeText.headlineMedium!.copyWith(color: t.ink),
        ),
      ),
    );
  }
}
