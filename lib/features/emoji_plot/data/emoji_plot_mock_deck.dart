import '../domain/emoji_puzzle.dart';

/// Offline puzzles, vaguest emoji first.
abstract final class EmojiPlotMockDeck {
  static const List<(String, List<String>)> _deck = [
    ('Attack on Titan', ['🧱', '🏃', '🗡️', '🔑', '👹', '🕊️']),
    ('Death Note', ['🍎', '⚖️', '🕵️', '✍️', '📓', '💀']),
    ('One Piece', ['🌊', '🍖', '⚔️', '🗺️', '👒', '🏴‍☠️']),
    ('Fullmetal Alchemist', ['👬', '⭕', '🎖️', '🦾', '🛡️', '⚗️']),
    ('Spy x Family', ['🏠', '🥜', '🔪', '🔮', '🕵️', '👨‍👩‍👧']),
    ('Haikyu!!', ['🏫', '🧡', '🐦‍⬛', '👑', '🦘', '🏐']),
    ('Demon Slayer', ['🏔️', '🎋', '📦', '🌊', '👹', '🗡️']),
    ('Your Name', ['🏙️', '⛩️', '🎀', '☄️', '🔄', '📱']),
    ('Frieren', ['⏳', '🌼', '⚰️', '🧝‍♀️', '🪄', '🗺️']),
    ('One Punch Man', ['🛒', '🦸', '🥱', '🧑‍🦲', '👊', '💥']),
  ];

  static List<String> get titles => [for (final entry in _deck) entry.$1];

  /// Same date, same puzzle.
  static EmojiPuzzle puzzleFor(String dateKey) {
    final seed = int.tryParse(dateKey.replaceAll('-', '')) ?? 0;
    final index = seed % _deck.length;
    return EmojiPuzzle(id: '$kLocalEmojiPrefix$index', emojis: _deck[index].$2);
  }

  static String titleOf(String puzzleId) {
    final index = int.tryParse(puzzleId.substring(kLocalEmojiPrefix.length));
    return _deck[(index ?? 0) % _deck.length].$1;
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
