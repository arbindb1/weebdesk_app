import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_frame.dart';
import '../../../../core/ui/arcade_pill_tag.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/arcade_mode.dart';
import '../arcade_mode_style.dart';

/// Full-width card for a multiplayer mode: icon, name, tagline, player tag.
class PartyModeCard extends StatelessWidget {
  const PartyModeCard({
    super.key,
    required this.mode,
    required this.tag,
    required this.onTap,
  });

  final ArcadeMode mode;

  /// Short player-count line, e.g. `3–8P · ROOM / PASS`.
  final String tag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      filled: true,
      accent: mode.accent(t),
      semanticLabel: '${mode.label}, $tag',
      enabled: onTap != null,
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          ArcadeIconFrame(
            color: t.surface,
            size: 48,
            child: Icon(mode.icon, size: 26, color: t.ink),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ArcadePillTag(tag),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(mode.label, style: text.titleLarge, maxLines: 1),
                ),
                Text(
                  mode.tagline,
                  style: text.bodySmall!.copyWith(color: t.ink),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
