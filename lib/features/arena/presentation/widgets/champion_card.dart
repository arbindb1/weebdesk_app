import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/arena_contender.dart';
import '../../domain/arena_match.dart';
import '../../domain/arena_tree.dart';
import 'bracket_tree.dart';

/// 9:16 champion card with the whole bracket. Pure: precache [artFor] before
/// export. Designed for the 360x640 [ShareCardFrame].
class ChampionCard extends StatelessWidget {
  const ChampionCard({super.key, required this.champion, required this.rounds});

  final ArenaContender champion;

  /// Every decided round, first to final.
  final List<List<ArenaMatch>> rounds;

  static ImageProvider? artFor(ArenaContender champion) =>
      champion.imageUrl == null
      ? null
      : CachedNetworkImageProvider(champion.imageUrl!);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final art = artFor(champion);
    final fallback = Icon(
      Icons.emoji_events_outlined,
      color: t.arena,
      size: 40,
    );

    return Padding(
      key: const Key('arena-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('1V1 ARENA', style: text.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 80,
                  decoration: BoxDecoration(
                    color: t.inkRaised,
                    borderRadius: t.borderRadius,
                  ),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: t.borderRadius,
                    border: Border.all(color: t.arena, width: 3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: art == null
                      ? fallback
                      : Image(
                          image: art,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => fallback,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'CHAMPION',
                        style: text.labelMedium!.copyWith(
                          color: t.arena,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        champion.title.toUpperCase(),
                        key: const Key('arena-card-champion'),
                        style: text.headlineSmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: BracketTree(columns: arenaTreeColumns(rounds))),
        ],
      ),
    );
  }
}
