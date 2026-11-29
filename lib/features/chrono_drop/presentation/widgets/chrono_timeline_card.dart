import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/chrono_anime.dart';
import '../../domain/chrono_timeline.dart';
import 'timeline_rail.dart';

/// 9:16 timeline card. Pure and text-only, so export never waits on the
/// network. Designed for the 360x640 [ShareCardFrame].
class ChronoTimelineCard extends StatelessWidget {
  const ChronoTimelineCard({
    super.key,
    required this.timeline,
    required this.streak,
    this.missed,
  });

  final ChronoTimeline timeline;
  final int streak;

  /// The card that ended the run; shown in its true place, marked.
  final ChronoAnime? missed;

  static const int maxRows = 6;

  /// At most [maxRows] cards, oldest first, spread evenly across the run.
  /// The oldest, the newest, and [missed] are always kept.
  static List<ChronoAnime> highlights(
    List<ChronoAnime> all,
    ChronoAnime? missed,
  ) {
    if (all.length <= maxRows) return all;
    final picks = [
      for (var i = 0; i < maxRows; i++)
        all[(i * (all.length - 1) / (maxRows - 1)).round()],
    ];
    if (missed != null && !picks.contains(missed)) {
      final at = all.indexOf(missed);
      // Swap out the inner pick closest to the missed card.
      var nearest = 1;
      for (var i = 2; i < maxRows - 1; i++) {
        if ((all.indexOf(picks[i]) - at).abs() <
            (all.indexOf(picks[nearest]) - at).abs()) {
          nearest = i;
        }
      }
      picks[nearest] = missed;
    }
    return picks;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final miss = missed;
    final all = miss == null ? timeline.entries : timeline.insert(miss).entries;
    final shown = highlights(all, miss);
    final hidden = all.length - shown.length;

    return Padding(
      key: const Key('chrono-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CHRONODROP · MY TIMELINE',
            style: text.labelMedium!.copyWith(
              color: t.inkMuted,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 6),
          Text('STREAK $streak', style: text.displayMedium!.tabular),
          Text(
            hidden > 0 ? '+$hidden more on the timeline' : 'Oldest to newest',
            style: text.bodySmall,
          ),
          const SizedBox(height: 10),
          for (final anime in shown)
            Flexible(
              child: SizedBox(
                height: 56,
                child: _Row(
                  anime: anime,
                  pinned: anime.id == timeline.anchor.id,
                  missed: anime.id == miss?.id,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.anime, required this.pinned, required this.missed});

  final ChronoAnime anime;
  final bool pinned;
  final bool missed;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final fill = missed ? t.redFlag : (pinned ? t.chronoDrop : t.surface);

    return TimelineRail(
      dotColor: fill,
      child: Container(
        margin: const EdgeInsets.only(right: 4, top: 2, bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: t.outline,
          boxShadow: [BoxShadow(color: t.ink, offset: const Offset(4, 4))],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              child: Text('${anime.year}', style: text.titleLarge!.tabular),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                anime.title,
                style: text.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (missed) Icon(Icons.close_rounded, size: 18, color: t.ink),
            if (pinned) Icon(Icons.push_pin_rounded, size: 16, color: t.ink),
          ],
        ),
      ),
    );
  }
}
