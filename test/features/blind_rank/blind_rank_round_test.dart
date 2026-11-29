import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/blind_rank/data/blind_rank_mock_deck.dart';
import 'package:weebdesk_app/features/blind_rank/domain/blind_rank_item.dart';
import 'package:weebdesk_app/features/blind_rank/domain/blind_rank_round.dart';

List<BlindRankItem> items(int n) => [
  for (var i = 1; i <= n; i++) BlindRankItem(id: '$i', title: 'Item $i'),
];

void main() {
  test('deals one at a time and locks into chosen slots', () {
    var round = BlindRankRound.deal(items(5));
    expect(round.current!.id, '1');

    for (final slot in [4, 0, 2, 1, 3]) {
      round = round.lockIn(slot)!;
    }

    expect(round.isComplete, isTrue);
    expect(round.current, isNull);
    expect(round.ranking.map((i) => i.id), ['2', '4', '3', '5', '1']);
  });

  test('taken or out-of-range slots are rejected; no take-backs', () {
    final round = BlindRankRound.deal(items(5)).lockIn(0)!;
    expect(round.lockIn(0), isNull);
    expect(round.lockIn(-1), isNull);
    expect(round.lockIn(5), isNull);
    expect(round.current!.id, '2');
  });

  test('completed round accepts no more', () {
    var round = BlindRankRound.deal(items(5));
    for (var i = 0; i < 5; i++) {
      round = round.lockIn(i)!;
    }
    expect(round.lockIn(0), isNull);
  });

  test('needs five items; extra items are ignored', () {
    expect(() => BlindRankRound.deal(items(4)), throwsArgumentError);
    expect(BlindRankRound.deal(items(8)).items, hasLength(5));
  });

  test('mock deck draws five unique items for each kind', () {
    final deck = BlindRankMockDeck(random: Random(1));
    for (final kind in BlindRankKind.values) {
      final drawn = deck.draw(kind);
      expect(drawn, hasLength(5));
      expect({for (final i in drawn) i.id}, hasLength(5));
    }
  });

  test('parses anime and character payloads', () {
    final anime = BlindRankItem.fromJson({
      'id': 5,
      'title': 'Frieren',
      'image_url': 'x',
    });
    expect(anime.id, '5');
    expect(anime.title, 'Frieren');
    expect(anime.imageUrl, 'x');

    final character = BlindRankItem.fromJson({
      'id': 9,
      'name': 'Levi',
      'anime_title': 'Attack on Titan',
    });
    expect(character.title, 'Levi');
    expect(character.subtitle, 'Attack on Titan');
  });
}
