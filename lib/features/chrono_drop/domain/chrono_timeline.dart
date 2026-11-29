import 'package:flutter/foundation.dart';

import 'chrono_anime.dart';

/// Which side of the anchor the dealt card is guessed to belong on.
enum ChronoSide { before, after }

/// Cards already on the table, oldest first. Immutable.
///
/// Two cards from the same season are interchangeable: either order is right.
@immutable
class ChronoTimeline {
  const ChronoTimeline._(this.entries, this.anchor);

  ChronoTimeline.start(ChronoAnime anchor)
    : this._(List.unmodifiable([anchor]), anchor);

  final List<ChronoAnime> entries;

  /// The first card of the run; BEFORE / AFTER is judged against it.
  final ChronoAnime anchor;

  bool fitsSide(ChronoAnime card, ChronoSide side) {
    final order = card.compareRelease(anchor);
    return side == ChronoSide.before ? order <= 0 : order >= 0;
  }

  /// Gap `i` sits above `entries[i]`; gap `entries.length` is the bottom.
  bool fitsGap(ChronoAnime card, int gap) {
    if (gap < 0 || gap > entries.length) return false;
    if (gap > 0 && entries[gap - 1].compareRelease(card) > 0) return false;
    return gap == entries.length || card.compareRelease(entries[gap]) <= 0;
  }

  /// Adds [card] at its true chronological position.
  ChronoTimeline insert(ChronoAnime card) {
    final index = entries.indexWhere((e) => card.compareRelease(e) < 0);
    final next = [...entries]..insert(index < 0 ? entries.length : index, card);
    return ChronoTimeline._(List.unmodifiable(next), anchor);
  }
}
