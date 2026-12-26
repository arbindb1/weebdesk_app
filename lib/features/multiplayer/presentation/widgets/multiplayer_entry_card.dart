import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_frame.dart';
import '../../../../core/ui/arcade_pill_tag.dart';
import '../../../../core/ui/arcade_tile.dart';

/// Home Hub entry point to the Multiplayer Arena.
class MultiplayerEntryCard extends StatelessWidget {
  const MultiplayerEntryCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      filled: true,
      accent: t.redFlag,
      semanticLabel: 'Multiplayer Arena, live 1v1 and private rooms',
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          ArcadeIconFrame(
            color: t.surface,
            size: 48,
            child: Icon(Icons.bolt_rounded, size: 28, color: t.ink),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ArcadePillTag('LIVE · RANKED 1v1'),
                const SizedBox(height: 4),
                Text(
                  'Multiplayer Arena',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge!.copyWith(color: t.ink),
                ),
                Text(
                  'Climb Elo or invite friends to a room',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall!.copyWith(color: t.ink),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: t.ink),
        ],
      ),
    );
  }
}
