const int kSquadBudget = 15;
const int kSquadSize = 5;

class SquadCharacter {
  const SquadCharacter(this.name, {required this.price, this.imageUrl});

  final String name;
  final int price;

  /// Null or unreachable falls back to the character's initials.
  final String? imageUrl;

  String get initials =>
      name.split(' ').take(2).map((word) => word.substring(0, 1)).join();
}

class SquadScenario {
  const SquadScenario({required this.title, required this.characters});

  final String title;

  /// Names are unique within a scenario and identify a pick.
  final List<SquadCharacter> characters;

  /// Price rows, most expensive first.
  static const List<int> prices = [5, 4, 3, 2, 1];

  List<SquadCharacter> row(int price) => [
    for (final c in characters)
      if (c.price == price) c,
  ];
}
