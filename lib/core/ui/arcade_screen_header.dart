import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_header.dart';
import 'arcade_icon_tile.dart';

/// [ArcadeHeader] with the screen gutter and, when the route can be popped, a
/// back tile. Takes over the two jobs `AppBar` did.
class ArcadeScreenHeader extends StatelessWidget {
  const ArcadeScreenHeader({
    super.key,
    required this.title,
    required this.accent,
    this.eyebrow,
    this.actions = const [],
  });

  final String title;
  final Color accent;
  final String? eyebrow;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final gutter = context.arcade.gutter;

    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (Navigator.of(context).canPop()) ...[
            ArcadeIconTile(
              icon: Icons.arrow_back,
              label: 'Back',
              accent: accent,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: ArcadeHeader(
              title: title,
              eyebrow: eyebrow,
              accent: accent,
              trailing: actions.isEmpty
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: actions,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
