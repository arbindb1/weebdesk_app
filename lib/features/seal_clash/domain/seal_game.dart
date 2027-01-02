import 'dart:math';

/// The six elemental seals.
enum Seal {
  fire('Fire'),
  water('Water'),
  wind('Wind'),
  earth('Earth'),
  bolt('Bolt'),
  moon('Moon');

  const Seal(this.label);

  final String label;
}

/// How a foe twists the rules.
enum FoeTrait {
  plain('Repeat the seals in order.'),
  mirror('Mirror foe! Repeat them BACKWARDS.'),
  veil('Veiled foe! Colours are hidden.');

  const FoeTrait(this.rule);

  final String rule;
}

enum FoeKind {
  slime('Gloom Slime'),
  wisp('Lantern Wisp'),
  kappa('Pond Trickster'),
  oni('Oni Captain');

  const FoeKind(this.label);

  final String label;
}

/// One pick after every boss.
enum Perk {
  heart('Second Wind', 'Get one heart back'),
  focus('Keen Eyes', 'Seals stay up longer'),
  tempo('Deep Breath', 'More time to cast'),
  ward('Paper Ward', 'Blocks your next mistake'),
  power('Inner Flame', 'Every cast hits harder');

  const Perk(this.label, this.detail);

  final String label;
  final String detail;
}

class Foe {
  Foe({required this.kind, required this.trait, required this.maxHp})
    : hp = maxHp;

  final FoeKind kind;
  final FoeTrait trait;
  final int maxHp;
  int hp;

  bool get isBoss => kind == FoeKind.oni;
}

/// What a tap did.
enum SealOutcome { next, hit, critical, miss, blocked }

/// The rules of Seal Clash, free of timers and widgets. The screen shows
/// [chain], calls [tap] for each seal and [timeUp] when the clock runs out,
/// then [advance] before the next chain.
class SealGame {
  SealGame({Random? random}) : _random = random ?? Random() {
    _spawn();
    _deal();
  }

  static const int startHearts = 3;
  static const int maxHearts = 5;
  static const int bossEvery = 4;

  final Random _random;

  int wave = 1;
  int hearts = startHearts;
  int score = 0;
  int combo = 0;
  int bestCombo = 0;
  int foesBeaten = 0;
  int wards = 0;
  int _focus = 0;
  int _tempo = 0;
  int _power = 0;

  late Foe foe;
  late List<Seal> chain;

  /// How many seals of [chain] have been entered.
  int entered = 0;

  bool get isOver => hearts <= 0;
  bool get foeDown => foe.hp <= 0;

  /// True when the next [advance] should be preceded by a perk pick.
  bool get earnsPerk => foeDown && foe.isBoss;

  /// Score multiplier from the combo, 1 to 5.
  int get multiplier => min(5, 1 + combo ~/ 3);

  /// The chain in the order it has to be entered.
  List<Seal> get answer =>
      foe.trait == FoeTrait.mirror ? chain.reversed.toList() : chain;

  /// How long each seal is shown.
  Duration get showTime =>
      Duration(milliseconds: max(300, 640 - wave * 22) + _focus * 110);

  /// How long the player has to enter the whole chain.
  Duration get castTime => Duration(
    milliseconds:
        900 + chain.length * max<int>(620, 1150 - wave * 35) + _tempo * 1200,
  );

  /// Enters one seal. [quick] is whether under half the clock has gone, which
  /// makes the finished chain a critical hit.
  SealOutcome tap(Seal seal, {required bool quick}) {
    assert(!isOver && entered < chain.length, 'The chain is already settled.');
    if (answer[entered] != seal) return _mistake();
    entered++;
    if (entered < chain.length) return SealOutcome.next;

    combo++;
    bestCombo = max(bestCombo, combo);
    foe.hp = max(0, foe.hp - (quick ? 2 : 1) - _power);
    score += chain.length * (quick ? 15 : 10) * multiplier;
    if (foeDown) {
      foesBeaten++;
      score += foe.isBoss ? 150 : 25;
    }
    return quick ? SealOutcome.critical : SealOutcome.hit;
  }

  SealOutcome timeUp() => _mistake();

  SealOutcome _mistake() {
    if (wards > 0) {
      wards--;
      return SealOutcome.blocked;
    }
    combo = 0;
    hearts--;
    return SealOutcome.miss;
  }

  /// Three different perks. A full player is not offered a heart.
  List<Perk> offerPerks() {
    final pool = [
      for (final p in Perk.values)
        if (p != Perk.heart || hearts < maxHearts) p,
    ]..shuffle(_random);
    return pool.take(3).toList();
  }

  void take(Perk perk) {
    switch (perk) {
      case Perk.heart:
        hearts = min(maxHearts, hearts + 1);
      case Perk.focus:
        _focus++;
      case Perk.tempo:
        _tempo++;
      case Perk.ward:
        wards++;
      case Perk.power:
        _power++;
    }
  }

  /// Brings on the next foe if this one is down, and deals a new chain.
  void advance() {
    if (foeDown) {
      wave++;
      _spawn();
    }
    _deal();
  }

  /// A fresh chain for the same foe, e.g. after the app was in the background.
  void redeal() => _deal();

  void _spawn() {
    final boss = wave % bossEvery == 0;
    // Twists arrive one at a time: mirrors from wave 3, veils from wave 6.
    final traits = [
      FoeTrait.plain,
      if (wave >= 3) FoeTrait.mirror,
      if (wave >= 6) FoeTrait.veil,
    ];
    foe = Foe(
      kind: boss
          ? FoeKind.oni
          : FoeKind.values[_random.nextInt(FoeKind.values.length - 1)],
      // The first boss is met on plain terms.
      trait: wave == bossEvery
          ? FoeTrait.plain
          : traits[_random.nextInt(traits.length)],
      maxHp: boss ? 4 + wave ~/ bossEvery : 1 + min(2, wave ~/ 3),
    );
  }

  void _deal() {
    entered = 0;
    final length = min(9, 3 + (wave - 1) ~/ 2);
    final next = <Seal>[];
    while (next.length < length) {
      final seal = Seal.values[_random.nextInt(Seal.values.length)];
      // No seal three times running: that reads as a stuck animation.
      final n = next.length;
      if (n >= 2 && next[n - 1] == seal && next[n - 2] == seal) continue;
      next.add(seal);
    }
    chain = next;
  }
}
