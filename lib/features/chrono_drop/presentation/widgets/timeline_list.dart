import 'package:flutter/material.dart';

import '../../domain/chrono_timeline.dart';
import 'timeline_entry.dart';
import 'timeline_gap.dart';

/// Rows of the vertical timeline, oldest on top. With [showGaps], a drop slot
/// sits above, between, and below the placed cards.
List<Widget> timelineRows(
  ChronoTimeline timeline, {
  required bool showGaps,
  required ValueChanged<int>? onGap,
}) {
  final entries = timeline.entries;

  Widget gap(int i) => TimelineGap(
    key: Key('chrono-gap-$i'),
    semanticLabel: i == 0
        ? 'Drop before ${entries.first.title}'
        : i == entries.length
        ? 'Drop after ${entries.last.title}'
        : 'Drop between ${entries[i - 1].title} and ${entries[i].title}',
    onTap: onGap == null ? null : () => onGap(i),
  );

  return [
    for (var i = 0; i < entries.length; i++) ...[
      if (showGaps) gap(i),
      TimelineEntry(
        key: ValueKey(entries[i].id),
        anime: entries[i],
        pinned: entries[i].id == timeline.anchor.id,
      ),
    ],
    if (showGaps) gap(entries.length),
  ];
}
