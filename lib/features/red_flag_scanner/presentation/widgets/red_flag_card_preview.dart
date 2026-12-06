import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';

/// On-screen preview of the 9:16 card (same widget as the export).
class RedFlagCardPreview extends StatelessWidget {
  const RedFlagCardPreview({super.key, required this.card});

  final Widget card;

  static const double height = 400;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return SizedBox(
      height: height,
      child: Center(
        child: Container(
          // Padding keeps the card from painting over its outline.
          padding: EdgeInsets.all(t.borderWidth),
          decoration: BoxDecoration(
            color: t.canvas,
            border: t.outline,
            boxShadow: t.hardShadow,
          ),
          child: FittedBox(child: ShareCardFrame(child: card)),
        ),
      ),
    );
  }
}
