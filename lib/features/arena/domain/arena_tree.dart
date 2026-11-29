import 'arena_contender.dart';
import 'arena_match.dart';

/// Orders a finished bracket into tree columns: first every round-one
/// contender, then each round's winners, ending with the champion.
///
/// The server shuffles winners between rounds, so the order is rebuilt from
/// the final backwards. Slot `i` of a column is then fed by slots `2i` and
/// `2i + 1` of the column before it, and no connector lines cross.
List<List<ArenaContender>> arenaTreeColumns(List<List<ArenaMatch>> rounds) {
  var matches = rounds.last;
  final columns = <List<ArenaContender>>[
    [matches.single.winner!],
  ];

  for (var r = rounds.length - 1; r >= 0; r--) {
    final contenders = [
      for (final m in matches) ...[m.left, m.right],
    ];
    columns.insert(0, contenders);
    if (r > 0) {
      matches = [
        for (final c in contenders)
          rounds[r - 1].firstWhere((m) => m.winnerId == c.id),
      ];
    }
  }
  return columns;
}
