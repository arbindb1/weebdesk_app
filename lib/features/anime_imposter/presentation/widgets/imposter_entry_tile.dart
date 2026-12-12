import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pill_tag.dart';
import '../../../../core/ui/arcade_tile.dart';

/// Home Hub entry for Anime Imposter (multiplayer / party).
class ImposterEntryTile extends StatelessWidget {
  const ImposterEntryTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      key: const Key('mode-animeImposter'),
      filled: true,
      accent: t.tierList,
      semanticLabel: 'Anime Imposter, play with friends',
      onTap: onTap,
      child: Row(
        children: [
          const Icon(Icons.groups_rounded, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ArcadePillTag('MULTIPLAYER'),
                const SizedBox(height: 4),
                Text('Anime Imposter', style: text.titleLarge, maxLines: 1),
                Text(
                  'Online room or pass the phone',
                  style: text.bodySmall!.copyWith(color: t.ink),
                  maxLines: 1,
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
