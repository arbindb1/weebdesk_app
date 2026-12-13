/// Setup choices. [value] is what the API expects.
enum BombCategory {
  all('all', 'All'),
  shonen('shonen', 'Shonen'),
  characters('characters', 'Characters'),
  studiosTropes('studios_tropes', 'Studios & Tropes'),
  hardcore('hardcore', 'Hardcore');

  const BombCategory(this.value, this.label);

  final String value;
  final String label;
}

enum BombDifficulty {
  all('all', 'All'),
  easy('easy', 'Easy'),
  medium('medium', 'Medium'),
  hard('hard', 'Hard');

  const BombDifficulty(this.value, this.label);

  final String value;
  final String label;
}

enum BombRounds {
  three(3, '3'),
  five(5, '5'),
  seven(7, '7'),
  endless(null, 'Endless');

  const BombRounds(this.count, this.label);

  /// Null means the game never ends on its own.
  final int? count;
  final String label;
}
