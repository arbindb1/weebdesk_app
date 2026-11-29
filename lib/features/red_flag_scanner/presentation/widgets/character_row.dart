import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/scan_character.dart';
import 'character_avatar.dart';

/// One search result. Disabled when the line-up is full.
class CharacterRow extends StatelessWidget {
  const CharacterRow({
    super.key,
    required this.character,
    required this.picked,
    required this.enabled,
    required this.onTap,
  });

  final ScanCharacter character;
  final bool picked;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      accent: picked ? t.redFlag : t.inkMuted,
      semanticLabel: picked
          ? 'Remove ${character.name}'
          : 'Add ${character.name}',
      enabled: picked || enabled,
      onTap: onTap,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 48,
            child: CharacterAvatar(character: character),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  character.name,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (character.anime != null)
                  Text(
                    character.anime!,
                    style: text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            picked ? Icons.check_circle : Icons.add_circle_outline,
            color: picked ? t.redFlag : t.inkMuted,
          ),
        ],
      ),
    );
  }
}
