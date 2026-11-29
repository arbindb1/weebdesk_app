import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import 'arena_contender.dart';

/// A 1v1 matchup. [winnerId] is the player's pick; [crowdWinnerId] is the
/// server's verdict, shown as feedback only.
@immutable
class ArenaMatch {
  const ArenaMatch({
    required this.left,
    required this.right,
    this.winnerId,
    this.crowdWinnerId,
  });

  factory ArenaMatch.fromJson(Json json) => ArenaMatch(
    left: ArenaContender.fromJson(json['left'] as Json),
    right: ArenaContender.fromJson(json['right'] as Json),
  );

  final ArenaContender left;
  final ArenaContender right;
  final int? winnerId;
  final int? crowdWinnerId;

  ArenaContender? get winner => switch (winnerId) {
    null => null,
    final id => id == left.id ? left : right,
  };

  bool get crowdAgrees => winnerId == crowdWinnerId;

  ArenaMatch decided({required int winnerId, required int crowdWinnerId}) =>
      ArenaMatch(
        left: left,
        right: right,
        winnerId: winnerId,
        crowdWinnerId: crowdWinnerId,
      );
}

/// `Final`, `Semifinals`, ... for a round with [matches] matchups.
String arenaRoundName(int matches) => switch (matches) {
  1 => 'Final',
  2 => 'Semifinals',
  4 => 'Quarterfinals',
  _ => 'Round of ${matches * 2}',
};
