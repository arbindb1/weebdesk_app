import 'package:flutter/widgets.dart';

enum CardKind {
  ally('ALLY'),
  weapon('WEAPON'),
  curse('CURSE');

  const CardKind(this.label);

  final String label;
}

/// A draftable loot card. [power] adds to the loadout; the rest are the
/// high-variance twists.
@immutable
class SurvivalCard {
  const SurvivalCard({
    required this.id,
    required this.name,
    required this.kind,
    required this.power,
    required this.icon,
    this.bonusPct = 0,
    this.doubleLoot = false,
    this.nonHumanPenalty = 0,
    this.imageUrl,
  });

  final String id;
  final String name;
  final CardKind kind;
  final int power;
  final IconData icon;

  /// Percent change to every floor reward while equipped (+50 = x1.5).
  final int bonusPct;

  /// Doubles floor rewards while equipped.
  final bool doubleLoot;

  /// Extra power lost against non-human bosses.
  final int nonHumanPenalty;

  /// Optional MAL art; the icon is the fallback.
  final String? imageUrl;

  int powerVs(SurvivalBoss boss) =>
      power - (boss.isHuman ? 0 : nonHumanPenalty);

  /// Short stat chips, e.g. `+28`, `+50% pts`, `Double loot`.
  List<String> get statLines => [
    power >= 0 ? '+$power' : '$power',
    if (bonusPct != 0) '${bonusPct > 0 ? '+' : ''}$bonusPct% pts',
    if (doubleLoot) 'Double loot',
    if (nonHumanPenalty > 0) '-$nonHumanPenalty vs non-humans',
  ];

  /// Full label like the card text in the brief: `Levi's ODM Gear (+28)`.
  String get fullLabel => '$name (${statLines.join(', ')})';
}

@immutable
class SurvivalBoss {
  const SurvivalBoss({
    required this.name,
    required this.floor,
    required this.threat,
    required this.icon,
    required this.taunt,
    this.isHuman = false,
  });

  final String name;
  final int floor;
  final int threat;
  final IconData icon;
  final String taunt;
  final bool isHuman;
}
