/// Player count sent with a finished round; the server accepts 2 to 12.
const int charadesMinPlayers = 2;
const int charadesMaxPlayers = 12;

enum CharadesRoundLength {
  sixty(60),
  ninety(90),
  twoMinutes(120);

  const CharadesRoundLength(this.seconds);

  final int seconds;

  String get label => '${seconds}s';
}
