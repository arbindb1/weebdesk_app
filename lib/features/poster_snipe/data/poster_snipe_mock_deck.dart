import '../domain/poster_puzzle.dart';

/// Offline puzzles. Their posters are painted locally from the title, so no
/// image assets are needed.
abstract final class PosterSnipeMockDeck {
  static const List<String> titles = [
    'Fullmetal Alchemist',
    'Attack on Titan',
    'Death Note',
    'Cowboy Bebop',
    'Steins;Gate',
    'One Punch Man',
    'Demon Slayer',
    'Spy x Family',
    'Jujutsu Kaisen',
    'Frieren',
    'Naruto',
    'Haikyu!!',
  ];

  /// Same date, same puzzle.
  static PosterPuzzle puzzleFor(String dateKey) {
    final seed = int.tryParse(dateKey.replaceAll('-', '')) ?? 0;
    return PosterPuzzle(id: '$kLocalPosterPrefix${seed % titles.length}');
  }

  static String titleOf(String puzzleId) {
    final index = int.tryParse(puzzleId.substring(kLocalPosterPrefix.length));
    return titles[(index ?? 0) % titles.length];
  }

  static bool matches(String puzzleId, String guess) =>
      _normalize(guess) == _normalize(titleOf(puzzleId));

  static List<String> search(String query) {
    final q = _normalize(query);
    if (q.isEmpty) return const [];
    return titles.where((t) => _normalize(t).contains(q)).toList();
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
}
