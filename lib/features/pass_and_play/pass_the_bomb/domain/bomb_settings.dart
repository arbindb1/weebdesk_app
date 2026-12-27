/// Setup choice.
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
