/// Setup choice. The server deals at most five boards.
enum FeudRounds {
  three(3),
  five(5);

  const FeudRounds(this.count);

  final int count;
  String get label => '$count';
}

const List<String> kFeudDefaultTeamNames = ['Team Shonen', 'Team Seinen'];
