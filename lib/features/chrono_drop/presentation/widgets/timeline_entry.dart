import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/chrono_anime.dart';
import 'chrono_thumb.dart';
import 'timeline_rail.dart';

/// A placed card on the timeline, with its release year and season.
class TimelineEntry extends StatelessWidget {
  const TimelineEntry({super.key, required this.anime, this.pinned = false});

  final ChronoAnime anime;

  /// The run's anchor: accent fill and a pin.
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Semantics(
      label: '${pinned ? 'Anchor. ' : ''}${anime.title}, ${anime.released}',
      excludeSemantics: true,
      child: TimelineRail(
        dotColor: pinned ? t.chronoDrop : t.surface,
        child: Container(
          margin: const EdgeInsets.fromLTRB(0, 4, 4, 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: pinned ? t.chronoDrop : t.surface,
            borderRadius: t.borderRadius,
            border: t.outline,
            boxShadow: [BoxShadow(color: t.ink, offset: const Offset(4, 4))],
          ),
          child: Row(
            children: [
              ChronoThumb(anime: anime, width: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anime.title,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      anime.released.toUpperCase(),
                      style: text.titleLarge!.tabular,
                    ),
                  ],
                ),
              ),
              if (pinned) Icon(Icons.push_pin_rounded, color: t.ink, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
