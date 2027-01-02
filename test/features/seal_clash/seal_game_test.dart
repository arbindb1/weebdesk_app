import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/seal_clash/domain/seal_game.dart';

void _cast(SealGame g, {bool quick = false}) {
  for (final s in List.of(g.answer)) {
    g.tap(s, quick: quick);
  }
}

SealOutcome _blunder(SealGame g) => g.tap(
  Seal.values.firstWhere((s) => s != g.answer[g.entered]),
  quick: false,
);

/// Plays on perfectly until [test] holds.
SealGame _until(bool Function(SealGame) test, {int seed = 3}) {
  final g = SealGame(random: Random(seed));
  for (var i = 0; i < 500 && !test(g); i++) {
    _cast(g);
    g.advance();
  }
  expect(test(g), isTrue);
  return g;
}

void main() {
  test('a finished chain hurts the foe, and a quick one hurts it more', () {
    final slow = SealGame(random: Random(1));
    final chain = List.of(slow.chain);
    expect(slow.tap(chain[0], quick: false), SealOutcome.next);
    expect(slow.tap(chain[1], quick: false), SealOutcome.next);
    expect(slow.tap(chain[2], quick: false), SealOutcome.hit);
    expect(slow.foeDown, isTrue);
    expect(slow.score, 3 * 10 + 25);

    final g = _until((g) => g.foe.isBoss);
    final hp = g.foe.hp;
    _cast(g, quick: true);
    expect(g.foe.hp, hp - 2);
  });

  test('a mirror foe wants the chain backwards', () {
    final g = _until((g) => g.foe.trait == FoeTrait.mirror);
    expect(g.answer, g.chain.reversed);
  });

  test('three mistakes end the run and reset the combo', () {
    final g = SealGame(random: Random(1));
    _cast(g);
    expect(g.combo, 1);
    g.advance();
    expect(_blunder(g), SealOutcome.miss);
    expect(g.combo, 0);
    g.advance();
    expect(g.timeUp(), SealOutcome.miss);
    g.advance();
    expect(g.entered, 0);
    _blunder(g);
    expect(g.isOver, isTrue);
  });

  test('a ward blocks exactly one mistake', () {
    final g = SealGame(random: Random(1))..take(Perk.ward);
    expect(_blunder(g), SealOutcome.blocked);
    expect(g.hearts, SealGame.startHearts);
    g.advance();
    expect(_blunder(g), SealOutcome.miss);
  });

  test('bosses come every fourth wave and only they pay a perk', () {
    final g = SealGame(random: Random(9));
    while (g.wave < 9) {
      expect(g.foe.isBoss, g.wave % SealGame.bossEvery == 0);
      _cast(g);
      expect(g.earnsPerk, g.foeDown && g.foe.isBoss);
      g.advance();
    }
  });

  test('perks do what they say', () {
    final g = SealGame(random: Random(2));
    final show = g.showTime;
    final cast = g.castTime;
    g
      ..take(Perk.focus)
      ..take(Perk.tempo);
    expect(g.showTime, greaterThan(show));
    expect(g.castTime, greaterThan(cast));

    for (var i = 0; i < 9; i++) {
      g.take(Perk.heart);
    }
    expect(g.hearts, SealGame.maxHearts);
    for (var i = 0; i < 20; i++) {
      final offer = g.offerPerks();
      expect(offer.toSet(), hasLength(3));
      expect(offer, isNot(contains(Perk.heart)));
    }
  });

  test('deep runs stay playable', () {
    for (var seed = 0; seed < 20; seed++) {
      final g = _until((g) => g.wave >= 40, seed: seed);
      expect(g.chain.length, 9);
      expect(g.showTime.inMilliseconds, greaterThanOrEqualTo(300));
      // Over half a second a seal, however far the run goes.
      expect(g.castTime.inMilliseconds / 9, greaterThan(600));
      expect(g.multiplier, 5);
    }
  });
}
