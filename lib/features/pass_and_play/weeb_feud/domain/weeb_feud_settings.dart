/// Setup choices. [value] is what the API expects.
enum FeudCategory {
  all('all', 'All'),
  shonen('shonen', 'Shonen'),
  characters('characters', 'Characters'),
  tropesMemes('tropes_memes', 'Tropes & Memes'),
  studiosCulture('studios_culture', 'Studios & Culture');

  const FeudCategory(this.value, this.label);

  final String value;
  final String label;
}

enum FeudDifficulty {
  all('all', 'All'),
  easy('easy', 'Easy'),
  medium('medium', 'Medium'),
  hard('hard', 'Hard');

  const FeudDifficulty(this.value, this.label);

  final String value;
  final String label;
}

enum FeudRounds {
  three(3),
  five(5),
  seven(7);

  const FeudRounds(this.count);

  final int count;
  String get label => '$count';
}

const List<String> kFeudDefaultTeamNames = ['Team Shonen', 'Team Seinen'];
