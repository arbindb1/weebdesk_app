enum CharadesCategory {
  mixed('mixed', 'Chaos Mix'),
  popularAnime('popular_anime', 'Popular Anime'),
  iconicCharacters('iconic_characters', 'Iconic Characters'),
  shonenAction('shonen_action', 'Shonen & Action'),
  movies('movies', 'Anime Movies');

  const CharadesCategory(this.value, this.label);

  /// The API's `deck` query value.
  final String value;
  final String label;
}

enum CharadesDifficulty {
  easy('easy', 'Easy'),
  medium('medium', 'Medium'),
  hard('hard', 'Hard'),
  all('all', 'All');

  const CharadesDifficulty(this.value, this.label);

  final String value;
  final String label;
}

enum CharadesRoundLength {
  sixty(60),
  ninety(90),
  twoMinutes(120);

  const CharadesRoundLength(this.seconds);

  final int seconds;

  String get label => '${seconds}s';
}
